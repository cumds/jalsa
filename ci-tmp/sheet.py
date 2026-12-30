import base64,glob
from PIL import Image
fs=sorted(glob.glob('/tmp/shots/*.png'))
for k,part in zip('abc',[fs[0:2],fs[2:4],fs[4:6]]):
    ims=[Image.open(f).convert('RGB') for f in part]; ims=[i.resize((420,round(i.height*420/i.width)),Image.LANCZOS) for i in ims]
    w=Image.new('RGB',(430*len(ims),max([i.height for i in ims] or [1])))
    for n,i in enumerate(ims): w.paste(i,(430*n,0))
    for q in range(80,5,-5):
        w.save('/tmp/s.webp',quality=q); d=base64.b64encode(open('/tmp/s.webp','rb').read()).decode()
        if len(d)<=36000: break
    open(f'/tmp/shots/{k}.txt','w').write(''.join(f'::notice title={k}{i//4000}::{d[i:i+4000]}\n' for i in range(0,len(d),4000)))
