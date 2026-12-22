// Transaction-level LiteDRAM controller for Ramulator 2's DDR4 device.
// One native port: LiteDRAMCrossbar locks a bank until its last CAS.
// Bank rows remain open across changes of the locked bank.
#include "ddr_api.hh"
#include "controller.hh"
#include "dram/dram.h"
#include <array>
#include <bit>
#include <cstring>
#include <deque>
#include <memory>
#include <optional>
#include <stdexcept>

namespace {
using namespace cfg;
using Time = uint64_t;
constexpr unsigned cwlCycles = (cwl+3)/4;
constexpr unsigned wtp = cwlCycles + tWR + tCCD;
constexpr unsigned wtr = cwlCycles + tWTR + tCCD;
constexpr unsigned shift = std::countr_zero(bank_alignment);
constexpr Time startDelay(unsigned n) { return std::bit_ceil(n); }

struct Address {
    unsigned offset, id, len, size, burst;
    explicit Address(const DDRInput &i) : offset(i.addr-0x80000000), id(i.id),
        len(i.len), size(i.size), burst(i.burst) {}
    unsigned address(unsigned beat) const {
        unsigned inc = burst ? (beat<<size) : 0;
        if (burst!=2) return offset + inc;
        unsigned mask=((len+1)<<size)-1;
        return (offset & ~mask) | ((offset+inc)&mask);
    }
};
struct Command {
    unsigned off, id;
    bool write, last;
    Time visible;
    unsigned bank() const { return off >> shift & 15; }
    unsigned row() const {
        return (((off>>4) & ~(bank_alignment-1)) | (off & (bank_alignment-1))) >> 13;
    }
};
struct Bank {
    enum State { Ready, Close, AutoClose, Open } state = Ready;
    Time next = 0, canOpen = startDelay(tRC), canClose = startDelay(wtp);
};
struct Transfer {
    Command cmd;
    Time when;
    std::array<uint8_t,32> data{};
};

class Fast final : public DDRController {
    uint8_t *store;
    std::unique_ptr<Ramulator::IDRAM> dram;
    Ramulator::AddrVec_t av{0,0,0,0,0,0};
    int act,pre,prea,ref,rd,wr,rda,wra;
    Time t=0, casAt=startDelay(tCCD), readAt=startDelay(wtr);
    Time nextRefresh=tREFI+1, refreshEnd=0, preAll=0;
    unsigned cmdGrant=0, dataGrant=0;
    Bank banks[16];
    std::optional<Address> ar,aw;
    unsigned readBeat=0,writeBeat=0,nr=0,nw=0,reservedR=0,reservedB=0,claimed=0;
    bool preferRead=false;
    std::deque<DDRInput> wd;
    std::deque<Command> queue;
    std::deque<Transfer> reads,writes;
    std::deque<std::pair<Time,unsigned>> acks;
    enum Direction { Read, Write, ToRead, ToWrite } dir=Read;
    Time switchAt=0;
    DDROutput bus{};

    void select(const Command &c) {
        av[2]=c.bank()/4; av[3]=c.bank()%4; av[4]=c.row(); av[5]=(c.off>>3)&1023;
    }
    bool issue(int cmd) {
        if (!dram->check_ready(cmd,av)) return false;
        dram->issue_command(cmd,av);
        return true;
    }
    void scheduleBank() {
        if (t>=nextRefresh && !preAll) {
            Time grant=t+1;
            bool waiting=false;
            for (auto &b:banks) {
                waiting |= b.state!=Bank::Ready || b.next>t;
                grant=std::max(grant,b.canClose);
            }
            // LiteDRAM's multiplexer samples go_to_refresh in READ or
            // WRITE only. RTW and WTR must finish before granting PREA.
            if (dir == ToRead || dir == ToWrite)
                grant = std::max(grant, switchAt);
            if (!waiting) preAll=grant+2;
        }
        if (preAll) {
            if (t==preAll) {
                if (!issue(prea)) throw std::runtime_error("DDR4 PREA timing");
                bus.precharge=true;
            }
            if (t==preAll+tRP) {
                if (!issue(ref)) throw std::runtime_error("DDR4 REF timing");
                bus.refresh=true;
                refreshEnd=t+tRFC+1;
            }
            if (!refreshEnd || t<refreshEnd) return;
            nextRefresh+=tREFI;
            preAll=refreshEnd=0;
            dir=Read;
        }
        if (dir==ToRead && t>=switchAt) dir=Read;
        if (dir==ToWrite && t>=switchAt) dir=Write;
        if (queue.empty()) return;
        const Command c=queue.front();
        auto &b=banks[c.bank()];
        if (c.visible>t || b.next>t) return;
        select(c);
        if (b.state==Bank::Ready) {
            const int prerequisite=dram->get_preq_command(c.write?wr:rd,av);
            if (prerequisite==act || prerequisite==pre) {
                b.state=prerequisite==act?Bank::Open:Bank::Close;
                return;
            }
            if (dir==Read && c.write) {
                dir=ToWrite;
                switchAt=t+rtw;
                return;
            }
            if (dir==Write && !c.write) {
                dir=ToRead;
                switchAt=std::max(t+1,readAt)+1;
                return;
            }
            if (dir==ToRead || dir==ToWrite) return;
            if (dataGrant!=c.bank()) { dataGrant=c.bank(); return; }
            if (t<casAt) return;
            bool close=auto_precharge && queue.size()>1 && queue[1].row()!=c.row();
            if (!issue(c.write?(close?wra:wr):(close?rda:rd))) return;
            if (close) b.state=Bank::AutoClose;
            b.canClose=std::max(b.canClose,t+(c.write?wtp:tRTP));
            casAt=t+tCCD;
            if (c.write) {
                readAt=t+wtr;
                writes.push_back({c,t+1+wrlat});
                bus.write=true;
            } else {
                reads.push_back({c,t+1+rdlat+2});
                std::memcpy(reads.back().data.data(),store+(c.off&~31u),32);
                bus.read=true;
            }
            queue.pop_front();
        } else if (b.state==Bank::Open) {
            if (t<b.canOpen) return;
            if (cmdGrant!=c.bank()) { cmdGrant=c.bank(); return; }
            if (dir==ToRead || dir==ToWrite || !issue(act)) return;
            b.next=t+tRCD;
            b.canOpen=t+tRC;
            b.canClose=t+tRAS;
            b.state=Bank::Ready;
            bus.activate=true;
        } else if (t>=b.canClose) {
            if (b.state==Bank::Close) {
                if (cmdGrant!=c.bank()) { cmdGrant=c.bank(); return; }
                if (!issue(pre)) return;
                bus.precharge=true;
            }
            b.next=t+tRP;
            b.state=Bank::Open;
        }
    }

  public:
    unsigned divisor() const override { return controller_div; }
    const char *signature() const override { return digest; }
    explicit Fast(uint8_t *p):store(p) {
        // JEDEC device behind the custom controller. Use the memory module's
        // refresh duration and round the speed bin down to the operating clock.
        YAML::Node config;
        auto d=config["DRAM"];
        d["impl"]="DDR4"; d["org"]["preset"]="DDR4_4Gb_x8";
        d["org"]["channel"]=1; d["org"]["rank"]=1;
        auto timings=d["timing"];
        if (freq==200000000) timings["preset"]="DDR4_1600K";
        else {
            timings["rate"]=2000;
            timings["nBL"]=4; timings["nCL"]=cl; timings["nCWL"]=cwl;
            timings["nRCD"]=14; timings["nRP"]=14; timings["nRAS"]=32; timings["nRC"]=46;
            timings["nWR"]=15; timings["nRTP"]=8; timings["nCCDS"]=4; timings["nCCDL"]=6;
            timings["nRRDS"]=4; timings["nRRDL"]=5; timings["nFAW"]=25;
            timings["nWTRS"]=3; timings["nWTRL"]=8; timings["nCS"]=2;
        }
        timings["nRFC"]=tRFC*4;
        dram.reset(dynamic_cast<Ramulator::IDRAM*>(
            Ramulator::Factory::create_implementation("DRAM",config,nullptr)));
        if (!dram) throw std::runtime_error("Ramulator DDR4 device unavailable");
        auto &cmd=dram->m_commands;
        act=cmd("ACT"); pre=cmd("PRE"); prea=cmd("PREA"); ref=cmd("REFab");
        rd=cmd("RD"); wr=cmd("WR"); rda=cmd("RDA"); wra=cmd("WRA");
    }

    DDROutput step(const DDRInput &i) override {
        DDROutput o=bus;
        bus={};
        // Compute arbitration and credits from the previous edge, before
        // retiring this edge's read data or write response.
        const bool wantW=aw && wd.size()>claimed && reservedB<write_depth;
        const bool wantR=ar && reservedR<read_depth;
        const bool valid=preferRead?wantR:wantW;
        auto &addr=preferRead?ar:aw;
        auto &beat=preferRead?readBeat:writeBeat;
        bool fire=false, last=false;
        Command c{};
        if (valid) {
            c={addr->address(beat),addr->id,!preferRead,beat==addr->len,t+2};
            if (c.off>=address_window) throw std::runtime_error("DDR4 outside SoC aperture");
            fire=queue.empty() || (queue.front().bank()==c.bank() && queue.size()<=cmd_depth);
            last=fire && c.last;
        }
        o.arready=nr<max_outstanding && (!ar || (preferRead && last));
        o.awready=nw<max_outstanding && (!aw || (!preferRead && last));
        o.wready=wd.size()<=write_depth;
        if (!reads.empty() && reads.front().when<=t) {
            const auto &r=reads.front();
            o.r=true; o.last=r.cmd.last; o.rid=r.cmd.id;
            std::memcpy(o.data,r.data.data(),32);
            if (i.rready) {
                reads.pop_front();
                --reservedR;
                if (o.last) --nr;
            }
        }
        if (!acks.empty() && acks.front().first<=t) {
            o.b=true; o.bid=acks.front().second;
            if (i.bready) {acks.pop_front(); --reservedB; --nw;}
        }
        if (!writes.empty() && writes.front().when==t) {
            const auto &w=writes.front().cmd;
            const auto &v=wd.front();
            if (w.last!=v.last) throw std::runtime_error("WLAST mismatch");
            for(unsigned j=0;j<32;j++)
                if (v.strb>>j&1) store[(w.off&~31u)+j]=v.data[j];
            if (w.last) acks.emplace_back(t+1,w.id);
            writes.pop_front(); wd.pop_front(); --claimed;
        }
        for (int k=0;k<4;k++) dram->tick();
        scheduleBank();
        if (fire) {
            queue.push_back(c);
            if (c.write) {++claimed; reservedB+=last;}
            else ++reservedR;
            if (last) {addr.reset(); beat=0;}
            else ++beat;
        }
        if ((!valid || last) && (preferRead?wantW:wantR)) preferRead=!preferRead;
        if (i.aw && o.awready) {aw.emplace(i); ++nw;}
        if (i.ar && o.arready) {ar.emplace(i); ++nr;}
        if (i.w && o.wready) wd.push_back(i);
        ++t;
        return o;
    }
};
}
DDRController *create_ddr(uint8_t *p) {return new Fast(p);}
