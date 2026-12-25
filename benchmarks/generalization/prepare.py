"""Compile one fixed firmware set for the single-hart, 4-thread points."""
from pathlib import Path
import json,math,random,struct,subprocess,hashlib

root=Path(__file__).resolve().parents[2]
src=Path(__file__).resolve().parent
out=root/'out/generalization/fw'
out.mkdir(parents=True,exist_ok=True)

def compile_one(target, path, gpu=False, flags=()):
    link='kernels/linker_gpu.ld' if gpu else 'common/linker_cpu.ld'
    start='kernels/vx_kernel_start.S' if gpu else 'common/start.S'
    subprocess.run(['riscv64-unknown-elf-gcc','-march=rv64imafd'+('' if gpu else 'c'),
                    '-mabi=lp64d','-mcmodel=medany','-O2','-ffreestanding','-nostdlib','-nostartfiles',
                    '-static','-Wall','-Wextra','-I'+str(out),'-Iout/generalization/xy2/sw/include',
                    '-Isw/include',*flags,'-T','sw/'+link,'sw/'+start,path,'-o',out/(target+'.elf'),'-lgcc'],
                    check=True,cwd=root)
    subprocess.run(['riscv64-unknown-elf-objcopy','-O','binary',out/(target+'.elf'),out/(target+'.bin')],check=True)

def fixtures():
    order=list(range(1024))
    random.Random(772).shuffle(order)
    links=bytearray(65536)
    for i,j in zip(order,order[1:]+order[:1]):
        struct.pack_into('<I',links,i*64,j)
    (out/'links.bin').write_bytes(links)

    # Actual final prompt position captured in layer 10 of the host prefill.
    layer=10
    data=(root/'results/qwen36/input.f32').read_bytes()
    assert len(data)==36*4096*4
    x=data[layer*16384:(layer+1)*16384]
    key=f'model.layers.{layer}.self_attn.k_proj.weight'
    model=root/'benchmarks/models/Qwen3-8B'
    index=json.loads((model/'model.safetensors.index.json').read_text())['weight_map']
    with (model/index[key]).open('rb') as f:
        size,=struct.unpack('<Q',f.read(8))
        spec=json.loads(f.read(size))[key]
        assert spec['shape']==[1024,4096] and spec['dtype']=='BF16'
        f.seek(8+size+spec['data_offsets'][0])
        w=b''.join(b'\0\0'+v for v, in struct.iter_unpack('2s',f.read(8*4096*2)))
    vals=struct.unpack('<4096f',x)
    ref=[math.fsum(a*b for a,b in zip(vals,struct.unpack_from('<4096f',w,r*16384))) for r in range(8)]
    (out/'input.f32').write_bytes(x)
    (out/'output.f32').write_bytes(struct.pack('<8f',*ref))
    (out/'weights.f32').write_bytes(w)
    (out/'qwen_fixture.h').write_text('#define QROWS 8\n#define QINPUTS 1\n#define QBENCH "key8"\n#define QSHAPE "8x4096"\n#define QDIR "out/generalization/fw/"\n')

if __name__=='__main__':
    fixtures()
    compile_one('chase',src/'chase.c')
    for name, flags in [('gather',[]),('mixed',['-DMIXED']),('gemm',['-DMATMUL'])]:
        compile_one(name,src/'host.c',flags=flags)
        if name!='mixed':
            compile_one(name+'_kernel',src/'gpu.c',True,flags)
    compile_one('key8',root/'sw/workloads/04_qwen_qproj.c')
    compile_one('key8_kernel',root/'sw/kernels/qwen_qproj_kernel.c',True)
    for f in sorted(out.glob('*.bin')):
        print(f.name,hashlib.sha256(f.read_bytes()).hexdigest())
