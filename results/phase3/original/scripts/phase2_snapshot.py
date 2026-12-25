"""Freeze the current measurement set only after checking both variants."""
import subprocess
from phase2_run import OUT, ROOT
from phase2_probes import PROBES
import run_compare as rc

extra = [
    'cmodel/gem5_ext/sbuffer.patch', 'cmodel/gem5_ext/train_filter.patch',
    'third_party/XS-GEM5/src/cpu/o3/lsq.cc',
    'third_party/XiangShan/src/main/scala/xiangshan/mem/sbuffer/Sbuffer.scala',
    'third_party/XiangShan/src/main/scala/xiangshan/mem/prefetch/L1PrefetchComponent.scala',
    'third_party/XiangShan/src/main/scala/xiangshan/cache/dcache/mainpipe/MissQueue.scala',
    'third_party/XiangShan/src/main/scala/xiangshan/cache/dcache/mainpipe/MainPipe.scala',
    'rtl/wrappers/soc_vortex_complex.sv', 'sw/workloads/01_noc_mem_bench.c',
    'sw/include/soc_mmap.h','sw/Makefile',
    *[f'sw/build/{name}.bin' for name in PROBES],
    *[f'sw/workloads/{name}.c' for name in PROBES if (ROOT/f'sw/workloads/{name}.c').exists()],
    'scripts/check_memory.py', 'benchmarks/memory/check.cc', 'rtl/noc/soc_noc_fifo.sv',
    'third_party/vortex/sim/common/simobject.h', 'third_party/vortex/hw/rtl/Vortex.sv',
    'third_party/vortex/hw/rtl/libs/VX_stream_buffer.sv',
    'third_party/XiangShan/src/main/scala/xiangshan/mem/pipeline/NewLoadUnit.scala',
    'third_party/XiangShan/src/main/scala/xiangshan/mem/prefetch/PrefetcherWrapper.scala',
    'benchmarks/memory/refresh_turnaround.cc','sw/workloads/09_flush_probe.c',
    'sw/build/09_flush_probe.bin','sw/kernels/vecadd_kernel.c','sw/workloads/02_vortex_vecadd.c',
    'cmodel/gem5_ext/cmo_service.patch','cmodel/gem5_ext/first_load.patch','third_party/XS-GEM5/src/cpu/o3/lsq.hh',
    'third_party/XS-GEM5/src/cpu/o3/lsq_unit.cc','third_party/XS-GEM5/src/mem/cache/prefetch/sms.cc',
    'third_party/XS-GEM5/src/mem/cache/prefetch/base.hh','third_party/XS-GEM5/src/mem/cache/prefetch/base.cc',
    'third_party/litedram/litedram/core/multiplexer.py',
    'Makefile', 'docs/phase2.md', 'scripts/run_compare.py','scripts/trace_rtl.sh',
    'scripts/build_constellation.py','benchmarks/noc/paired/check.cpp',
    'rtl/sim/phase2_trace.hh','rtl/sim/phase2.mk','rtl/sim/sim_main.cpp','rtl/sim/Makefile',
    'sw/workloads/03_hetero_concurrent.c','out/memory/base/libddr_fast.so',
    'out/memory/base/libddr_rtl.so','out/phase2/trace_soc',
    'results/memory_calibration/comparison_summary.json',
    'cmodel/gem5_ext/xs_stream.patch','cmodel/gem5_ext/llc_admission.patch',
    'third_party/vortex/hw/rtl/libs/VX_mem_to_axi.sv',
    'third_party/vortex/hw/rtl/Vortex_axi.sv',
    'third_party/XiangShan/src/main/scala/xiangshan/mem/prefetch/L1StreamPrefetcher.scala',
    'third_party/XiangShan/XSCache/src/main/scala/coupledL2/prefetch/Prefetcher.scala',
]
if __name__=='__main__':
    for point in ('shallow','yx'):
        manifest = OUT/point/'rtl/sha256.txt'
        subprocess.run(['sha256sum','--quiet','-c',manifest],check=True,cwd=ROOT)
        extra.extend(line.split(maxsplit=1)[1].strip() for line in manifest.read_text().splitlines()[:2])
    extra.extend(sorted((ROOT/'scripts').glob('phase2*.*')))
    for path in sorted(OUT.rglob('*')):
        if (path.is_file() and path.relative_to(OUT).parts[0] not in ('yx_alt','activated')
                and (path.suffix in ('.json','.csv','.bin','.md','.c','.log','.py') or path.name=='config.ini')
                and path.name!='config.json'):
            extra.append(path)
    rc.RESULTS_DIR = OUT
    rc.save_baseline({},extra,paired=False)
