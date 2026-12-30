# Porta i fotogrammi nell'app: PNG a 128 colori, risorse e tabella dei tempi
import json,sys,os,glob,shutil
from PIL import Image
ORD='SWING SWING1 SWINGALTO SWINGSQUAT STACCO SUMOSTACCO STACCO1 MENSOLA GOBLET SQUAT SUMOSQUAT AFFONDI REMATORE SPINTA PANCA CROCI CURL STRAPPO WINDMILL TWIST SITUP GAMBE CAMMINATA'.split()
A=sys.argv[1];O=os.environ.get('OUT',os.path.join(os.path.dirname(os.path.abspath(__file__)),'out'));D=A+'/resources/figure';shutil.rmtree(D,ignore_errors=True);os.makedirs(D)
xml=['<drawables>'];im_=[];te=[];tot=0
for i,n in enumerate(ORD):
    info=json.load(open(f'{O}/{n}/info.json'));ids=[]
    fr=[Image.open(f'{O}/{n}/{j:02d}.png').convert('RGB') for j in range(info['n'])]
    # una sola tavolozza per esercizio: i colori non cambiano da un fotogramma all'altro
    S=Image.new('RGB',(info['w'],info['h']*len(fr)))
    for j,f in enumerate(fr):S.paste(f,(0,j*info['h']))
    pal=S.quantize(127,method=Image.MEDIANCUT,dither=0)
    for j,f in enumerate(fr):
        k=f'{n.lower()}_{j:02d}';q=f.quantize(palette=pal,dither=0);p=q.getpixel((0,0));q.save(f'{D}/{k}.png',optimize=True);tot+=os.path.getsize(f'{D}/{k}.png')
        xml.append(f'    <bitmap id="{k}" filename="{k}.png" dithering="none" packingFormat="png"/>');ids.append('Rez.Drawables.'+k)
    caso=f'            case Es.{n}: ' if i<22 else '            default: '
    im_.append(caso+'return [\n'+',\n'.join('                '+', '.join(ids[a:a+4]) for a in range(0,len(ids),4))+'\n            ];')
    t=0;z=[]
    for f,ms in info['seq']:t+=ms;z+=[f,round(t)]
    te.append(caso+'return ['+', '.join(map(str,z))+'];')
xml.append('</drawables>');open(D+'/figure.xml','w').write('\n'.join(xml)+'\n')
open(A+'/source/Fotogrammi.mc','w').write('''import Toybox.Lang;

// Scritto da strumenti/animazioni/impacchetta.py: non modificare a mano.
// immagini(ex): i fotogrammi dell'esercizio. tempi(ex): coppie [fotogramma, istante in cui finisce (ms)].
// Nei movimenti di andata e ritorno gli stessi fotogrammi servono due volte.
module Fotogrammi {
    function immagini(ex) {
        switch (ex) {
'''+'\n'.join(im_)+'''
        }
    }

    function tempi(ex) {
        switch (ex) {
'''+'\n'.join(te)+'''
        }
    }
}
''')
print(len(xml)-2,'fotogrammi',tot//1024,'KB')
