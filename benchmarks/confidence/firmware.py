"""Generate immutable input vectors and independent host-side reference results."""
import math,random,struct,subprocess
from concurrent.futures import ThreadPoolExecutor
from design import ROOT, OUT, DEST, json, sys
from arch_check import sha
SRC=ROOT/'benchmarks/confidence'
FW=OUT/'fw'
CPU=['integer','divide','branch','dot','cold','hot','scan','store']
GPU=['copy','transpose','gather','triad','fma','matmul','conv','rotate']
MIX={'read_copy':8,'write_gather':10,'rw_triad':11,'walk_matmul':13}
Q={'q03':(3,'q',2),'k14':(14,'k',3),'v23':(23,'v',4),'q31':(31,'q',4)}
FAMILY=['CPU compute','CPU memory','GPU data','GPU compute','concurrent','Qwen slice']
NAMES=CPU+GPU+list(MIX)+list(Q)
MASK=(1<<32)-1
def compile_bin(d,src,gpu=False):
    key='gpu' if gpu else 'cpu'
    start,ld=('kernels/vx_kernel_start.S','kernels/linker_gpu.ld') if gpu else ('common/start.S','common/linker_cpu.ld')
    cmd=['riscv64-unknown-elf-gcc','-march=rv64imafd'+('' if gpu else 'c'),'-mabi=lp64d',
         '-mcmodel=medany','-O2','-ffreestanding','-nostdlib','-nostartfiles','-static',
         '-I'+str(d),'-Isw/include','-T','sw/'+ld,'sw/'+start,src,'-o',d/(key+'.elf'),'-lgcc']
    subprocess.run(cmd,cwd=ROOT,check=True)
    subprocess.run(['riscv64-unknown-elf-objcopy','-O','binary',d/(key+'.elf'),d/(key+'.bin')],check=True)
def array(name,v,kind='uint32_t'):
    return f'static const volatile {kind} {name}[]={{'+','.join(map(str,v))+'};\n'
def cpu_header(op):
    v=17
    a=''
    if op==0:
        for i in range(4096):
            v=((v^i)*1664525+1013904223)&MASK
            v^=v>>13
    if op==1:
        for i in range(1536):
            v=((((v+0x7031ab7)&MASK)//(3+(i&63)))^(v<<7))&MASK
    if op==2:
        for i in range(3072):
            v=((v*5+7+i) if v&2048 else (v>>1)^0x885431d5)&MASK
    if op==3:
        x=[(i*13+7)%53 for i in range(2048)]
        a=array('arr',x,'float')
        v=sum(i*j for i,j in zip(x,x[::-1]))
    if op in (4,5): v=32640*(1 if op==4 else 8)
    if op==6:
        x=[(103*i+7)%65521 for i in range(4096)]
        a=array('scan',x)
        v+=sum(x)
    if op==7:v+=sum(i*17+13 for i in range(192))
    return a+f'#define REF {v}u\n'
def kernel_header(op):
    n={8:512,9:256,10:512,11:512,12:128,13:256,14:512,15:256}[op]
    x=[(i*37+11)%251+1 for i in range(n+2)]
    y=[(i*7+17)%107+1 for i in range(n)]
    idx=list(range(n));random.Random(772).shuffle(idx)
    def oracle(i):
        if op==8:return x[i]
        if op==9:return x[i%16*16+i//16]
        if op==10:return x[idx[i]]
        if op==11:return x[i]+7*y[i]
        if op==12:return x[i]+192*y[i]
        if op==13:return sum(x[i//16*16+k]*y[k*16+i%16] for k in range(16))
        if op==14:return x[i]+2*x[i+1]+x[i+2]
        z=x[i]
        for k in range(32):z=(((z<<5)|(z>>27))^(0x9e3779b9+k))&MASK
        return z
    return (f'#define N {n}\n#ifdef DEVICE\n'+array('x',x)+array('y',y)+array('idx',idx)+
            '#else\n'+array('expected',[oracle(i) for i in range(n)])+'#endif\n')
def fixture(name,d):
    layer,kind,n=Q[name]
    root=ROOT/'benchmarks/models/Qwen3-8B'
    key=f'model.layers.{layer}.self_attn.{kind}_proj.weight'
    mapping=json.loads((root/'model.safetensors.index.json').read_text())['weight_map']
    with (root/mapping[key]).open('rb') as f:
        sz,=struct.unpack('<Q',f.read(8))
        spec=json.loads(f.read(sz))[key]
        assert spec['dtype']=='BF16' and spec['shape'][1]==4096
        f.seek(8+sz+spec['data_offsets'][0])
        w=b''.join(b'\0\0'+v for v, in struct.iter_unpack('2s',f.read(n*4096*2)))
    x=(ROOT/'results/qwen36/input.f32').read_bytes()[layer*16384:(layer+1)*16384]
    inputs=struct.unpack('<4096f',x)
    ref=[math.fsum(i*j for i,j in zip(inputs,struct.unpack_from('<4096f',w,r*16384))) for r in range(n)]
    (d/'input.f32').write_bytes(x)
    (d/'weights.f32').write_bytes(w)
    (d/'output.f32').write_bytes(struct.pack(f'<{n}f',*ref))
    (d/'qwen_fixture.h').write_text(f'#define QROWS {n}\n#define QINPUTS 1\n#define QBENCH "{name}"\n#define QSHAPE "{n}x4096"\n#define QDIR "{d.relative_to(ROOT)}/"\n')
def one(name):
    i=NAMES.index(name)
    d=FW/name
    d.mkdir(parents=True,exist_ok=True)
    if name in Q:
        fixture(name,d)
        compile_bin(d,ROOT/'sw/workloads/04_qwen_qproj.c')
        compile_bin(d,ROOT/'sw/kernels/qwen_qproj_kernel.c',True)
    else:
        op=MIX.get(name,i)
        stream=1+list(MIX).index(name) if name in MIX else 0
        h=f'#define NAME "{name}"\n#define OP {op}\n#define STREAM {stream}\n'
        (d/'case.h').write_text(h+(cpu_header(op) if name in CPU else kernel_header(op)))
        compile_bin(d,SRC/('cpu.c' if name in CPU else 'host.c'))
        if name not in CPU:compile_bin(d,SRC/'kernel.c',True)
    return dict(name=name,family=FAMILY[i//4],cpu=sha(d/'cpu.bin'),
                gpu=None if name in CPU else sha(d/'gpu.bin'),metric='projection_cycles' if name in Q else 'roi_cycles')
if __name__=='__main__':
    FW.mkdir(parents=True,exist_ok=True)
    order=list(range(256)); random.Random(6441).shuffle(order)
    data=bytearray(256*64)
    for u,v in zip(order,order[1:]+order[:1]):struct.pack_into('<I',data,64*u,v)
    (FW/'links.bin').write_bytes(data)
    with ThreadPoolExecutor(6) as pool:items=list(pool.map(one,NAMES))
    f=DEST/'firmware.json'
    if f.exists() and json.loads(f.read_text())!=items:raise ValueError('firmware changed')
    f.write_text(json.dumps(items,indent=2)+'\n')
    print('built',len(items),'firmware pairs')
