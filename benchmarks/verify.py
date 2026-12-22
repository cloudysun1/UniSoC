"""Offline verification of benchmark archives and the complete model snapshot."""
from pathlib import Path
import hashlib, json, os, struct, subprocess
os.chdir(Path(__file__).resolve().parent)
subprocess.run(['sha256sum','-c','SHA256SUMS'],check=True)
for line in Path('sources.tsv').read_text().splitlines()[1:]:
    name, _, rev = line.split('\t')
    path = Path(name)
    if not path.is_dir() or not any(path.iterdir()):
        raise ValueError(name)
    if (path/'.git').exists() and subprocess.check_output(['git','-C',name,'rev-parse','HEAD'],text=True).strip()!=rev:
        raise ValueError('Revision changed: '+name)
model=Path('models/Qwen3-8B')
seen={}
for item in Path('builtin').iterdir():
    if not item.exists():raise FileNotFoundError(item)
for item in json.loads(model.with_suffix('.metadata.json').read_text())['siblings']:
    name=item['rfilename']
    path=model/name
    if path.stat().st_size!=item['size']:raise ValueError(name)
    if 'lfs' in item:
        digest=hashlib.sha256()
        expected=item['lfs']['sha256']
    else:
        digest=hashlib.sha1(('blob %d\0'%item['size']).encode())
        expected=item['blobId']
    with path.open('rb') as f:
        for b in iter(lambda:f.read(4<<20),b''):digest.update(b)
        if digest.hexdigest()!=expected:raise ValueError(name)
        if name.endswith('.safetensors'):
            f.seek(0)
            n,=struct.unpack('<Q',f.read(8))
            if n>16<<20:raise ValueError(name)
            header=json.loads(f.read(n))
            header.pop('__metadata__',None)
            for key in header:
                if key in seen:raise ValueError(key)
                seen[key]=name
    print('OK',name)
if seen!=json.loads((model/'model.safetensors.index.json').read_text())['weight_map']:
    raise ValueError('Model index mismatch')
print('Verified tensors:',len(seen))
