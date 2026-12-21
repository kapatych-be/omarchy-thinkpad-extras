import json,sys,subprocess,time
from pathlib import Path as P
def read(p):
 try: return P(p).read_text().strip()
 except OSError:return ''
def num(p):
 try:return int(read(p))
 except ValueError:return None
def cpu():
 a=list(map(int,read('/proc/stat').splitlines()[0].split()[1:9]))
 return sum(a),a[3]+a[4]
def stats():
 a,b=cpu()
 mem={x.split(':')[0]:int(x.split()[1]) for x in read('/proc/meminfo').splitlines() if x.startswith(('MemAvailable:','MemTotal:'))}
 total=mem['MemTotal']; ram=total-mem['MemAvailable']
 t=None
 for name in ['coretemp','k10temp','zenpower','thinkpad','acpitz']:
  for h in P('/sys/class/hwmon').glob('hwmon*'):
   if read(h/'name')==name:
    t=num(h/'temp1_input')
    if t is not None:break
  if t is not None:break
 bat=next((x for x in P('/sys/class/power_supply').glob('BAT*') if (x/'capacity').exists()),P('/nonexistent'))
 health=None
 for k in ('energy','charge'):
  cap=num(bat/(k+'_full'));design=num(bat/(k+'_full_design'))
  if cap and design:health=round(100*cap/design);break
 try:profile=subprocess.check_output(['powerprofilesctl','get'],text=True,timeout=1,stderr=subprocess.DEVNULL).strip()
 except (OSError,subprocess.SubprocessError):profile=read('/sys/firmware/acpi/platform_profile')
 time.sleep(.28)
 c,d=cpu()
 return dict(model=read('/sys/class/dmi/id/product_version') or read('/sys/class/dmi/id/product_name'),cpu=round(100*(1-(d-b)/max(1,c-a))),ram=round(100*ram/total),memory=f'{ram/1048576:.1f} / {total/1048576:.1f} GiB',temp=round(t/1000) if t else None,charge=num(bat/'capacity'),health=health,cycles=num(bat/'cycle_count'),profile=profile or '—',status=read(bat/'status'))
print(json.dumps(stats()))
