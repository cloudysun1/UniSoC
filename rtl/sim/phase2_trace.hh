// Passive probe for the pinned Verilator build. Sample data before a rising
// edge and use the RTL transfer counters after it to detect accepted flits.
#include "Vsoc_top___024root.h"
class TrafficProbe {
    FILE *fp;
    FILE *storeMasks = nullptr;
    FILE *hostEvents = nullptr;
    uint64_t sample = 0;
    uint64_t req[2]{}, nread=0, nwrite=0;
    VlWide<13> hdr[2];
    bool r,b;
#define NOC(x) root->soc_top__DOT__u_constellation__DOT__##x
#define DDR(x) root->soc_top__DOT__u_ddr4__DOT__##x
#define XS_MISS(x) root->soc_top__DOT__u_xs_complex__DOT__u_xstop__DOT__core_with_l2__DOT__core__DOT__memBlock__DOT__inner_dcache__DOT__dcache__DOT__missQueue__DOT__parallel_pipe_regs_0_##x
#define XS_CSR_VALID root->soc_top__DOT__u_xs_complex__DOT__u_xstop__DOT__core_with_l2__DOT__core__DOT__backend__DOT__inner_intRegion__DOT__intExuBlock__DOT__exuALU0_AluCsrFenceLink__DOT__csr__DOT__csrMod__DOT__normalCSRValid
    void event(uint64_t t,char point, unsigned src, char op, uint64_t addr, unsigned beats,unsigned id) {
        fprintf(fp,"%llu,%c,%u,%c,%llx,%u,%u\n",(unsigned long long)t,point,src,op,
                (unsigned long long)addr,beats,id);
    }
  public:
    TrafficProbe() {
        const char *path=getenv("SOC_TRAFFIC");
        fp=path ? fopen(path,"w") : nullptr;
        if(!fp) throw std::runtime_error("SOC_TRAFFIC path");
        fprintf(fp,"cycle,point,src,op,addr,beats,id\n");
        if (const char *masks = getenv("SOC_STORE_MASKS")) {
            storeMasks = fopen(masks, "w");
            if (!storeMasks) throw std::runtime_error("SOC_STORE_MASKS path");
            fprintf(storeMasks, "cycle,addr,allocation,full,mask\n");
        }
        if (const char *events = getenv("SOC_HOST_EVENTS")) {
            hostEvents = fopen(events, "w");
            if (!hostEvents) throw std::runtime_error("SOC_HOST_EVENTS path");
            fprintf(hostEvents, "cycle,event\n");
        }
    }
    ~TrafficProbe(){
        fclose(fp);
        if (storeMasks) fclose(storeMasks);
        if (hostEvents) fclose(hostEvents);
    }
    void before(Vsoc_top___024root *root) {
        // Store source on the pinned XS D-cache miss queue's store pipe.
        if (storeMasks && XS_MISS(req_source) == 1 &&
            (XS_MISS(alloc) || XS_MISS(merge))) {
            fprintf(storeMasks, "%llu,%llx,%u,%u,%llx\n",
                    (unsigned long long)sample,
                    (unsigned long long)XS_MISS(req_addr),
                    unsigned(XS_MISS(alloc)), unsigned(XS_MISS(req_full_overwrite)),
                    (unsigned long long)XS_MISS(req_store_mask));
        }
        if (hostEvents && XS_CSR_VALID)
            fprintf(hostEvents, "%llu,csr\n", (unsigned long long)sample);
        ++sample;
        hdr[0]=NOC(u_ni_xs__DOT__req_out_flit);
        hdr[1]=NOC(u_ni_vx_mst__DOT__req_out_flit);
        r=DDR(s_axi_rvalid); b=DDR(s_axi_bvalid);
    }
    void after(Vsoc_top *top, uint64_t t) {
        auto root=top->rootp;
        for(unsigned i=0;i<2;i++){
            auto cnt=NOC(stat_vn_req_flits)[i];
            if(cnt!=req[i]) {
                req[i]=cnt;
                const auto &h=hdr[i];
                if(h[12] & 0x800) {
                    uint64_t addr=(uint64_t(h[9])<<32)|h[8];
                    if (hostEvents && !i && addr == 0x40600ff8 && !(h[11]>>31))
                        fprintf(hostEvents, "%llu,counter_read\n", (unsigned long long)t);
                    if(addr>=0x80000000 && addr<0xa0000000)
                        event(t,'I',i,(h[11]>>31)?'W':'R',addr,((h[11]>>7)&255)+1,(h[11]>>15)&65535);
                }
            }
        }
        if(top->stat_mem_read_reqs!=nread) {
            nread=top->stat_mem_read_reqs;
            event(t,'M',DDR(arid)>>16,'R',DDR(araddr),DDR(arlen)+1,DDR(arid)&65535);
        }
        if(top->stat_mem_write_reqs!=nwrite) {
            nwrite=top->stat_mem_write_reqs;
            event(t,'M',DDR(awid)>>16,'W',DDR(awaddr),DDR(awlen)+1,DDR(awid)&65535);
        }
        if(!r && DDR(s_axi_rvalid) && DDR(s_axi_rlast))
            event(t,'D',DDR(s_axi_rid)>>16,'R',0,0,DDR(s_axi_rid)&65535);
        if(!b && DDR(s_axi_bvalid))
            event(t,'D',DDR(s_axi_bid)>>16,'W',0,0,DDR(s_axi_bid)&65535);
    }
#undef DDR
#undef XS_MISS
#undef XS_CSR_VALID
#undef NOC
};
