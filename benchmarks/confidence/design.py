"""Finite, stratified architecture sample. No simulation results used here."""
from pathlib import Path
import itertools,random,sys,json,csv
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'scripts'))
import gen_soc_config as gs
from arch_schema import digest
OUT=ROOT/'out/confidence'
DEST=ROOT/'results/confidence'
CPUS=[(160,2,32),(128,1,8),(192,1,16),(224,2,16)]
GPUS=[(1,4),(2,4),(4,4),(2,8)]
# Every profile changes at least one controller or network parameter
# outside the old eight combinations.
LINKS=[('mesh',2,2,'xy_dor'),('mesh',3,2,'yx_dor'),
       ('mesh',2,3,'xy_dor'),('line',4,1,'xy_dor')]
LEVELS=list(itertools.product(LINKS,[2,4],[2,4,8],[128,256,396,512],[4,5],[4,8,16]))
SEED=251225
def point(name):return OUT/name
def configs():
    rng=random.Random(SEED)
    previous={json.loads(p.read_text())['arch_id'] for p in (ROOT/'results/generalization').glob('*/manifest.json')}
    for c,(rob,l2,l3) in enumerate(CPUS):
        for v,(cores,warps) in enumerate(GPUS):
            candidates=[]
            for link,vc,depth,width,div,cmd in LEVELS:
                top,x,y,route=link
                if (top,x,y,route,vc,depth,width,cmd)==('mesh',2,2,'xy_dor',2,8,396,8):
                    continue
                candidates.append((link,vc,depth,width,div,cmd))
            rng.shuffle(candidates)
            for i,((top,x,y,route),vc,depth,width,div,cmd) in enumerate(candidates[:4]):
                name=f'c{c}g{v}r{i}'
                a={'cpu.rob_size':rob,'cpu.l2_size':f'{l2}MB','cpu.l3_size':f'{l3}MB',
                   'vortex.num_cores':cores,'vortex.num_warps':warps,
                   'noc.topology':top,'noc.cols':x,'noc.rows':y,'noc.routing':route,
                   'noc.virtual_channels':vc,'noc.router_fifo_depth':depth,
                   'noc.router_payload_bits':width,'memory.ddr4.controller_div':div,
                   'memory.ddr4.cmd_depth':cmd}
                cfg=gs.resolve(ROOT/'configs/soc_arch.yaml',[f'{k}={val}' for k,val in a.items()])
                assert digest(cfg) not in previous
                yield {'name':name,'cpu':c,'gpu':v,'round':i,'frame_per_stratum':len(candidates),'id':digest(cfg),**a},cfg
def sample(n=2):
    return sorted([(r,cfg) for r,cfg in configs() if r['round']<n],
                  key=lambda pair:(pair[0]['round'],pair[0]['gpu'],pair[0]['cpu']))
if __name__=='__main__':
    items=sample(4)
    assert len(set(r['id'] for r,_ in items))==64
    DEST.mkdir(exist_ok=True,parents=True)
    OUT.mkdir(exist_ok=True,parents=True)
    with (DEST/'draw.csv').open('w',newline='') as f:
        writer=csv.DictWriter(f,fieldnames=items[0][0].keys())
        writer.writeheader()
        writer.writerows([r for r,cfg in items])
    print(len(items),items[0][0])
