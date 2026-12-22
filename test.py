import subprocess, sys
from build import ROOT, OUT, NAME
scenario = ROOT/'build'/'simulation.luau'
parts = [ROOT/'tests/mock.luau',OUT/(NAME+'.luau'),ROOT/'tests/scenarios.luau']
mock,script,alpha=(p.read_bytes() for p in parts)
hook=b"function O.stop()"
assert script.count(hook)==1
script=script.replace(hook,b"O.inspect=function() return D,R,rows,restorePages,advance,weather,incident,social end\nO.signalTick=signalTick O.deliveryTick=deliveryTick\n"+hook)
scenario.write_bytes(b'\n'.join([mock,script,b'local function runScenarios()',alpha,(ROOT/'tests/roadmap.luau').read_bytes(),b'end runScenarios()', (ROOT/'tests/expansion.luau').read_bytes()]))
def run():
    subprocess.run([sys.argv[1] if len(sys.argv)>1 else 'luau',str(scenario)],check=True)
run()
seed=b"""db.outbreak1={schema=1,infection=0,bleed=0,day=1,time=25,morale=70,
  members={{role="medico",name="Lia",model="test",xp=0,hp=100,trust=50}},
  builds={},reputation=0,patrol=300,rations=17,materials=2,raids=0,power=0,
  nextFood=180,migrated=0,noise=0,nextFish=0}"""
scenario.write_bytes(b'\n'.join([mock,seed,script,(ROOT/'tests/runtime.luau').read_bytes()]))
run()

# Refuse future schemas or broken banks before registering callbacks.
for seed, reason in [
    (b'db.outbreak1={schema=999}', b'Save incompativel'),
    (b'db.outbreak1={schema=1}', b'Campo invalido'),
]:
    scenario.write_bytes(b'\n'.join([mock,seed,script]))
    result=subprocess.run([sys.argv[1] if len(sys.argv)>1 else 'luau',str(scenario)],capture_output=True)
    assert result.returncode and reason in result.stderr, result.stderr
print('OK | refuse future and truncated saves')
scenario.write_bytes(b'\n'.join([mock,script,(ROOT/'tests/soak.luau').read_bytes()]))
run()
