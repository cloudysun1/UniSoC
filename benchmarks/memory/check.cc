// Independent AXI masters replay an identical offer stream per engine. The
// downstream NI has one address channel per flit and serializes AW + W.
#include "ddr_api.hh"
#include <algorithm>
#include <array>
#include <cstdint>
#include <chrono>
#include <cstring>
#include <deque>
#include <dlfcn.h>
#include <iostream>
#include <iomanip>
#include <memory>
#include <random>
#include <stdexcept>
#include <string>
#include <vector>
#include <unordered_map>
using namespace std;
using Word = array<uint8_t,32>;
constexpr uint64_t base=0x80000000;
struct Test {
    string name;
    unsigned count, writePct, stride, maxOut, beats;
    bool stalls=false, dual=false;
};
static const Test suite[] = {
    {"single_read",1,0,32,1,1}, {"single_write",1,100,32,1,1},
    {"seq_read",512,0,64,64,2}, {"seq_write",512,100,64,64,2},
    {"random",512,0,0,32,1}, {"row_hit",256,0,32,32,1},
    {"row_conflict",256,0,1048576,32,1}, {"banks",256,0,8192,32,1},
    {"mix25",512,25,64,32,1}, {"mix50",512,50,64,32,1}, {"mix75",512,75,64,32,1},
    {"cpu_gpu",768,40,64,64,1,false,true},
    {"dual_pressure",768,50,0,64,1,true,true},
    {"out1",128,0,64,1,2}, {"out4",256,0,64,4,2}, {"out16",256,0,64,16,2},
    {"backpressure",512,45,64,64,2,true}, {"masked",128,100,32,16,1,true},
    {"refresh",2048,0,64,16,2}, {"long_burst",48,40,256,16,8,true},
    {"narrow",256,50,32,8,1,true}, {"bursty",2048,47,64,32,1,true,true},
    {"wrap",64,50,128,16,4,true}, {"fixed",64,50,128,16,4,true},
};
void check(bool ok, const string &s) {
    if(!ok) throw runtime_error(s);
}
NewDDR load(const char *path) {
    auto h=dlopen(path,RTLD_NOW|RTLD_LOCAL);
    if(!h)throw runtime_error(dlerror());
    auto f=reinterpret_cast<NewDDR>(dlsym(h,"create_ddr"));
    check(f,"create_ddr");
    return f;
}
struct Metric {
    unsigned t=0,acts=0,refs=0,rds=0,wrs=0,pre=0,blocks=0,bytes=0;
    vector<unsigned> accept,complete,cmd;
    string signature;
    double latency(int source=-1) const {
        double sum=0; unsigned n=0;
        for(unsigned k=0;k<complete.size();k++) if(source<0 || k%2==unsigned(source)) {
            sum+=complete[k]-accept[k]; n++;
        }
        return sum/n;
    }
    double bw() const {return double(bytes)/t;}
    double steady() const {
        // Sequential transfers all have the same size, and retire in order.
        unsigned n=complete.size(), a=n/8, b=7*n/8;
        return double(bytes/n)*(b-a)/(complete[b]-complete[a]);
    }
};
struct Job {
    DDRInput a{};
    unsigned seq=0, sent=0, recv=0;
    unsigned off(unsigned beat) const {
        unsigned a0=(a.addr-base)&~31u;
        if(a.burst==0)return a0;
        if(a.burst==2) {
            unsigned mask=(a.len+1)*32-1;
            return (a0&~mask)|((a0+beat*32)&mask);
        }
        return a0+beat*32;
    }
};

void stable(const DDRInput &old,const DDROutput &p,const DDROutput &o) {
    if(p.r&&!old.rready)
        check(o.r && o.last==p.last && o.rid==p.rid && !memcmp(o.data,p.data,32),"R changed on stall");
    if(p.b&&!old.bready)check(o.b&&o.bid==p.bid,"B changed on stall");
}

// Regression for the historical RDATA stability failure. Verify a masked
// write and a second read after releasing the stalled response.
void sameAddress(NewDDR create,uint8_t *mem) {
    memset(mem,0,64);
    unique_ptr<DDRController> m(create(mem));
    DDRInput i{},prev{};
    DDROutput po{};
    int state=0;
    for(unsigned t=0;t<1000;t++) {
        i={}; i.addr=base; i.id=0xaffff;
        i.rready=state>=4 && state!=7; i.bready=true;
        if(state==0||state==5)i.ar=true;
        if(state==2)i.aw=true;
        if(state==3){i.w=i.last=true;i.strb=0x5;memset(i.data,0x42,32);}
        auto o=m->step(i);stable(prev,po,o);prev=i;po=o;
        if(state==0&&o.arready)state++;
        else if(state==1&&o.r)state++;
        else if(state==2&&o.awready)state++;
        else if(state==3&&o.wready)state=7;
        else if(state==7&&o.b){check(o.bid==i.id,"B ID");state=4;}
        else if(state==4&&o.r) {check(o.data[0]==0,"old data");state++;}
        else if(state==5&&o.arready)state++;
        else if(state==6&&o.r) {
            check(o.rid==i.id&&o.data[0]==0x42&&o.data[1]==0&&o.data[2]==0x42,"new data");
            return;
        }
    }
    throw runtime_error("Stalled read deadlock");
}

Metric run(NewDDR create,const Test &test,uint8_t *mem,bool trace) {
    unique_ptr<DDRController> m(create(mem));
    Metric v; v.signature=m->signature(); v.complete.resize(test.count);
    vector<Job> jobs(test.count);
    unordered_map<unsigned,Word> expected;
    mt19937 gen(0x571927);
    for(unsigned k=0;k<test.count;++k){
        auto &job=jobs[k]; auto &a=job.a; job.seq=k;
        bool gpu=test.dual && (k&1);
        a.aw=gen()%100<test.writePct; a.ar=!a.aw;
        a.len=(test.dual?(gpu?1:2):test.beats)-1;
        a.id=(gpu?0x10000:0)|(k&1023);
        unsigned addr=test.stride?(test.stride*(test.dual?k/2:k)):(gen()%65536)*64;
        addr&=0x7ffffff;
        if(gpu)addr+=1<<27;
        if(a.aw)addr+=1<<28;
        if(test.name=="wrap"){a.burst=2;addr+=64;}
        if(test.name=="fixed")a.burst=0;
        if(test.name=="narrow") {
            a.size=k%5;
            addr+=(k*13)&(32-(1u<<a.size));
        }
        a.addr=base+addr;
        for(unsigned j=0;j<=a.len;j++) {
            unsigned off=job.off(j);
            Word &w=expected[off];
            for(auto &b:w)b=gen();
            memcpy(mem+off,w.data(),32);
            v.bytes+=32;
        }
    }
    unsigned next=0,done=0;
    deque<Job*> rq,bq;
    Job *data=nullptr;
    DDRInput prev{}; DDROutput po{};
    bool offering=false;
    for(unsigned t=0;done<test.count;++t) {
        check(t<500000,"Timeout "+test.name);
        DDRInput i{};
        if(data) {
            i.w=true; i.last=data->sent==data->a.len;
            i.strb=test.name=="masked"?(data->seq%5?0x55aa33cc:0):0xffffffff;
            if(test.name=="narrow")i.strb=((1u<<(1u<<data->a.size))-1)<<(data->a.addr%32);
            for(unsigned b=0;b<32;b++)i.data[b]=data->seq*11+data->sent+b;
        } else if(next<test.count && (offering || (next-done<test.maxOut && (test.name!="bursty" || t%343>=111)))){
            i=jobs[next].a;
            offering=true;
        }
        if(test.stalls) {
            i.rready=(t%103)>52 && t%5; i.bready=(t%139)>79 && t%7;
        }
        auto o=m->step(i);
        stable(prev,po,o);prev=i;po=o;
        if(trace) cerr<<t<<" "<<(i.ar&&o.arready?"AR":i.aw&&o.awready?"AW":i.w&&o.wready?"W":"-")
            <<(o.activate?" ACT":"")<<(o.precharge?" PRE":"")<<(o.read?" RD":"")
            <<(o.write?" WR":"")<<(o.refresh?" REF":"")<<(o.r?" R":"")<<(o.b?" B":"")<<"\n";
        v.acts+=o.activate; v.refs+=o.refresh; v.rds+=o.read; v.wrs+=o.write;v.pre+=o.precharge;
        v.blocks+=(i.aw&&!o.awready)||(i.ar&&!o.arready)||(i.w&&!o.wready);
        unsigned flags=o.activate+2*o.precharge+4*o.read+8*o.write+16*o.refresh;
        if(flags)v.cmd.push_back(32*t+flags);
        if((i.ar&&o.arready)||(i.aw&&o.awready)){
            v.accept.push_back(t);
            if(i.aw){data=&jobs[next];bq.push_back(data);}
            else rq.push_back(&jobs[next]);
            ++next; offering=false;
        }
        if(i.w&&o.wready){
            auto &w=expected.at(data->off(data->sent++));
            for(unsigned k=0;k<32;k++)if(i.strb>>k&1)w[k]=i.data[k];
            if(i.last)data=nullptr;
        }
        if(o.r&&i.rready){
            check(!rq.empty(),"Unexpected R");
            Job *j=rq.front();
            check(o.rid==j->a.id && o.last==(j->recv==j->a.len),"RID/RLAST");
            unsigned off=j->off(j->recv++);
            check(!memcmp(expected.at(off).data(),o.data,32),"Read payload off="+to_string(off));
            if(o.last){++done; v.complete[j->seq]=t; rq.pop_front();}
        }
        if(o.b&&i.bready) {
            check(!bq.empty() && bq.front()->a.id==o.bid && bq.front()->sent==bq.front()->a.len+1,"BID/WLAST");
            v.complete[bq.front()->seq]=t;
            bq.pop_front(); ++done;
        }
        v.t=t+1;
    }
    check(32*(v.rds+v.wrs)==v.bytes,"DFI command count");
    if(test.name=="refresh")check(v.refs,"Missing refresh");
    for(auto &[off,w]:expected)check(!memcmp(mem+off,w.data(),32),"Write payload off="+to_string(off));
    return v;
}

// Timed long stream with no scoreboard allocations in the hot loop.
// Keep data constant, check ID, last and response count while measuring.
void speed(NewDDR create, const char *engine, unsigned rep, uint8_t *mem) {
    unique_ptr<DDRController> m(create(mem));
    constexpr unsigned count=65536;
    unsigned sent=0, received=0, refs=0, t=0;
    auto begin=chrono::steady_clock::now();
    while(received<count) {
        DDRInput i{};
        i.ar=sent<count;
        i.id=sent;
        i.addr=base+sent*64;
        auto o=m->step(i);
        refs+=o.refresh;
        if(i.ar&&o.arready)++sent;
        if(o.r) {
            if(!o.last || o.rid!=received || received>=sent)throw runtime_error("speed RID/RLAST");
            ++received;
        }
        if(++t>2000000)throw runtime_error("speed timeout");
    }
    double sec=chrono::duration<double>(chrono::steady_clock::now()-begin).count();
    cout<<engine<<','<<rep<<','<<received<<','<<t<<','<<refs<<','<<sec<<','<<t/sec<<endl;
}

int main(int argc,char **argv) {
    if(argc<3)return 2;
    auto rtl=load(argv[1]), fast=load(argv[2]);
    unique_ptr<uint8_t,decltype(&free)> buffer((uint8_t*)calloc(512,1<<20),free);
    check(buffer.get()!=nullptr,"Memory allocation failed");
    if(argc==4 && string(argv[3])=="--speed") {
        cout<<"engine,rep,reads,cycles,refreshes,seconds,cycles_per_second"<<endl;
        for(unsigned k=0;k<5;k++) {
            speed(rtl,"rtl",k,buffer.get());
            speed(fast,"fast",k,buffer.get());
        }
        return 0;
    }
    sameAddress(rtl,buffer.get()); sameAddress(fast,buffer.get());
    cout<<setprecision(12)<<"case,tx,rtl_cycles,fast_cycles,rtl_latency,fast_latency,rtl_bytes_per_cycle,fast_bytes_per_cycle,rtl_act,rtl_pre,rtl_rd,rtl_wr,rtl_refresh,rtl_blocks,fast_blocks,admission_diff,response_diff,commands_equal,rtl_cpu,fast_cpu,rtl_gpu,fast_gpu,rtl_steady,fast_steady\n";
    for(auto &test:suite) {
        if(argc>3 && test.name!=argv[3])continue;
        cerr<<test.name<<endl;
        auto r=run(rtl,test,buffer.get(),argc>3);
        auto f=run(fast,test,buffer.get(),argc>3);
        check(r.signature==f.signature,"Controller config mismatch");
        unsigned da=0,dc=0;
        for(unsigned j=0;j<test.count;j++) {
            da+=r.accept[j]!=f.accept[j]; dc+=r.complete[j]!=f.complete[j];
        }
        cout<<test.name<<','<<test.count<<','<<r.t<<','<<f.t<<','<<r.latency()<<','<<f.latency()<<','
            <<r.bw()<<','<<f.bw()<<','<<r.acts<<','<<r.pre<<','<<r.rds<<','<<r.wrs<<','<<r.refs<<','
            <<r.blocks<<','<<f.blocks<<','<<da<<','<<dc<<','<<(r.cmd==f.cmd);
        if(test.dual)cout<<','<<r.latency(0)<<','<<f.latency(0)<<','<<r.latency(1)<<','<<f.latency(1);
        else cout<<",,,,";
        if(test.name=="seq_read" || test.name=="seq_write")cout<<','<<r.steady()<<','<<f.steady();
        else cout<<",,";
        cout<<endl;
    }
}
