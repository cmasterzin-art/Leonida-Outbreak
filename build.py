"""Materialize an Outbreak installation locally. Do not publish generated files."""
from pathlib import Path
from integrate import integrate
from catalog import catalog
import argparse, hashlib, io, json, re, shutil, urllib.request, zipfile

ROOT = Path(__file__).resolve().parent
VERSION = (ROOT/'VERSION').read_text().strip()
TAG = '8332120a95ce2c3db37c70cb5584acac9b412f71'
SOURCE = '9a04bf6c1d42be878071cca1e8e0fc32758d9bf413282a5da7ea76247684615e'
ZIP = '65882c5f2ae92fb1686f3e84e16d2a29d4f0e179e7dd38205ad7d0319eacddd7'
NAME = 'leonida_outbreak'
OUT = ROOT/'build'/'scripts'
REPO = 'MrInvidioso/Leonida-Zombie'

def check(data, digest):
    if hashlib.sha256(data).hexdigest()!=digest:
        raise ValueError('SHA-256 inesperado. Montagem interrompida.')
    return data

def get(url):
    with urllib.request.urlopen(url, timeout=90) as resp:
        return resp.read()

def fragment(name):
    # Preserve line numbers and stay within the 512 KiB source budget.
    code = (ROOT / 'src' / f'{name}.luau').read_text(encoding='utf8')
    if re.search(r'\[=*\[|`|\\(?:z|\n)', code):
        return code
    return re.sub(r'(?m)^(?:    )+', lambda m: '\t' * (len(m[0]) // 4), code)


def compose(source):
    s = check(source.replace(b'\r\n', b'\n'), SOURCE).decode().split('\n')
    # Line numbers refer only to the locked upstream revision. Never apply to other sources.
    def replace(n, old, new):
        if s[n-1].count(old)!=1:
            raise ValueError(f'Incompatibilidade na linha {n}')
        s[n-1]=s[n-1].replace(old,new)
    def after(n, text):
        s[n-1]+='\n'+text
    replace(50,'= 12','= 10')
    replace(90,'90.0','120.0')
    replace(91,'15.0','40.0')
    replace(92,'30.0','60.0')
    replace(187,'true','false')
    replace(194,'6, 12','6, 10, 12')
    replace(5819,'6 / 12','6 / 10 / 12')
    replace(1064,'40, cap','C.MAX_ZOMBIES, cap')
    after(1448,'    if S.held then return end\n    local base={}\n    local function put(k,value) base[k]=value end')
    after(1584,'    if r>0.94 then return "dormant" elseif r>0.87 then return "crawler" end')
    after(1603,'    if kind=="crawler" then return 0.29, 1.0 end')
    replace(1682,'call("TASK::TASK_WANDER_STANDARD"', 'if kind=="dormant" then return end\n        call("TASK::TASK_WANDER_STANDARD"')
    replace(1932,'or X.q_owns(ped)','or X.q_owns(ped) or X.out.owns(ped)')
    replace(1957,'delete_entity(ped, "ped")','continue')
    replace(4066,'n < C.SIEGE_TARGET','n < C.SIEGE_TARGET and count_alive() < zombie_cap()')
    replace(1963,'elseif X.safe_dist','elseif not S.siege and X.safe_dist')
    replace(2198,'if X.safe_dist','if not z.siege and X.safe_dist')
    replace(2225,'d <= sight','d <= (if z.kind=="dormant" then 3 else sight)')
    after(2228,'''        if z.aware and not in_vehicle and d<C.HIT_DIST and S.outDamage and zombie_can_hit(ped,pz,mz) then
            X.out.bite()
            S.outDamage=false
        end''')
    after(2237,'                X.out.bite()')
    after(2834,'    if X.out then X.out.cleanup() end\n    S.outDamage=false\n    S.last_hp=nil')
    after(3371,'        X.out.treat(id)')
    replace(4369,'return S.resting','return X.out.bench() or S.resting')
    after(5777,catalog(ROOT/'content')+'\n'+'\n'.join(fragment(name) for name in
                          ['survival','world','infrastructure','construction','community','storage','campaign','society','infection','settlement','events','registry','recovery','transport','road','dispatch','outposts','story','director','cinema','fleet','fronts','guide','console','menu']))
    for n in [5792,5793,5797,5798]:
        s[n-1]=''
    after(5801,'    X.out.labels(page)')
    after(5826,'    X.out.menu(act)')
    replace(5859,'if what ==','if what:sub(1,3)=="ob_" then X.out.action(what:sub(4))\n        elseif what ==')
    after(5979,'                X.out.reset()')
    after(3198,'    if not X.out.canMove() then return end')
    after(3220,'    if not X.out.canMove() then return end')
    after(6077,'    if vise.native.available() then X.out.sample(dt) end')
    after(6009,'        local radius = X.out.gun(me, silenced)')
    replace(6011,'if silenced then C.SHOT_NOISE_SILENCED else C.SHOT_NOISE','radius')
    after(6011,'        X.out.noise(radius)')
    after(6175,'''    if S.last_hp and S.health>0 and S.health<S.last_hp-2 then S.outDamage=S.clock+0.4 end
    if S.outDamage and S.clock>S.outDamage then S.outDamage=false end''')
    after(6332,"""        if not S.outFault then
            local ok,err=pcall(X.out.tick,me,step)
            if not ok then
                S.outFault=true
                S.want_on=false
                log("Outbreak | "..tostring(err))
                toast("Outbreak pausado. Consulte vise.log")
            end
        end""")
    after(2800,'    S.outFault=false')
    after(6834,'    X.out.hud(Draw,txt)')
    integrate(s,after,replace)
    result='\n'.join(s).replace('leonida_zombie',NAME).replace('Leonida Zombie','Leonida Outbreak')
    result=f'-- Leonida Outbreak {VERSION} | based on Leonida Zombie v1.1.0 by RavnVarg\n'+result
    if len(result.encode())>524288:
        raise ValueError('Limite de fonte excedido')
    return result.encode()

ANIM = "mods/stream/addon/lo_outbreak.zcd"


def additions():
    files = {ANIM: (ROOT / "assets/lo_outbreak.zcd").read_bytes()}
    for i in range(1, 10):
        files[f"{NAME}/radio/{i}.wav"] = (ROOT / f"assets/radio/{i}.wav").read_bytes()
    return files


def build(source=None, archive=None):
    src=source.read_bytes() if source else get(f'https://raw.githubusercontent.com/{REPO}/{TAG}/leonida_zombie.luau')
    script=compose(src)
    raw=archive.read_bytes() if archive else get(f'https://github.com/{REPO}/releases/download/v1.1.0/Leonida.Zombie.1.1.0.by.RavnVarg.zip')
    # Read only catalogued PNG and WAV resources, never launch the installer.
    with zipfile.ZipFile(io.BytesIO(check(raw,ZIP))) as z:
        blob=z.read('Leonida Zombie by RavnVarg.exe')
    files={NAME+'.luau':script}
    for path,(offset,size,digest) in json.loads((ROOT/'media.json').read_text()).items():
        if not re.fullmatch(r'atlas_icone\.png|suoni/\w+\.wav',path):
            raise ValueError(path)
        files[NAME+'/'+path]=check(blob[offset:offset+size],digest)
    if len(files)!=31:
        raise ValueError('Recursos incompletos')
    files.update(additions())
    for path,data in files.items():
        dst=(OUT.parent if path == ANIM else OUT)/path
        dst.parent.mkdir(parents=True,exist_ok=True)
        dst.write_bytes(data)
    print('Montagem validada:',len(files),'arquivos,',len(script),'bytes de Luau')
    return files

MODULES = ('ui_kit', 'debug_draw', 'menu_bridge', 'prompt_helpers')


def preflight(target):
    scripts = target/'scripts'
    required = [target/'vise.ini', target/'plugins/vise-luau.asi', target/'plugins/vise-menu.asi']
    for path in required:
        if not path.is_file():
            raise ValueError(f'Instale VISE 0.9.1 primeiro. Ausente: {path}')
    pending = list(MODULES)
    visited = set()
    while pending:
        module = pending.pop()
        if module in visited:
            continue
        visited.add(module)
        path = scripts/'lib'/(module+'.luau')
        if not path.is_file():
            raise ValueError(f'Biblioteca VISE ausente: {path}')
        for line in path.read_text(encoding='utf-8-sig').splitlines():
            if not line.lstrip().startswith('--'):
                pending.extend(re.findall(r"""\brequire\(\s*["'](\w+)["']\s*\)""", line))
    if (scripts/'leonida_zombie.luau').exists():
        raise ValueError('Desative a base independente antes de instalar Outbreak.')


def configure(raw):
    # Change only the Luau section. Keep comments, line endings, BOM and higher limits.
    text = raw.decode('utf-8')
    prefix = '\ufeff' if text.startswith('\ufeff') else ''
    lines = text.removeprefix(prefix).splitlines(keepends=True)
    newline = '\r\n' if '\r\n' in text else '\n'
    limits = {'max_source_bytes': 524288, 'max_storage_bytes': 262144}
    start = None
    found = set()
    in_luau = False
    for i, line in enumerate(lines):
        section = re.match(r'\s*\[([^\]]+)\]', line)
        if section:
            in_luau = section[1].strip().lower() == 'luau'
            if in_luau:
                start = i+1
        elif in_luau:
            field = re.match(r'\s*(\w+)\s*=\s*(\d+)', line)
            if field and field[1].lower() in limits:
                key = field[1].lower()
                found.add(key)
                lines[i] = line[:field.start(2)] + str(max(int(field[2]), limits[key])) + line[field.end(2):]
    if start is None:
        if lines and not lines[-1].endswith('\n'):
            lines[-1] += newline
        lines.append('[luau]'+newline)
        start = len(lines)
    if not lines[start-1].endswith('\n'):
        lines[start-1] += newline
    lines[start:start] = [f'{k} = {v}{newline}' for k,v in limits.items() if k not in found]
    return (prefix+''.join(lines)).encode('utf-8')


def install(target, files):
    from tempfile import NamedTemporaryFile
    preflight(target)
    ini = target/'vise.ini'
    scripts = target/'scripts'
    if ANIM in files and not (target/'plugins/vise-vfs.asi').is_file():
        print("Aviso: vise-vfs.asi ausente. Clipes personalizados dependem desse plugin.")
    desired = {ini: configure(ini.read_bytes())}
    for path in sorted(files, key=lambda p:p.endswith('.luau')):
        desired[(target if path == ANIM else scripts)/path] = files[path]
    previous = {p: p.read_bytes() if p.exists() else None for p in desired}
    changes = [p for p in desired if previous[p]!=desired[p]]
    if not changes:
        print('Instalacao ja conferida em', scripts)
        return
    backup = target/'outbreak-backup'
    backup.mkdir(exist_ok=True)
    data = scripts/'.data'/(NAME+'.json')
    active = scripts/(NAME+'.luau')
    if active.exists() or data.exists():
        digest = hashlib.sha256(previous.get(active) or b'').hexdigest()[:12]
        prior = backup/f'before-{VERSION}-{digest}'
        if prior.exists():
            from datetime import datetime
            prior = prior.with_name(prior.name+datetime.now().strftime('-%Y%m%d-%H%M%S-%f'))
        prior.mkdir()
        for file in (data,active,ini):
            if file.exists():
                shutil.copy2(file,prior/file.name)
    if not (backup/'vise.ini').exists():
        shutil.copy2(ini,backup/'vise.ini')

    def replace(dest, raw):
        dest.parent.mkdir(parents=True,exist_ok=True)
        tmp = None
        try:
            with NamedTemporaryFile(dir=dest.parent, suffix='.outbreak-tmp', delete=False) as f:
                tmp = Path(f.name)
                f.write(raw)
            tmp.replace(dest)
        finally:
            if tmp:
                tmp.unlink(missing_ok=True)

    written = []
    try:
        for dest in changes:
            replace(dest,desired[dest])
            written.append(dest)
            if dest.read_bytes()!=desired[dest]:
                raise IOError(dest)
    except Exception:
        for dest in reversed(written):
            if previous[dest] is None:
                dest.unlink(missing_ok=True)
            else:
                replace(dest,previous[dest])
        raise
    print('Instalacao conferida em',scripts)


if __name__=='__main__':
    parser=argparse.ArgumentParser()
    for key in ('source','archive','install'):
        parser.add_argument('--'+key,type=Path)
    args=parser.parse_args()
    result=build(args.source,args.archive)
    if args.install: install(args.install,result)
