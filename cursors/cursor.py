from pathlib import Path
import struct,subprocess
for name,fill,edge in [('TrackPointDark','#fafafa','#101113'),('TrackPointLight','#111214','#ffffff')]:
 d=Path(name)/'cursors'
 d.mkdir(parents=True,exist_ok=True)
 (d.parent/'index.theme').write_text('[Icon Theme]\nName='+name+'\nInherits=Adwaita\n')
 svg=f'''<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24">
 <path d="M2 1.5 L18 14.5 H11.5 L15 21 L11 23 L7.5 16 L2 21 Z" stroke="{edge}" stroke-linejoin="round" stroke-width="1.5" fill="{fill}"/>
 <circle cx="7" cy="11" r="2.15" fill="#e2231a"/></svg>'''
 Path(name+'.svg').write_text(svg)
 sizes=[16,20,24,28,32,36,40,48,56,64,72,96]
 def pack(*vals):return struct.pack('<'+'I'*len(vals),*vals)
 typ=0xfffd0002
 header=bytearray(b'Xcur'+pack(16,65536,len(sizes)))
 chunks=bytearray()
 for n in sizes:
  png=subprocess.check_output(['rsvg-convert','-w',str(n),'-h',str(n)],input=svg.encode())
  if n==96: Path(name+'.png').write_bytes(png)
  pixels=subprocess.check_output(['magick','png:-','-depth','8','rgba:-'],input=png)
  assert len(pixels)==4*n*n
  header+=pack(typ,n,16+12*len(sizes)+len(chunks))
  chunks+=pack(36,typ,n,1,n,n,round(2*n/24),round(1.5*n/24),0)
  for i in range(0,len(pixels),4):
   r,g,b,a=pixels[i:i+4]
   chunks.extend((b*a//255,g*a//255,r*a//255,a))
 (d/'default').write_bytes(header+chunks)
 for alias in ['left_ptr','arrow','top_left_arrow']:
  if not (d/alias).exists():(d/alias).symlink_to('default')
