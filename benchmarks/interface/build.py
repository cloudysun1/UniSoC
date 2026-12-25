from pathlib import Path
import sys
root=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(root/'benchmarks/generalization'))
import prepare as prep
out=root/'out/interface/fw'
prep.out=out
out.mkdir(exist_ok=True,parents=True)
src=Path(__file__).resolve().parent
prep.compile_one('kernel',src/'affine.c',gpu=True)
prep.compile_one('affine',src/'host.c')
prep.compile_one('stride',src/'host.c',flags=['-DCONCURRENT'])
# Instrument a private copy of the launch sequence so ordinary firmware stays untouched.
header=(root/'sw/include/soc_runtime.h').read_text()
launch=header[header.index('static inline void vx_launch_kernel'):header.index('static inline uint64_t vx_wait_done')]
launch=launch.replace('vx_launch_kernel','marked')
for i,cmd in enumerate(['mmio_write64(SOC_VORTEX_BASE + VX_MMIO_CTRL, 0ULL);',
                       'vx_dcr_write(VX_DCR_KMU_STARTUP_ADDR0,','for (volatile int d = 0; d < 16;',
                       'mmio_write64(SOC_VORTEX_BASE + VX_MMIO_CTRL, VX_CTRL_START);']):
    assert launch.count(cmd)==1
    launch=launch.replace(cmd,f't{i+1}=soc_rdcycle();\n  '+cmd)
probe='''#include "soc_runtime.h"
static uint64_t t1,t2,t3,t4;
'''+launch+'''
int main(void) {
    uint64_t t0=soc_rdcycle();
    marked(SOC_GPU_KERNEL_BASE,SOC_GPU_KERNEL_ENTRY,SOC_SHARED_ARG_BASE,2,16);
    uint64_t t5=soc_rdcycle();
    uint64_t status;
    do { status=mmio_read64(SOC_VORTEX_BASE+VX_MMIO_STATUS); } while(!(status & VX_STATUS_DONE));
    uint64_t t6=soc_rdcycle();
    uint64_t gpu=mmio_read64(SOC_VORTEX_BASE+VX_MMIO_GPU_CYCLES);
    uint64_t t7=soc_rdcycle();
    unsigned errors=gpu==0;
    soc_emit_metric("assert_cycles",t1-t0);
    soc_emit_metric("release_cycles",t2-t1);
    soc_emit_metric("dcr_cycles",t3-t2);
    soc_emit_metric("spin_cycles",t4-t3);
    soc_emit_metric("start_cycles",t5-t4);
    soc_emit_metric("poll_cycles",t6-t5);
    soc_emit_metric("read_cycles",t7-t6);
    soc_emit_metric("gpu_cycles",gpu);
    soc_emit_metric("roi_cycles",t7-t0);
    soc_emit_metric("errors",errors);
    uart_puts(errors?"[FAIL] stages\\n":"[PASS] stages\\n");
    return errors;
}
'''
(out/'stages.c').write_text(probe)
prep.compile_one('stages',out/'stages.c')
prep.compile_one('boundary',src/'boundary.c')
