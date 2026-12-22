"""Check Phase 2 against its unchanged manifest using preserved source versions."""
from arch_check import ROOT, require, sha


def verify_phase2():
    folder = ROOT/'results/phase3'
    lines = (folder/'phase2_original.sha256').read_text().splitlines()
    for line in lines:
        expected, name = line.split(maxsplit=1)
        source = folder/'original'/name
        if not source.is_file():
            source = ROOT/name
        require(sha(source)==expected, f'Changed Phase 2 capture {source}')
    print('Verified',len(lines),'Phase 2 artifacts')


if __name__=='__main__':
    verify_phase2()
