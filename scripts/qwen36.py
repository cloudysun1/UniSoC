"""Full host Qwen3-8B prefill and trace-checked replay for two prompt tokens."""
import json
import re
import struct
import sys
from pathlib import Path
import numpy as np

root = Path(__file__).resolve().parents[1]
model = root/'benchmarks/models/Qwen3-8B'
out = root/'results/qwen36'
out.mkdir(exist_ok=True, parents=True)
cfg = json.loads((model/'config.json').read_text())
vocab = json.loads((model/'vocab.json').read_text())
tokens = [vocab['Hello'], vocab['Ġworld']]
names = {v:k for k,v in vocab.items()}
tensors = {}
for file in sorted(model.glob('*.safetensors')):
    with file.open('rb') as f:
        size, = struct.unpack('<Q', f.read(8))
        header = json.loads(f.read(size))
    for key, info in header.items():
        if key == '__metadata__':
            continue
        assert info['dtype'] == 'BF16'
        tensors[key[:-7]] = np.memmap(file, '<u2', 'r', 8+size+info['data_offsets'][0],
                                      tuple(info['shape']))

def fp(x):
    return (x.astype('<u4') << 16).view('<f4')

def linear(key, x):
    w = tensors[key]
    y = np.empty((len(x),len(w)), dtype='f')
    for i in range(0,len(w),512):
        y[:,i:i+512] = np.einsum('ij,kj->ik', x, fp(w[i:i+512]))
    return y

def norm(x,key):
    return x / np.sqrt(np.mean(x*x,axis=-1,keepdims=True)+cfg['rms_norm_eps']) * fp(tensors[key])

freq = cfg['rope_theta']**(-np.arange(64)/64)
theta = np.outer(np.arange(len(tokens)),np.tile(freq,2)).astype('f')[:,None,:]
def rotate(x):
    return x*np.cos(theta) + np.concatenate((-x[...,64:],x[...,:64]),axis=-1)*np.sin(theta)

def gpu_order(w,x):
    # Mirror the 16 FP32 FMA lanes and the ordered CPU reduction.
    acc = np.zeros(16,dtype='f')
    for a,b in zip(w.astype('d').reshape(-1,16),x.astype('d').reshape(-1,16)):
        acc[:] = a*b+acc
    return np.add.accumulate(acc)[-1]

def forward(mode, replay=None):
    x = fp(tensors['model.embed_tokens'][tokens])
    ws, xs, ys = [], [], []
    for i in range(36):
        p = f'model.layers.{i}.'
        att = p+'self_attn.'
        h = norm(x,p+'input_layernorm')
        q,k,v = [linear(att+c+'_proj',h).reshape(2,-1,128) for c in 'qkv']
        w = fp(tensors[att+'v_proj'][0])
        if mode != 'reference':
            ws.append(w)
            xs.append(h[-1])
            val = gpu_order(w,h[-1]) if replay is None else replay[i]
            ys.append(val)
            v[-1,0,0] = val
        q = rotate(norm(q,att+'q_norm'))
        k = rotate(norm(k,att+'k_norm')).repeat(4,axis=1)
        logits = np.einsum('thd,shd->hts',q,k)/np.sqrt(128.)
        logits[:,0,1] = -np.inf
        a = np.exp(logits-logits.max(axis=-1,keepdims=True))
        a /= a.sum(axis=-1,keepdims=True)
        value = np.einsum('hts,shd->thd',a,v.repeat(4,axis=1))
        x += linear(att+'o_proj',value.reshape(2,-1))
        h = norm(x,p+'post_attention_layernorm')
        gate = linear(p+'mlp.gate_proj',h)
        x += linear(p+'mlp.down_proj',gate/(1+np.exp(-gate))*linear(p+'mlp.up_proj',h))
    y = linear('lm_head',norm(x[-1:],'model.norm'))[0]
    assert np.isfinite(y).all() and len(y)==151936
    y.tofile(out/(mode+'.logits'))
    if mode != 'reference':
        for key,arr in [('weights',ws),('input',xs),('output',ys)]:
            data = np.array(arr,dtype='<f4').tobytes()
            dest = out/(key+'.f32')
            if replay is None:
                dest.write_bytes(data)
            elif data != dest.read_bytes():
                raise ValueError(f'{mode} trace mismatch {key}')
    top = np.argsort(-y)[:5]
    stats = dict(prompt='Hello world',tokens=tokens,layers=36,logits=len(y),
                 top5=[(int(j),names.get(j),float(y[j])) for j in top])
    if mode!='reference':
        ref = np.fromfile(out/'reference.logits','<f4')
        stats['max_abs_logit_delta'] = float(np.max(np.abs(y-ref)))
    print(mode,stats,flush=True)
    (out/(mode+'_host.json')).write_text(json.dumps(stats,indent=2,ensure_ascii=False)+'\n')

if __name__ == '__main__':
    if sys.argv[1]=='capture':
        forward('reference')
        forward('capture')
    else:
        for mode in sys.argv[1:]:
            res = json.loads((out/(mode+'.json')).read_text())
            assert res['passed']
            bits = re.findall(r'\[QROW\] (\d+)', Path(res['log']).read_text())
            assert len(bits)==36
            forward(mode,np.array(bits,dtype='<u4').view('<f4'))

if __name__ == '__main__' and 'rtl' in sys.argv[1:]:
    import csv
    def read(mode):
        return json.loads((out/(mode+'.json')).read_text())
    fast,rtl = read('fast'),read('rtl')
    with (out/'comparison.csv').open('w') as f:
        w = csv.writer(f)
        w.writerow(['sample_metric','fast','rtl','fast_vs_rtl_pct'])
        for key,a in fast['metrics'].items():
            if key in rtl['metrics']:
                b = rtl['metrics'][key]
                w.writerow([key,a,b,round((a/b-1)*100,4) if b else ''])
    with (out/'layers.csv').open('w') as f:
        w = csv.writer(f)
        w.writerow(['layer','host_lane_order','fast','rtl'])
        cols = [np.fromfile(out/'output.f32','<f4')]
        for result in (fast,rtl):
            bits = re.findall(r'\[QROW\] (\d+)', Path(result['log']).read_text())
            cols.append(np.array(bits,dtype='<u4').view('<f4'))
        for i,vals in enumerate(zip(*cols)):
            w.writerow([i,*vals])
    summary = dict(scope='Host FP32 prefill with 36 sampled V rows replayed on SoC',
                   simulated_macs=36*4096,host_linear_macs=14513864704,
                   sample_speedup=rtl['wall_seconds']/fast['wall_seconds'],
                   sampled_bits_match=all(col.tobytes()==cols[0].tobytes() for col in cols[1:]),
                   replay_logits_match=(out/'fast.logits').read_bytes()==(out/'rtl.logits').read_bytes(),
                   host_reference=read('reference_host'),fast_replay=read('fast_host'),
                   rtl_replay=read('rtl_host'),sample_fast=fast,sample_rtl=rtl)
    (out/'summary.json').write_text(json.dumps(summary,indent=2,ensure_ascii=False)+'\n')
