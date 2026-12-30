import sys,os
import es
from es import *
from scena import *
from PIL import Image,ImageDraw
def fotogramma(s,e,t):
    k=hermite(e['K'],t);k={**BASE,**k};q,kb=posa(k,e['st'])
    C.posa(q);pr={}
    for L in ('R','L'):   # dove finiscono davvero le mani dopo la cinematica
        i=C.info[L];m=q['mano'+L];a=nz(m['a']);d=i['f']
        if 'd' in m:d=nz(m.get('dm',1)*nz(m['d'])+(1-m.get('dm',1))*d)
        d=nz(d-(d@a)*a);Rw=tel(d,a)@tel(C.R[L]['d'],C.R[L]['a']).T;pr[L]=(i['W']+Rw@C.R[L]['g'],d,a)
    if kb is None:
        p,d,a=pr['R'];b=dirv(k['ka'],k['kh']) if e['st'].get('pend') else rot(a,k['th'])@d;kb=(p,b,a)
    else:
        kb=(kb[0]+(pr['R'][0]-q['manoR']['g']+pr['L'][0]-q['manoL']['g'])/2,)+tuple(kb[1:])
    if s is None:return q,kb
    s.metti(q,kb)
    sc=e.get('scaf');s.scaf.hide_render=s.gamba.hide_render=not sc
    if sc:s.scaf.location=(sc[0],0,sc[1]-.02);s.gamba.location=(sc[0]+.15,0,sc[1]/2-.02)
    return q,kb
if __name__=='__main__':
    nomi=sys.argv[1].split(',');n=int(sys.argv[2]);W,H=int(os.environ.get('LW',300)),int(os.environ.get('LH',260));s=Scena(C,W,H,10)
    S=Image.new('RGB',(W*n,H*len(nomi)))
    for r,nm in enumerate(nomi):
        e=E[nm];T=sum(x[0] for x in e['K'])
        for j in range(n):
            fotogramma(s,e,T*j/n);az,el=e['cam'];s.camera(az,el,e.get('ctr',(0,0,.92)),e.get('lar',2.35),e.get('pav',(0,0,.75,.55)));s.scatta('/tmp/_a.png')
            im=Image.open('/tmp/_a.png');S.paste(im,(j*W,r*H),im)
    S.save('/tmp/ant.png');print(S.size)
