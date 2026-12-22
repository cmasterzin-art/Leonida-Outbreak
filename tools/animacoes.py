"""Gera os clipes locais com scripts/stream-anim do VISE v0.9.1."""
import json
import subprocess
import sys
from math import cos, sin, pi, radians
from pathlib import Path

root = Path(__file__).resolve().parents[1]
tools = Path(sys.argv[1]).resolve() / 'scripts/stream-anim'
out = root / 'build/animation'
out.mkdir(parents=True, exist_ok=True)


def rotation(x=0, y=0, z=0):
    a, b, c = (radians(i)/2 for i in (x, y, z))
    ca, cb, cc = cos(a), cos(b), cos(c)
    sa, sb, sc = sin(a), sin(b), sin(c)
    return [sa*cb*cc-ca*sb*sc, ca*sb*cc+sa*cb*sc,
            ca*cb*sc-sa*sb*cc, ca*cb*cc+sa*sb*sc]


def clip(name, frames):
    tracks = []
    eating = name == 'feed'
    def track(bone, pose, kind='boneRotation'):
        tracks.append(dict(bone='skel_'+bone, kind=kind,
                           keyframes=[pose(2*pi*i/(frames-1)) for i in range(frames)]))
    track('pelvis', lambda t: [0, 0, (-0.48 if eating else -0.63)+0.024*cos(2*t)],'boneTranslation')
    track('pelvis', lambda t: rotation(-34 if eating else -69, 4*sin(t), 6*sin(t)))
    track('spine2', lambda t: rotation(-28+10*cos(t) if eating else -9, 0, -8*sin(t)))
    track('head', lambda t: rotation(-23+19*cos(t) if eating else 49+4*cos(2*t),0,5*sin(t)))
    for side, k in [('l',1),('r',-1)]:
        track(side+'_upperarm', lambda t: rotation(0, k*(-45+12*cos(t) if eating else -52+32*k*sin(t)), k*42))
        track(side+'_forearm', lambda t: rotation(6,0,k*(81-33*cos(t) if eating else 52+25*k*cos(t))))
        track(side+'_thigh', lambda t: rotation(88 if eating else 31-23*k*sin(t),k*17,0))
        track(side+'_calf', lambda t: rotation(-119 if eating else -53+26*k*sin(t)))
    return dict(name=name, fps=30, frames=frames, tracks=tracks)


spec = out / 'leonida.vanim.json'
spec.write_text(json.dumps(dict(dict='lo_outbreak', clips=[clip('crawl', 43),clip('feed',55)])))
subprocess.run([sys.executable,'-I',tools/'zcd_write.py','--spec',spec,'--out',out],check=True)
asset = out / 'addon/lo_outbreak.zcd'
subprocess.run([sys.executable,'-I',tools/'zcd_inspect.py',asset],check=True)
(root/'assets'/asset.name).write_bytes(asset.read_bytes())
