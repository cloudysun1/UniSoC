"""Produce one small, deterministic Qwen3 projection fixture without ML dependencies."""
from pathlib import Path
import json, struct, math
root = Path(__file__).resolve().parent
model = root/'Qwen3-8B'
index = json.loads((model/'model.safetensors.index.json').read_text())['weight_map']
config = json.loads((model/'config.json').read_text())
rows = 32
cols = config['hidden_size']
key = 'model.layers.0.self_attn.q_proj.weight'
with (model/index[key]).open('rb') as f:
    size, = struct.unpack('<Q',f.read(8))
    if size > 16<<20: raise ValueError('Invalid header')
    entry = json.loads(f.read(size))[key]
    assert entry['dtype']=='BF16' and entry['shape']==[4096,4096]
    f.seek(8+size+entry['data_offsets'][0])
    data = f.read(rows*cols*2)
weights = [struct.unpack('<f', b'\x00\x00'+b)[0] for b, in struct.iter_unpack('<2s',data)]
x = [((i*31+7)%127-63)/64 for i in range(cols)]
y = [math.fsum(a*b for a,b in zip(x,weights[i:i+cols])) for i in range(0,len(weights),cols)]
out = root/'q_proj_sample'
out.mkdir(exist_ok=True)
for name,values in [('weights',weights),('input',x),('output',y)]:
    (out/(name+'.f32')).write_bytes(struct.pack('<%df'%len(values),*values))
(out/'sample.json').write_text(json.dumps(dict(tensor=key,rows=rows,cols=cols,layout='row-major',
      dtype='float32 little-endian',reference='first 32 rows, widened BF16, synthetic x, fsum then round to FP32'),indent=2)+'\n')
