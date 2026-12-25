#if OP==4 || OP==5 || defined(USE_CHAIN)
__asm__(".pushsection .rodata\n.balign 64\nlinks:\n"
        ".incbin \"out/confidence/fw/links.bin\"\n.popsection");
extern const volatile uint32_t links[256][16];
static __attribute__((noinline)) uint32_t walk(unsigned n) {
    uint32_t p=0,sum=0;
    for(unsigned i=0;i<n;i++) {
        p=links[p][0];
        sum+=p;
    }
    return sum+p;
}
#endif
