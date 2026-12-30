# Fotogrammi definitivi: posa -> inquadratura automatica -> PNG 64 colori + tabella dei tempi
import sys,json,os,time
QUI=os.environ.get('OUT',os.path.join(os.path.dirname(os.path.abspath(__file__)),'out'))
from anteprima import *
PASSO=66;MAXW,MAXH,MAXS=316,190,132
def piano(nm):
    """istanti unici e sequenza [(fotogramma, ms)]; i movimenti simmetrici riusano i fotogrammi al ritorno"""
    K=E[nm]['K'];T=[x[0] for x in K];ini=[sum(T[:i]) for i in range(len(T))]
    def tratto(a,b,passo=PASSO):   # istanti dal fotogramma chiave a al b
        t0,t1=ini[a],ini[a]+sum(T[a:b]);n=max(2,round((t1-t0)/passo));return [t0+(t1-t0)*i/n for i in range(n+1)]
    def andata_ritorno(su,giu_ms,h1,h0,passo=PASSO):
        t=su;n=len(t)-1;d=(t[-1]-t[0])/n;s=[(i,d) for i in range(n)]+[(n,h1)]+[(i,giu_ms/n) for i in range(n-1,0,-1)]+[(0,h0)];return t,s
    if nm in('SWING','SWING1','CAMMINATA'):
        n=round(sum(T)/PASSO);t=[sum(T)*i/n for i in range(n)];return t,[(i,sum(T)/n) for i in range(n)]
    if nm in('SWINGALTO','STRAPPO'):
        h=[i for i in range(len(K)) if K[i][2]==K[(i+1)%len(K)][2]][0];a=tratto(0,h);b=tratto(h+1,len(K))
        t=a+b[1:-1];return t,[(i,(a[-1]-a[0])/(len(a)-1)) for i in range(len(a)-1)]+[(len(a)-1,T[h])]+[(len(a)-1+i,(b[-1]-b[0])/(len(b)-1)) for i in range(1,len(b)-1)]
    if nm=='SWINGSQUAT':
        a=tratto(0,3);b=tratto(3,4);c=tratto(6,9);na,nb,nc=len(a)-1,len(b)-1,len(c)-1;t=a+b[1:]+c[1:-1]
        s=[(i,sum(T[0:3])/na) for i in range(na)]+[(na+i,T[3]/nb) for i in range(nb)]+[(na+nb,T[4])]+[(na+i,T[5]/nb) for i in range(nb-1,0,-1)]+[(na,120)]+[(na+nb+i,sum(T[6:9])/nc) for i in range(1,nc)];return t,s
    if nm=='AFFONDI':
        a=tratto(0,2);b=tratto(6,8);n=len(a)-1;t=a+b[1:]
        s=[(i,1000/n) for i in range(n)]+[(n,180)]+[(i,960/n) for i in range(n-1,0,-1)]+[(0,180)]+[(n+i,1000/n) for i in range(1,n)]+[(2*n,180)]+[(n+i,960/n) for i in range(n-1,0,-1)]+[(0,180)];return t,s
    if nm=='TWIST':
        a=tratto(0,2,60);n=len(a)-1;return a,[(i,1000/n) for i in range(n)]+[(n,120)]+[(i,1000/n) for i in range(n-1,0,-1)]+[(0,120)]
    if nm=='MENSOLA':
        a=tratto(0,4,76);return andata_ritorno(a,1900,450,250)
    if nm=='SPINTA':return andata_ritorno(tratto(0,2),1000,400,300)
    if nm=='SITUP':return andata_ritorno(tratto(0,2),1250,350,300)
    ps={'WINDMILL':84,'STACCO1':76,'GAMBE':70}.get(nm,PASSO);return andata_ritorno(tratto(0,1,ps),T[2],T[1],T[3])
def quadro(nm,ts):
    """riquadro che contiene tutto il movimento, dal corpo e dalla kettlebell proiettati"""
    e=E[nm];az,el=e['cam'];a,b=math.radians(az),math.radians(el);d=np.array([math.cos(a)*math.cos(b),math.sin(a)*math.cos(b),math.sin(b)]);x=nz(np.cross([0,0,1],d));y=np.cross(d,x);P_=[]
    for t in ts:
        q,kb=fotogramma(None,e,t);v=C.posa(q)[:13380];c=kb[0]+nz(kb[1])*.15
        P_+=[v[::7]]+[c+x*sx*.09+y*sy*.09 for sx in(-1,1) for sy in(-1,1)]
        if e.get('scaf'):P_+=[np.array([e['scaf'][0]+dx,dy,h]) for dx in(-.18,.18) for dy in(-.25,.25) for h in(0,e['scaf'][1])]
    P_+=[np.array(t,float) for t in e.get('terra',())]
    P_=np.vstack(P_);u=P_@x;w=P_@y;return x,y,u.min()-.03,u.max()+.03,w.min()-.05,w.max()+.032,d,e.get('dm',float(np.median((P_@d)[P_[:,2]<.25])))
def esporta(s,nm,camp=16):
    ts,seq=piano(nm);e=E[nm];x,y,u0,u1,w0,w1,d,dm=quadro(nm,ts)
    # un po' di pavimento ai lati
    gi=.10;u0-=gi;u1+=gi;sc=min(MAXW/(u1-u0),MAXH/(w1-w0),MAXS);W=int(round((u1-u0)*sc/2))*2;H=int(round((w1-w0)*sc/2))*2
    ctr=x*(u0+u1)/2+y*(w0+w1)/2;s.sc.render.resolution_x=W*2;s.sc.render.resolution_y=H*2;s.sc.cycles.samples=camp
    # pavimento centrato sotto la persona
    # ellisse che sfuma dentro il riquadro: mai tagliata dai bordi
    el=math.radians(e['cam'][1]);dh=nz([d[0],d[1],0]);um=(u0+u1)/2
    cp=x*um+dh*(dm/math.cos(el));wc=-(cp@dh)*math.sin(el)   # punto a terra sotto il corpo e sua altezza sullo schermo
    b=(wc-w0-.004)/math.sin(el);aa=(u1-u0)/2*.985;b=min(max(b,.32),aa*1.3);pc=(cp[0],cp[1],b,aa,math.radians(e['cam'][0]))
    print(nm,'pavimento',round(aa,2),round(b,2),flush=True);os.makedirs(f'{QUI}/{nm}',exist_ok=True)
    for j,t in enumerate(ts):
        fotogramma(s,e,t);s.camera(e['cam'][0],e['cam'][1],ctr,(u1-u0),pc,dist=9.);s.scatta('/tmp/_r.png')
        im=Image.open('/tmp/_r.png').convert('RGBA');bg=Image.new('RGBA',im.size,(0,0,0,255));bg.alpha_composite(im);bg.convert('RGB').resize((W,H),Image.LANCZOS).save(f'{QUI}/{nm}/{j:02d}.png')
    json.dump(dict(n=len(ts),w=W,h=H,scala=sc,seq=seq),open(f'{QUI}/{nm}/info.json','w'));print(nm,len(ts),W,H,round(sc),round(sum(x[1] for x in seq)),flush=True)
if __name__=='__main__':
    nomi=ORD if sys.argv[1]=='tutti' else sys.argv[1].split(',');s=Scena(C,300,200,16)
    for n in nomi:esporta(s,n,int(sys.argv[2]) if len(sys.argv)>2 else 16)
