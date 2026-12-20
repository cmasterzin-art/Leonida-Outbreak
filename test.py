from pathlib import Path
import subprocess, sys
from build import ROOT, OUT, NAME
scenario = ROOT/'build'/'simulation.luau'
parts = [ROOT/'tests/mock.luau',OUT/(NAME+'.luau'),ROOT/'tests/scenarios.luau']
scenario.write_bytes(b'\n'.join(p.read_bytes() for p in parts))
subprocess.run([sys.argv[1] if len(sys.argv)>1 else 'luau',str(scenario)],check=True)
