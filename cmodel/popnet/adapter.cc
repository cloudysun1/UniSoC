// Embedded PopNet timing model for the raw Constellation terminal interface.
// Upstream's standalone driver runs a file trace to completion. gem5 supplies
// the clock, valid/ready and opaque payload handles instead.
#include "../gem5_ext/soc_noc/popnet_api.hh"
#include "sim_router.h"
#include "mess_event.h"
#include <array>
#include <algorithm>
#include <cstdlib>
#include <cstring>
#include <memory>
#include <stdexcept>

namespace {
// Mesh and torus share ports 1..4. A single-router crossbar has
// five local ports and no inter-router wires.
constexpr int ports = 9;
constexpr bool isLocal(int p) { return p == 0 || p >= 5; }
constexpr int localPort(int id, bool crossbar) {
    return crossbar ? (id ? id+4 : 0) : (id==2 ? 5 : 0);
}
#ifdef SOC_UNIDIRECTIONAL_TORUS
constexpr bool torus = true;
#else
constexpr bool torus = false;
#endif
constexpr int terminals = 5;
constexpr int maxVcs = 8;
using Flit = flit_template;

// Constellation SwitchArbiter gives a continuing packet priority while
// it has credit. With bubbles, any valid requester may take the switch.
struct SwitchGrant {
    int next = 0, locked = -1;
    int select(unsigned requests, int n) const {
        if (locked>=0 && (requests & (1u<<locked))) return locked;
        for (int j=0; j<n; ++j) {
            int i=(next+j)%n;
            if (requests & (1u<<i)) return i;
        }
        return -1;
    }
    void retire(int grant, bool tail, int n) {
        if (grant>=0) {
            locked=tail ? -1 : grant;
            next=grant+1;
        } else {
            next = (next==n ? 0 : next+1);
        }
    }
};

struct Router final : sim_router_template {
    int rr = 0;
    int lastOutput = -1;
    int lastVc = -1;
    int priority[ports]{};
    unsigned occupied[ports]{};
    unsigned deps[ports][maxVcs]{};
    bool routing[ports][maxVcs]{};
    SwitchGrant inputs[ports], outputs[ports];
    vector<int> order;
    // Constellation has a two-entry route queue before the local VA stage.
    array<deque<Flit>, ports> ingress;
    int nx, ny;

    int flow[ports][maxVcs]{};

    Router(const add_type &addr, int depth, int vcs, int x, int y) : nx(x), ny(y) {
        address_ = addr;
        ary_size_ = max(nx,ny);
        physic_ports_ = ports;
        buffer_size_ = depth;
        vc_number_ = vcs;
        input_module_ = input_template(ports, vcs);
        output_module_ = output_template(ports, vcs, depth, 1);
    }
    int opposite(int port) { return torus ? port : getWirePc_mesh(port); }
    add_type neighbor(int port, bool reverse=false) {
        if (torus) {
            auto a = address_;
            const int dim = port == 3 ? 1 : 0;
            const int size = dim ? nx : ny;
            a[dim] = (a[dim] + (reverse ? size-1 : 1)) % size;
            return a;
        }
        add_type addr;
        getNextAddress_mesh(addr, port);
        return addr;
    }
    static int dst(const Flit &f) { return f.flit_id() % terminals; }
    void receive(int p, int v, Flit &f) {
        if (isHeader(f.type())) {
            bool link = !isLocal(p);
            routing[p][v] = link && f.des_addr()!=address_;
            deps[p][v] = 0;
            if (link) {
                for (int j=0; j<vc_number_; ++j)
                    if ((occupied[p] & (1u<<j)) && flow[p][j]==f.flit_id())
                        deps[p][v] |= 1u<<j;
            }
            flow[p][v] = f.flit_id();
        }
        receive_flit(p, v, f);
    }

    // PopNet XY_algorithm selects dimension 1 first. The address mapping
    // below puts architectural X there for XY and Y there for YX.
    VC_type candidate(int p, int v, const Flit &f) {
        auto &in = input_module_;
        in.clear_routing(p,v);
        int out = localPort(dst(f),nx==1);
        if (torus && f.des_addr() != address_) {
            out = f.des_addr()[1] != address_[1] ? 3 : 1;
        } else if (f.des_addr() != address_) {
            XY_algorithm(f.des_addr(), f.sor_addr(), p, v);
            out = in.routing(p,v).at(0).first;
            in.clear_routing(p,v);
        }
        const bool terminal = isLocal(out);
        const int n = terminal ? 1 : vc_number_ / 2;
        const int base = !terminal && dst(f) < 2 ? n : 0;
        // Filter the upstream candidate set by VN and rotating allocation.
        const int count = !terminal && vc_number_ == 3 ? 2 : n;
        const int last = lastVc == 2 && vc_number_ == 3 ? 1 : lastVc-base;
        const int offset = out==lastOutput && last>=0 && last<count ? last+1 : 0;
        for (int i=0; i<count; ++i) {
            int index = (offset+i)%count;
            // With 3 VCs Constellation reserves VC0/1 and shares VC2.
            int vc = vc_number_==3 && index==1 ? 2 : base+index;
            if (torus && !terminal) {
                // Dateline XY starts each dimension on its high VC.
                // Corners can only cross the wrap on the first hop.
                if (p!=out && index==0) continue;
                if (p==out && v==base && index!=0) continue;
            }
            if (output_module_.usage(out,vc) == FREE_) {
                in.add_routing(p,v,{out,vc});
                return vc_selection(p,v);
            }
        }
        return VC_NULL;
    }

    // One VA grant per router and cycle, link inputs before local inputs.
    // Output VCs stay reserved until the downstream tail returns credit.
    void allocate(bool combineRCVA) {
        auto &in = input_module_;
        int chosen[ports];
        for (int p : order) {
            int rc = -1;
            chosen[p] = -1;
            for (int i=0; i<vc_number_; ++i) {
                int v=(priority[p]+i)%vc_number_;
                if (in.state(p,v)!=ROUTING_) continue;
                if (routing[p][v]) rc=v;
                // A dedicated RC stage keeps same-flow FIFO dependencies
                // active when multiple VCs are available to the same VN.
                if (chosen[p]<0 && (!routing[p][v] || combineRCVA)
                        && !deps[p][v]) chosen[p]=v;
                deps[p][v] &= occupied[p];
                routing[p][v]=false;
            }
            if (rc>=0) priority[p]=rc;
            else if (chosen[p]>=0) priority[p]=chosen[p]+1;
        }
        for (size_t k=0; k<order.size(); ++k) {
            const int pos = (rr+k)%order.size();
            const int p = order[pos], v=chosen[p];
            if (v<0) continue;
            auto pair = candidate(p,v,in.get_flit(p,v));
            if (pair == VC_NULL) continue;
            auto [o,w] = pair;
            output_module_.acquire(o,w,{p,v});
            in.crouting_assign(p,v,pair);
            in.state_update(p,v,SW_AB_);
            lastOutput=o;
            lastVc=w;
            rr = (pos+1)%order.size();
            return;
        }
    }
};

class Embedded final : public PopNetwork {
    configuration cfg;
    bool yFirst;
    int vcs;
    bool combine;
    unsigned ratio;
    PopOffer staging[terminals]{};
    unsigned txIndex[terminals]{}, rxIndex[terminals]{};
    int cols;
    array<int,terminals> node;
    vector<unique_ptr<Router>> routers;
    // WIRE and CREDIT events become visible at the next sampling edge.
    vector<mess_event> events;
    uint64_t now = 0, inflight = 0;
    uint64_t held[terminals]{};
    bool external[terminals]{};

    add_type address(int r) const {
        return yFirst ? add_type{r%cols,r/cols} : add_type{r/cols,r%cols};
    }
    int index(const add_type &a) const {
        return yFirst ? a[0]+cols*a[1] : a[1]+cols*a[0];
    }

    void advance(Router &r, PopCycle &cycle) {
        auto &in = r.input_module();
        auto &out = r.output_module();
        int selected[ports]{};
        unsigned requests[ports]{};
        bool granted[ports]{};
        const int n=r.order.size();
        for (int p : r.order) {
            r.occupied[p]=0;
            for (int v=0; v<vcs; ++v)
                if (in.state(p,v)!=INIT_) r.occupied[p] |= 1u<<v;
        }
        // The two-entry VA data FIFO is not pipelined. A dequeue from a
        // full FIFO opens a slot only on the following cycle.
        bool full[ports]{};
        for (int p : r.order) if (isLocal(p)) full[p]=in.inputBufSize(p,0)>=2;
        // SA and switch traversal are combined. Record credit returns
        // separately so visitation order cannot create a combinational hop.
        for (int i=0; i<n; ++i) {
            int p=r.order[i];
            unsigned valid=0;
            for (int v=0; v<vcs; ++v) {
                if (in.state(p,v)!=SW_AB_ || !in.inputBufSize(p,v)) continue;
                auto [o,w] = in.crouting(p,v);
                if (isLocal(o)) {
                    const int dest = Router::dst(in.get_flit(p,v));
                    // EgressUnit grants credit only if the output queue
                    // was empty. Never allocate a second stall slot.
                    if (held[dest] || (external[dest] && !cycle.ready[dest])) continue;
                } else if (!out.counter(o,w)) continue;
                valid |= 1u<<v;
            }
            selected[p]=r.inputs[p].select(valid,vcs);
            if (selected[p]>=0)
                requests[in.crouting(p,selected[p]).first] |= 1u<<i;
        }
        for (int o : r.order) {
            int i=r.outputs[o].select(requests[o],n);
            if (i<0) {
                r.outputs[o].retire(-1,false,n);
                continue;
            }
            int p=r.order[i], v=selected[p];
            int w=in.crouting(p,v).second;
            const auto &f=in.get_flit(p,v);
            const bool tail=isTail(f.type());
            const int dest=Router::dst(f);
            if (isLocal(o)) {
                if (cycle.ready[dest]) {
                    cycle.out[dest]=f.getPacketId();
                    --inflight;
                } else {
                    held[dest]=f.getPacketId();
                }
                if (tail)
                    events.emplace_back(now+1,CREDIT_,r.address(),r.address(),o,w,f);
            } else {
                out.counter_dec(o,w);
                events.emplace_back(now+1,WIRE_,r.address(),r.neighbor(o),
                                    r.opposite(o),w,f);
            }
            if (!isLocal(p))
                events.emplace_back(now+1,CREDIT_,r.address(),r.neighbor(p,true),
                                    r.opposite(p),v,f);
            in.remove_flit(p,v);
            if (tail) {
                in.clear_crouting(p,v);
                in.state_update(p,v,INIT_);
            }
            granted[p]=true;
            r.inputs[p].retire(v,tail,vcs);
            r.outputs[o].retire(i,tail,n);
        }
        for (int p : r.order)
            if (!granted[p]) r.inputs[p].retire(-1,false,vcs);
        // Model the pipelined local VC allocation queue. Copy at most one
        // flit from the route queue. A blocked head retains its queue slot.
        for (int p : r.order) {
            if (!isLocal(p)) continue;
            auto &q = r.ingress[p];
            if (q.empty() || full[p]) continue;
            if (isHeader(q.front().type()) && in.state(p,0)!=INIT_) continue;
            if (!isHeader(q.front().type()) && in.state(p,0)!=SW_AB_) continue;
            r.receive(p,0,q.front());
            q.pop_front();
        }
        r.allocate(combine);
    }

  public:
    Embedded(long depth, long count, bool y, unsigned width, bool merge,
             int nx, int ny)
        : cfg(depth,count), yFirst(y), vcs(count), combine(merge),
          ratio((396+width-1)/width), cols(nx), routers(nx*ny) {
        events.reserve(32);
        node = nx==1 ? array<int,5>{} : ny==1 ? array<int,5>{0,1,1,nx-2,nx-1}
                     : array<int,5>{0,nx-1,nx-1,nx*(ny-1),nx*ny-1};
        for (int id=0; id<nx*ny; ++id) {
            auto &r = routers[id];
            r = make_unique<Router>(address(id),depth,vcs,nx,ny);
            if (nx==1) {
                r->order = {0,5,6,7,8};
                continue;
            }
            // Corner-to-corner DOR uses only perimeter links. Constellation
            // prunes unused links and sorts physical inputs by upstream ID.
            const int x=id%nx, row=id/nx;
            const int west=yFirst ? 1 : 3, north=yFirst ? 3 : 1;
            if (torus) {
                if (x==0 || x==nx-1) r->order.push_back(north);
                if (row==0 || row==ny-1) r->order.push_back(west);
                sort(r->order.begin(), r->order.end(), [&](int a, int b) {
                    return index(r->neighbor(a,true)) < index(r->neighbor(b,true));
                });
            } else {
                if (row && (x==0 || x==nx-1)) r->order.push_back(north);
                if (x && (row==0 || row==ny-1)) r->order.push_back(west);
                if (x<nx-1 && (row==0 || row==ny-1)) r->order.push_back(west+1);
                if (row<ny-1 && (x==0 || x==nx-1)) r->order.push_back(north+1);
            }
            if (find(node.begin(),node.end(),id)!=node.end()) r->order.push_back(0);
            if (id==node[1]) r->order.push_back(5);
        }
    }
    void externalEgress(unsigned dest) override {
        if (dest>=terminals || inflight) throw logic_error("Invalid external egress");
        // gem5's AXI queue owns the EgressUnit slot. EgressWidthWidget
        // buffers only the prefix: the last fragment is combinational.
        // Keep the original serialized endpoint by default until more
        // independent SoC workloads validate the shared-slot integration.
        const char *mode = std::getenv("SOC_DDR_EGRESS");
        if (mode && std::strcmp(mode,"legacy") && std::strcmp(mode,"shared"))
            throw std::invalid_argument("SOC_DDR_EGRESS must be legacy or shared");
        external[dest] = ratio==1 || (mode && !std::strcmp(mode,"shared"));
    }
    bool active() const override {
        if (inflight) return true;
        for (const auto &f : staging) if (f.token) return true;
        return false;
    }

    void idle(uint64_t cycles) override {
        if (active()) throw logic_error("Cannot skip active PopNet cycles");
        for (auto &r : routers) {
            for (int p : r->order) {
                auto &i=r->inputs[p], &o=r->outputs[p];
                i.next=(i.next+cycles)%(vcs+1);
                o.next=(o.next+cycles)%(r->order.size()+1);
            }
        }
        now+=cycles;
    }

    void step(PopCycle &cycle) override {
        if (ratio==1) {
            stepFabric(cycle);
            return;
        }
        // A one-entry pipelined register feeds each Constellation width
        // converter. Retain the terminal token through all wire fragments.
        PopCycle wire;
        for (int i=0; i<terminals; ++i) {
            wire.in[i]=staging[i];
            wire.in[i].head &= txIndex[i]==0;
            wire.in[i].tail &= txIndex[i]+1==ratio;
            // If the previous terminal flit is still waiting for AXI,
            // its last fragment still occupies the physical output. Do
            // not accept the next prefix until the external slot drains.
            wire.ready[i]=(!external[i] && rxIndex[i]+1<ratio) || cycle.ready[i];
        }
        stepFabric(wire);
        for (int i=0; i<terminals; ++i) {
            if (wire.accepted[i] && ++txIndex[i]==ratio) {
                staging[i]={};
                txIndex[i]=0;
            }
            if (!staging[i].token && cycle.in[i].token) {
                staging[i]=cycle.in[i];
                cycle.accepted[i]=true;
            }
            if (wire.out[i] && ++rxIndex[i]==ratio) {
                cycle.out[i]=wire.out[i];
                rxIndex[i]=0;
            }
        }
    }

    void stepFabric(PopCycle &cycle) {
        bool open[terminals];
        for (int i=0; i<terminals; ++i) {
            auto &r=*routers[node[i]];
            int p=localPort(i,cols==1);
            open[i] = r.ingress[p].size() +
                      (r.input_module().state(p,0)==ROUTING_) < 2;
        }
        for (auto &r : routers) advance(*r,cycle);
        for (auto &e : events) {
            auto &r=*routers[index(e.des())];
            int p=e.pc(), v=e.vc();
            if (e.event_type()==WIRE_) {
                r.receive(p,v,e.get_flit());
            } else {
                if (!isLocal(p)) r.receive_credit(p,v);
                if (isTail(e.get_flit().type())) r.output_module().release(p,v);
            }
        }
        events.clear();
        for (int i=0; i<terminals; ++i) {
            if (held[i] && cycle.ready[i]) {
                cycle.out[i]=held[i];
                held[i]=0;
                --inflight;
            }
            auto &offer=cycle.in[i];
            if (!offer.token || !open[i]) continue;
            if (offer.dest>=terminals || ((i<2)==(offer.dest<2)) ||
                (cols!=1 && node[i]==node[offer.dest]) || (i==1 && offer.dest==2) || (i==2 && offer.dest==1))
                throw logic_error("Unsupported PopNet flow");
            auto &r=*routers[node[i]];
            auto dest=address(node[offer.dest]);
            auto kind = offer.head ? (offer.tail ? SINGLE : HEADER_) :
                                     (offer.tail ? TAIL_ : BODY_);
            r.ingress[localPort(i,cols==1)].emplace_back(i*terminals+offer.dest,
                    kind,r.address(),dest,now,Data_type{},offer.token);
            cycle.accepted[i]=true;
            ++inflight;
        }
        ++now;
    }
};
}
extern "C" PopNetwork *popnet_create(unsigned depth, unsigned vcs, bool yFirst,
                                      unsigned routerBits, bool combineRCVA,
                                      unsigned cols, unsigned rows) {
    if (!rows || !cols || (cols==1 && rows!=1) || (rows==1 && cols!=1 && cols<4)) return nullptr;
    if (torus && (vcs!=4 || yFirst || min(cols,rows)!=2 || max(cols,rows)<3)) return nullptr;
    if (!depth || vcs<2 || vcs>maxVcs || (vcs%2 && vcs!=3)) return nullptr;
    if (!routerBits || (vcs>2 && combineRCVA)) return nullptr;
    return new Embedded(depth,vcs,yFirst,routerBits,combineRCVA,cols,rows);
}
