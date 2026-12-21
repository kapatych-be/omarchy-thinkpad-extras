"""Install optional desktop files without replacing a user's configuration."""
import argparse
import hashlib
import json
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

root = Path(__file__).resolve().parent
home = Path.home()
base = home / '.config/omarchy'
state = home / '.local/state/thinkpad-extras'
menu = base / 'extensions/omarchy-menu.jsonc'
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('action', choices=['install','remove','check'])
parser.add_argument('--widgets',action='store_true',help='Make bar plugins and the OSD available')
parser.add_argument('--cursors',action='store_true',help='Build and install TrackPoint pointers')
args = parser.parse_args()

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def abort(msg):
    raise SystemExit(msg)

def remove():
    meta=json.loads((state/'manifest.json').read_text())
    for name,value in meta['files'].items():
        p=home/name
        if p.is_symlink() or (p.exists() and digest(p)!=value):
            abort(f'File changed, review before removing: {p}')
    text=menu.read_text()
    block=(state/'menu-block').read_text()
    if text.count(block)!=1:
        abort('Menu changed. Review the saved menu block before removing.')
    shell=base/'shell.toml'
    if shell.exists():
        import tomllib
        old=shell.read_text()
        clean=re.sub(r'(?ms)^# ThinkPad lock begin\n.*?^# ThinkPad lock end\n?', '', old)
        tomllib.loads(clean)
        if clean!=old: shell.write_text(clean)
    if meta['cursors']:
        subprocess.run([home/'.local/bin/thinkpad-settings','default'],check=True)
    for key in meta['preferences']:
        (base/key).unlink(missing_ok=True)
    if meta['created'] and text.replace(block,'').strip()=='{}':
        menu.unlink()
    else:
        menu.write_text(text.replace(block,'',1))
    for name in meta['files']:
        p=home/name
        p.unlink(missing_ok=True)
        for directory in [p.parent,p.parent.parent]:
            if directory.name.startswith(('thinkpad.','TrackPoint','thinkpad-studio','cursors')):
                try: directory.rmdir()
                except OSError: pass
    for name in ('manifest.json','menu-block','menu-before'):
        (state/name).unlink(missing_ok=True)
    state.rmdir()
    print('Removed ThinkPad Extras. Run omarchy menu refresh.')

if args.action=='remove':
    remove()
    raise SystemExit
if state.exists():
    abort(f'Existing installation at {state}. Remove it before installing again.')
files={}
def add(src,dest):
    if dest.exists() or dest.is_symlink():
        abort(f'Will not overwrite {dest}')
    files[dest]=src
def tree(src,dest):
    if dest.exists() or dest.is_symlink():
        abort(f'Will not overwrite {dest}')
    for f in src.rglob('*'):
        if f.is_file() and '__pycache__' not in f.parts:
            add(f,dest/f.relative_to(src))

tree(root/'studio',home/'.config/thinkpad-studio')
for f in (root/'bin').iterdir():
    add(f,home/'.local/bin'/f.name)
add(root/'hooks/35-thinkpad-lock',base/'hooks/theme-set.d/35-thinkpad-lock')
if args.widgets:
    for plugin in (root/'plugins').iterdir():
        tree(plugin,base/'plugins'/plugin.name)
rows=json.loads((root/'menu.json').read_text())
for key in list(rows):
    if key.startswith('thinkpad.reset') or (not args.cursors and key.startswith('thinkpad.pointer')):
        del rows[key]
    if key in ['appearance.thinkpad-lock.thinkpad','appearance.thinkpad-lock.position']:
        rows[key]['when']='test -f ~/.config/omarchy/plugins/$USER.lock/ThinkFace.qml' + (' && '+rows[key]['when'] if 'when' in rows[key] else '')
if menu.is_symlink():
    abort('Menu is a symlink. Merge menu.json manually.')
original=menu.read_text() if menu.exists() else '{}'
if not original.strip().startswith('{') or not original.strip().endswith('}'):
    abort('Expected a JSONC menu object.')
if any(json.dumps(key) in original for key in rows):
    abort('Menu already has ThinkPad entries.')
index=original.index('{')+1
rest=re.sub(r'(?m)^\s*//.*','',original[index:]).strip()
block='\n'+json.dumps(rows,ensure_ascii=False,indent=2)[2:-2]+('' if rest=='}' else ',')+'\n'
with tempfile.TemporaryDirectory() as work:
    if args.cursors:
        subprocess.run(['python3',root/'cursors/cursor.py'],cwd=work,check=True)
        for name in ['TrackPointDark','TrackPointLight']:
            tree(Path(work)/name,home/'.local/share/icons'/name)
        add(root/'hooks/30-thinkpad-pointer',base/'hooks/theme-set.d/30-thinkpad-pointer')
    print(f'{len(files)} new files and {len(rows)} menu entries')
    if args.action=='check':
        raise SystemExit
    state.mkdir(parents=True,mode=0o700)
    (state/'menu-before').write_text(original)
    (state/'menu-block').write_text(block)
    prefs=['thinkpad-lock-style','thinkpad-lock-position']
    if args.cursors: prefs.append('thinkpad-standard-pointer')
    meta=dict(preferences=[x for x in prefs if not (base/x).exists()],created=not menu.exists(),cursors=args.cursors,
              files={str(dest.relative_to(home)):digest(src) for dest,src in files.items()})
    created=[]
    try:
        for dest,src in files.items():
            dest.parent.mkdir(parents=True,exist_ok=True)
            with dest.open('xb') as f:
                created.append(dest)
                f.write(src.read_bytes())
            dest.chmod(src.stat().st_mode & 0o755)
        menu.parent.mkdir(parents=True,exist_ok=True)
        (state/'manifest.json').write_text(json.dumps(meta,indent=2))
        menu.write_text(original[:index]+block+original[index:])
    except Exception:
        for dest in created:
            dest.unlink(missing_ok=True)
        if menu.exists():menu.write_text(original)
        shutil.rmtree(state)
        raise
print('Installed. Run omarchy menu refresh, then omarchy menu summon thinkpad.')
