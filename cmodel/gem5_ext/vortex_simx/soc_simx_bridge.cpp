#include "soc_simx_bridge.h"

#include <VX_config.h>
#include <VX_types.h>
#include <mem.h>
#include <processor.h>
#include <processor_impl.h>
#include <simobject_lib.h>

#include "constants.h"
#include "debug.h"
#include "mem/memory.h"
#include "mem_block_pool.h"
#include "types.h"

#include <array>
#include <stdexcept>
#include <cstdint>
#include <cstring>
#include <deque>
#include <functional>
#include <memory>
#include <unordered_map>
#include <vector>

namespace {

struct BridgeMemSink {
    vx_soc_mem_req_cb_t cb = nullptr;
    void *ctx = nullptr;
    uint64_t next_req_id = 1;
};

static BridgeMemSink *g_sink = nullptr;

struct PendingSimxReq {
    uint32_t port = 0;
    uint32_t tag = 0;
    uint32_t hart_id = 0;
    uint64_t uuid = 0;
    bool is_write = false;
};

static std::function<bool()> g_drained;
static std::deque<std::pair<uint32_t, vortex::MemRsp>> g_ready_rsps;
static std::function<void(uint64_t, const uint8_t *)> g_push_rsp_fn;

} // namespace

namespace vortex {

class Memory::Impl {
  private:
    Memory *simobject_;
    Config config_;
    std::vector<std::unique_ptr<SimPortIn<MemReq>>> port_req_in_;
    std::vector<std::unique_ptr<SimPortOut<MemRsp>>> port_rsp_out_;
    RAM *ram_ = nullptr;
    Memory::PreSendHook pre_send_hook_;
    mutable PerfStats perf_stats_;
    Occupancy pending_ops_;

  public:
    Impl(Memory *simobject, const Config &config)
        : simobject_(simobject),
          config_(config)
    {
        port_req_in_.reserve(config.num_ports);
        port_rsp_out_.reserve(config.num_ports);
        for (uint32_t i = 0; i < config.num_ports; ++i) {
            port_req_in_.emplace_back(std::make_unique<SimPortIn<MemReq>>(simobject, 2));
            // The L3 bypass uses MEM_OUT_BUF=3 (two slots, registered ready).
            port_req_in_.back()->set_registered_ready(true);
            port_rsp_out_.emplace_back(std::make_unique<SimPortOut<MemRsp>>(simobject));
            simobject->mem_req_in.at(i) = port_req_in_.back().get();
            simobject->mem_rsp_out.at(i) = port_rsp_out_.back().get();
        }
        reset();
        g_drained = [this] {
            // size() includes delayed arrivals which empty() cannot see yet.
            for (const auto &port : port_req_in_) {
                if (port->size()) return false;
            }
            return requests.empty() && lines.empty() && g_ready_rsps.empty();
        };
        g_push_rsp_fn = [this](uint64_t req_id, const uint8_t *data) {
            this->push_rsp(req_id, data);
        };
    }

    ~Impl() {
        g_push_rsp_fn = nullptr;
        g_drained = nullptr;
    }

    const PerfStats &perf_stats() const {
        return perf_stats_;
    }

    // VX_mem_data_adapter holds a line until both 256-bit halves have
    // crossed the request arbiter. The bank has a two-beat output buffer.
    static constexpr unsigned writeSlots = 8, tagSlots = 16;
    struct Line {
        PendingSimxReq req;
        bool respond;
        unsigned left = 2;
        std::array<uint8_t,64> bytes{};
    };
    struct Beat {
        uint64_t id, addr;
        uint32_t mask;
        bool write;
    };
    std::unordered_map<uint64_t, Line> lines;
    std::deque<Beat> requests;
    std::deque<Beat> writes;
    bool retiring = false; // One B handshake per bank and edge.
    std::vector<uint64_t> second;
    std::vector<unsigned> readTags;
    unsigned rr = 0;

    void reset() {
        if (SimPlatform::instance().launch_resetting()) return;
        g_ready_rsps.clear();
        pending_ops_.add(-int64_t(pending_ops_.value()));
        lines.clear();
        requests.clear();
        writes.clear();
        retiring = false;
        second.assign(config_.num_ports,0);
        readTags.assign(config_.num_ports,0);
        rr = 0;
    }

    void push_rsp(uint64_t id, const uint8_t *data) {
        auto &line = lines.at(id>>1);
        auto &info = line.req;
        if (info.is_write) {
            if (writes.empty() || writes.front().id!=id)
                throw std::logic_error("Out-of-order Vortex B response");
            retiring = true;
        } else {
            if (!data || !readTags[info.port])
                throw std::logic_error("Invalid Vortex R response");
            std::memcpy(line.bytes.data()+32*(id&1),data,32);
            --readTags[info.port];
        }
        if (--line.left) return;
        if (line.respond) {
            MemRsp rsp{info.tag, info.hart_id, info.uuid};
            if (info.is_write) rsp.write_ack = true;
            else {
                rsp.data = make_mem_block();
                std::memcpy(rsp.data->data(),line.bytes.data(),64);
            }
            g_ready_rsps.emplace_back(info.port, std::move(rsp));
        }
        lines.erase(id>>1);
    }

    void dispatch() {
        if (requests.empty()) return;
        const auto beat = requests.front();
        if (beat.write) {
            if (writes.size()>=writeSlots) return;
            writes.push_back(beat);
        } else {
            for (const auto &w:writes)
                if (w.addr==beat.addr) return;
        }
        const auto *data = lines.at(beat.id>>1).bytes.data()+32*(beat.id&1);
        if (g_sink->cb(g_sink->ctx,beat.id,beat.addr,beat.write,beat.mask,data))
            requests.pop_front();
        else if (beat.write)
            writes.pop_back();
    }

    void tick() {
        while (!g_ready_rsps.empty()) {
            auto &item = g_ready_rsps.front();
            // AXI response buffer and response crossbar each register
            // the read on its path back to the width adapter.
            if (!port_rsp_out_.at(item.first)->try_send(item.second, 2)) break;
            pending_ops_.add(-1);
            g_ready_rsps.pop_front();
        }
        // VX_stream_buffer.ready_in is registered. A full queue cannot
        // accept a replacement beat on the edge that drains its head.
        const bool wasFull = requests.size() == 2;
        dispatch();
        // The write tracker observes the pre-edge valid vector.
        if (retiring) {
            writes.pop_front();
            retiring = false;
        }
        if (wasFull) return;
        for (unsigned k=0;k<config_.num_ports;++k) {
            unsigned p=(rr+k)%config_.num_ports;
            auto &port = *port_req_in_[p];
            if (port.empty()) continue;
            const auto &req = port.peek();
            bool write = req.is_write();
            if (!write && readTags[p]>=tagSlots) continue;
            const unsigned half = second[p]!=0;
            if (!half) {
                if (pre_send_hook_) pre_send_hook_(req);
                second[p]=g_sink->next_req_id++;
                Line line{{p,req.tag,req.hart_id,req.uuid,write}, !write || req.flags.strsp};
                if (line.respond) pending_ops_.add(+1);
                if (write && req.data) std::memcpy(line.bytes.data(),req.data->data(),64);
                lines.emplace(second[p],std::move(line));
                if (write) ++perf_stats_.writes;
                else ++perf_stats_.reads;
            }
            if (!write) ++readTags[p];
            requests.push_back({2*second[p]+half, (req.addr & ~uint64_t(63))+32*half,
                                uint32_t(req.byteen>>(32*half)), write});
            if (half) {
                second[p]=0;
                port.pop();
            }
            rr=(p+1)%config_.num_ports;
            break;
        }
    }

    void attach_ram(RAM *ram) { ram_ = ram; }
    void set_pre_send_hook(Memory::PreSendHook hook) { pre_send_hook_ = std::move(hook); }
};

Memory::Memory(const SimContext &ctx, const char *name, const Config &config)
    : SimObject<Memory>(ctx, name),
      mem_req_in(config.num_ports),
      mem_rsp_out(config.num_ports),
      impl_(new Impl(this, config))
{
}

Memory::~Memory() {
    delete impl_;
}

void Memory::on_reset() { impl_->reset(); }
void Memory::on_tick()  { impl_->tick(); }
void Memory::attach_ram(RAM *ram) { impl_->attach_ram(ram); }
void Memory::set_pre_send_hook(PreSendHook hook) { impl_->set_pre_send_hook(std::move(hook)); }
const Memory::PerfStats &Memory::perf_stats() const { return impl_->perf_stats(); }

} // namespace vortex

struct vx_soc_handle {
    vortex::RAM ram;
    std::unique_ptr<vortex::Processor> proc;
    BridgeMemSink sink;
    bool running = false;

    vx_soc_handle(uint64_t dram_base, uint64_t dram_size, uint8_t *dram_host_ptr,
                  vx_soc_mem_req_cb_t cb, void *ctx)
        : ram(0, VX_VM_PAGE_SIZE)
    {
        sink.cb = cb;
        sink.ctx = ctx;
        g_sink = &sink;
        if (dram_host_ptr && dram_size > 0) {
            ram.alias(dram_base, dram_size, dram_host_ptr);
        }
        proc = std::make_unique<vortex::Processor>();
        proc->attach_ram(&ram);
    }

    ~vx_soc_handle() {
        proc.reset();
        if (g_sink == &sink) {
            g_sink = nullptr;
        }
    }
};

extern "C" {

vx_soc_handle_t *vx_soc_create_axi(uint64_t dram_base,
                               uint64_t dram_size,
                               uint8_t *dram_host_ptr,
                               vx_soc_mem_req_cb_t mem_cb,
                               void *mem_ctx)
{
    if (!mem_cb || g_sink) return nullptr;
    return new vx_soc_handle(dram_base, dram_size, dram_host_ptr, mem_cb, mem_ctx);
}

void vx_soc_destroy(vx_soc_handle_t *h)
{
    delete h;
}

void vx_soc_reset(vx_soc_handle_t *h)
{
    if (!h) return;
    h->proc->reset();
    h->running = false;
}

int vx_soc_dcr_write(vx_soc_handle_t *h, uint32_t addr, uint32_t value)
{
    if (!h) return -1;
    return h->proc->dcr_write(addr, value);
}

void vx_soc_start(vx_soc_handle_t *h)
{
    if (!h) return;
    h->running = true;
    h->proc->start_launch();
}

int vx_soc_tick(vx_soc_handle_t *h)
{
    if (!h || !h->running) return 0;
    bool still = h->proc->cycle();
    if (!still && g_drained()) {
        h->running = false;
        return 0;
    }
    return 1;
}

int vx_soc_busy(vx_soc_handle_t *h)
{
    if (!h) return 0;
    return h->running ? 1 : 0;
}

void vx_soc_mem_rsp(vx_soc_handle_t *h, uint64_t req_id, const uint8_t *data)
{
    (void)h;
    if (g_push_rsp_fn) {
        g_push_rsp_fn(req_id, data);
    }
}

uint64_t vx_soc_retired_instrs(vx_soc_handle_t *h)
{
    if (!h) return 0;
    auto *core = h->proc->get_first_core();
    (void)core;
    return 0;
}

} // extern "C"
