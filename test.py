"""Exercise the actual merged script in isolated Luau VMs."""
import subprocess
import sys
from build import ROOT, OUT, NAME

cli = sys.argv[1] if len(sys.argv) > 1 else "luau"
scenario = ROOT / "build" / "simulation.luau"


def fixture(name):
    return (ROOT / "tests" / f"{name}.luau").read_bytes()


def run(*parts, failure=None):
    scenario.write_bytes(b"\n".join([fixture("mock"), *parts]))
    if failure is None:
        subprocess.run([cli, str(scenario)], check=True)
    else:
        result = subprocess.run([cli, str(scenario)], capture_output=True)
        assert result.returncode and failure in result.stderr, result.stderr


script = (OUT / (NAME + ".luau")).read_bytes()
hook = b"function O.stop()"
assert script.count(hook) == 1
script = script.replace(hook, b"""
O.inspect=function() return D,R,rows,restorePages,advance,weather,incident,social end
O.signalTick=signalTick
O.deliveryTick=deliveryTick
""" + hook)
run(script, b"local function runScenarios()", fixture("scenarios"), fixture("roadmap"),
    b"end runScenarios()", b"do local function expansion()", fixture("expansion"),
    b"end expansion() end")

legacy = b"""db.outbreak1={schema=1,infection=0,bleed=0,day=1,time=25,morale=70,
  members={{role="medico",name="Lia",model="test",xp=0,hp=100,trust=50}},
  builds={},reputation=0,patrol=300,rations=17,materials=2,raids=0,power=0,
  nextFood=180,migrated=0,noise=0,nextFish=0}"""
run(legacy, script, fixture("runtime"))
run(b"db.outbreak1={schema=999}", script, failure=b"Save incompativel")
run(b"db.outbreak1={schema=1}", script, failure=b"Campo invalido")
run(legacy, b"db.outbreak1.campaign={bank=1,pages={garage=1}}", script,
    failure=b"Pagina de campanha ausente")
print("OK | refuse future, truncated and missing-page saves", flush=True)
run(b"local function boot()", script, b"return X.out end", fixture("reload"))
run(script, fixture("soak"))
