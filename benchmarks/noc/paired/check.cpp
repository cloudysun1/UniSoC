// Replay the same timestamped offers independently, respecting each DUT's ready.
#include "VConstellation_NoC.h"
#include "popnet_api.hh"
#include <array>
#include <cmath>
#include <deque>
#include <iostream>
#include <map>
#include <random>
#include <memory>
#include <stdexcept>
#include <vector>

using namespace std;
struct Rtl {
    VConstellation_NoC dut;
    unsigned source[5]{};
    bool head[5]{}, tail[5]{};
    static uint32_t word(uint32_t id, unsigned idx) {
        if (!idx) return id;
        uint32_t value = (id * 0x9e3779b9u) ^ (0x7124acdbu * idx);
        return idx==12 ? value & 0xfffu : value;
    }
    void edge(bool high, bool reset) {
        dut.clock = high;
        dut.reset = reset;
#define CLK(i) dut.io_router_clocks_##i##_clock=high; dut.io_router_clocks_##i##_reset=reset
        CLK(0); CLK(1); CLK(2); CLK(3);
#undef CLK
        dut.eval();
    }
    void step(PopCycle &c, bool reset=false) {
#define DRIVE(i) { auto &f=c.in[i]; \
    dut.io_ingress_##i##_flit_valid=f.token!=0; \
    dut.io_ingress_##i##_flit_bits_head=f.head; \
    dut.io_ingress_##i##_flit_bits_tail=f.tail; \
    dut.io_ingress_##i##_flit_bits_egress_id=f.dest; \
    for (unsigned k=0;k<13;++k) dut.io_ingress_##i##_flit_bits_payload[k]=word(f.token,k); \
    dut.io_egress_##i##_flit_ready=c.ready[i]; }
        DRIVE(0) DRIVE(1) DRIVE(2) DRIVE(3) DRIVE(4)
#undef DRIVE
        edge(false, reset);
#define SAMPLE(i) c.accepted[i]=c.in[i].token && dut.io_ingress_##i##_flit_ready; \
    if (dut.io_egress_##i##_flit_valid && c.ready[i]) { \
        c.out[i]=dut.io_egress_##i##_flit_bits_payload[0]; \
        source[i]=dut.io_egress_##i##_flit_bits_ingress_id; \
        head[i]=dut.io_egress_##i##_flit_bits_head; \
        tail[i]=dut.io_egress_##i##_flit_bits_tail; \
        if (!c.out[i]) throw runtime_error("Corrupt payload"); \
        for (unsigned k=1;k<13;++k) \
            if (dut.io_egress_##i##_flit_bits_payload[k]!=word(c.out[i],k)) \
                throw runtime_error("Payload corruption in physical flit"); }
        SAMPLE(0) SAMPLE(1) SAMPLE(2) SAMPLE(3) SAMPLE(4)
#undef SAMPLE
        edge(true, reset);
    }
    Rtl() {
        PopCycle c;
        for (int i=0;i<6;++i) step(c,true);
    }
};
struct Item { int start; unsigned src; PopOffer f; };
using Trace=vector<Item>;
void packet(Trace &t, int at, unsigned src, unsigned dst, unsigned len) {
    for (unsigned j=0;j<len;++j)
        t.push_back({at+int(j),src,{t.size()+1,dst,j==0,j+1==len}});
}
struct Stats {
    vector<int> injected, delivered;
    double latency=0;
    int last=0, stalls=0;
};
int depth, vcs, yFirst, bits, combine, cols, rows;
bool ddr = false;
Stats simulate(const Trace &trace, bool backpressure, bool rtl) {
    unique_ptr<PopNetwork> net;
    unique_ptr<Rtl> fabric;
    if (rtl) fabric=make_unique<Rtl>();
    else {
        net.reset(popnet_create(depth,vcs,yFirst,bits,combine,cols,rows));
        if (!net) throw runtime_error("Invalid PopNet configuration");
    }
    // SoC mode moves the single egress slot into the AXI adapter.
    const char *mode = getenv("SOC_DDR_EGRESS");
    const bool external = ddr && !rtl && (bits>=396 || (mode && string(mode)=="shared"));
    if (external) net->externalEgress(4);
    uint64_t slot=0;
    array<deque<Item>,5> queues;
    map<pair<int,int>,deque<uint64_t>> expected;
    for (const auto &i : trace) {
        queues[i.src].push_back(i);
        expected[{i.src,i.f.dest}].push_back(i.f.token);
    }
    Stats s;
    s.injected.resize(trace.size()+1,-1);
    s.delivered.resize(trace.size()+1,-1);
    size_t pending=trace.size();
    for (int t=0; pending || t<=s.last+5; ++t) {
        if (t>100000) throw runtime_error("Network did not drain");
        PopCycle c;
        for (int i=0;i<5;i++) {
            c.ready[i]=!backpressure || (t+i*7)%19>=7;
            if (!queues[i].empty() && queues[i].front().start<=t)
                c.in[i]=queues[i].front().f;
        }
        // Repeat the independent stalls with a slower memory endpoint.
        const bool memoryReady=c.ready[4] && t%5==0 && t%1563>=71;
        if (ddr) c.ready[4]=external ? !slot : memoryReady;
        if (rtl) fabric->step(c);
        else {
            bool idle=!net->active();
            for (const auto &offer : c.in) idle &= !offer.token;
            if (idle) net->idle(1);
            else net->step(c);
        }
        if (external) {
            if (slot && c.out[4]) throw runtime_error("Egress slot overflow");
            if (c.out[4]) slot=c.out[4];
            c.out[4]=memoryReady ? slot : 0;
            if (memoryReady) slot=0;
        }
        for (int i=0;i<5;i++) {
            if (c.accepted[i]) {
                s.injected.at(c.in[i].token)=t;
                queues[i].pop_front();
            } else if (c.in[i].token) ++s.stalls;
            uint64_t id=c.out[i];
            if (!id) continue;
            const auto &msg=trace.at(id-1);
            if (rtl && (fabric->source[i]!=msg.src || fabric->head[i]!=msg.f.head ||
                        fabric->tail[i]!=msg.f.tail))
                throw runtime_error("Corrupt packet framing or source");
            auto &q=expected[{msg.src,i}];
            if (q.empty() || q.front()!=id || s.injected[id]<0)
                throw runtime_error(string(rtl ? "RTL" : "PopNet")+" misroute or reorder id="+to_string(id)+" expected="+to_string(q.empty()?0:q.front())+" t="+to_string(t));
            q.pop_front();
            s.delivered[id]=t;
            s.latency+=t-s.injected[id];
            s.last=t;
            --pending;
        }
    }
    if (net && net->active()) throw runtime_error("PopNet stayed active");
    s.latency/=trace.size();
    return s;
}
int main(int argc, char **argv) {
    Verilated::commandArgs(argc,argv);
    Verilated::threadContextp()->threads(1);
    ddr=argc>8 && string(argv[8])=="--ddr";
    depth=stoi(argv[1]); vcs=stoi(argv[2]); yFirst=stoi(argv[3]);
    bits=argc>4 ? stoi(argv[4]) : 396;
    combine=argc>5 ? stoi(argv[5]) : vcs==2;
    cols=argc>6 ? stoi(argv[6]) : 2;
    rows=argc>7 ? stoi(argv[7]) : 2;
    cout<<"case,flits,rtl_latency,popnet_latency,rtl_last,popnet_last,rtl_stalls,popnet_stalls,inject_mismatch,delivery_mismatch,max_cycle_delta\n";
    auto check=[](string name,const Trace &t,bool bp=false) {
        auto r=simulate(t,bp,true), p=simulate(t,bp,false);
        int inject=0,delivery=0,delta=0;
        for (size_t i=1;i<=t.size();++i) {
            inject+=p.injected[i]!=r.injected[i];
            delivery+=p.delivered[i]!=r.delivered[i];
            delta=max(delta,abs(p.delivered[i]-r.delivered[i]));
            if (getenv("NOC_TRACE") && i<=24)
                cerr<<name<<" "<<i<<" rtl "<<r.injected[i]<<"/"<<r.delivered[i]
                    <<" pop "<<p.injected[i]<<"/"<<p.delivered[i]<<"\n";
        }
        cout<<name<<","<<t.size()<<","<<r.latency<<","<<p.latency<<","<<r.last<<","<<p.last<<","
            <<r.stalls<<","<<p.stalls<<","<<inject<<","<<delivery<<","<<delta<<endl;
    };
    for (int m=0;m<2;++m) for (int s=2;s<5;++s) if (m!=1 || s!=2) {
        Trace a,b;
        for (int j=0;j<12;++j) {
            packet(a,j*40,m,s,1);
            packet(b,j*40,s,m,3);
        }
        check("req"+to_string(m)+to_string(s),a);
        check("rsp"+to_string(s)+to_string(m),b);
    }
    Trace stream,hot,mix,burst;
    for (int j=0;j<128;++j) {
        packet(stream,j,0,4,1);
        packet(hot,j,0,4,1);
        packet(hot,j,1,4,1);
        packet(burst,j*10,0,4,10);
        packet(mix,j*3,0,2+j%3,j%3+1);
        packet(mix,j*2,1,4,j%2+1);
        packet(mix,j*3,4,j%2,j%3+1);
        packet(mix,j*4,3,0,2);
        packet(mix,j*5,2,0,1);
    }
    check("stream",stream);
    check("hotspot",hot);
    check("burst",burst);
    check("mixed",mix);
    check("sink_blocked",mix,true);
    // Held-out traffic. Include bubbles within packets, random flow changes,
    // long bursts crossing VC depth, and independent sink blocking.
    for (unsigned seed : {7, 31, 223}) {
        mt19937 rng(seed);
        Trace t;
        for (unsigned src=0;src<5;++src) {
            int at=0;
            for (int n=0;n<160;++n) {
                unsigned dst=src==0 ? 2+rng()%3 : src==1 ? 4 : src==2 ? 0 : rng()%2;
                unsigned len=(rng()%6==0 ? 1+rng()%21 : 1+rng()%3);
                at+=rng()%8;
                for (unsigned j=0;j<len;++j) {
                    at+=1+rng()%3;
                    t.push_back({at,src,{t.size()+1,dst,j==0,j+1==len}});
                }
            }
        }
        check("random_"+to_string(seed),t,seed!=7);
    }
}
