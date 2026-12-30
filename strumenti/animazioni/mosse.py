# Canali -> posa. Angoli in gradi, metri. Lato vicino = destro (R, y negativa).
from corpo import *
import copy
C=Corpo();RR=C.R['R'];AZ=RR['A'][2]+.012;HZ=C.anca[2];TL=C.spm[2]-C.anca[2];G1,G2=RR['g1'],RR['g2']
BASE=dict(ax=0,ay=0,az=HZ-.012,bp=0,br=0,by=0,tp=0,tr=0,ty=0,hp=0,hr=0,hy=0,
 rx=0,ry=-.13,rz=0,rw=-10,rp=0,rk=0, lx=0,ly=.13,lz=0,lw=10,lp=0,lk=0,      # piedi: posizione, imbardata, punta, ginocchio in fuori
 ph=0,r=.585,pl=0,kx=0,ky=0,kz=0,ka=0,kh=0,                                  # kettlebell: arco dalle spalle o posizione; ka = palla nel piano sagittale
 th=0,ea=0,                                                                  # una mano: palla attorno al manico; rotazione del manico
 lph=0,lr=.56,lps=14,lea=0, gr=30,gl=30, sr=0,sl=0, dr=0, pr=1,pl_=1)
def su(p,r,y):  # pitch avanti, roll verso destra(+), yaw a sinistra(+)
    return rot([0,0,1],y)@rot([0,1,0],p)@rot([1,0,0],r)
def su2(p,r,y):return rot([0,1,0],p)@rot([1,0,0],r)@rot([0,0,1],y)   # torsione attorno alla propria colonna
def dirv(ph,ps=0):
    a,b=np.radians(ph),np.radians(ps);return np.array([np.sin(a)*np.cos(b),np.sin(b),-np.cos(a)*np.cos(b)])
def posa(k,stile):
    k={**BASE,**k};U=su2 if stile.get('spin') else su;q=dict(anca=np.array([k['ax'],k['ay'],k['az']]),Rp=U(k['bp'],k['br'],k['by']),Rc=U(k['tp'],k['tr'],k['ty']),Rh=U(k['hp'],k['hr'],k['hy']))
    for L,c,sg in (('R','r',-1),('L','l',1)):
        yaw=k[c+'w'];toe=rot([0,0,1],yaw)@np.array([1,0,0]);pit=k[c+'p']
        pos=np.array([k[c+'x'],k[c+'y'],AZ+k[c+'z']]);
        if pit and stile.get('punta',1):   # tallone alzato: ruota sull'avampiede
            fr=toe*.15-np.array([0,0,AZ]);pos=pos+fr-rot(np.cross([0,0,1],toe),pit)@fr
        if c+'gp' in k:   # gamba tesa che ruota all'anca, piede solidale
            pit=-k[c+'gp'];H=q['anca']+q['Rp']@(C.R[L]['H']-C.anca);pos=H+dirv(k[c+'gp'],sg*k.get('gap',0))*(G1+G2)*k.get(c+'gl',.985);toe2=rot([0,1,0],pit)@np.array([1.,0,0])
            q['piede'+L]=dict(pos=pos,R=rot([0,1,0],pit+k.get(c+'fx',0)),polo=toe2);continue
        q['piede'+L]=dict(pos=pos,yaw=yaw,pitch=pit,dita=0,polo=rot([0,0,1],sg*k[c+'k'])@toe+np.array(stile.get('polog',(0,0,0)),float))
    # spalle stimate dal torace (il corpo poi solleva la clavicola da solo)
    dt=q['Rc']@(C.spm-C.anca)*.86+q['Rp']@(C.spm-C.anca)*.14
    M=q['anca']+dt;sR=M+q['Rc']@np.array([0,-.2,0]);sL=M+q['Rc']@np.array([0,.2,0]);kb=None
    Y=np.array([0,1.,0]);tors=q['Rc']
    def polo(sg,ang,phi):   # gomito: indietro/in basso rispetto al braccio, aperto in fuori di ang
        v=tors@np.array([-1,0,-.35]) if phi<60 else np.array([-.2,0,-1.])
        f=np.clip((phi-30)/60,0,1);v=(1-f)*(tors@np.array([-1,0,-.3]))+f*np.array([-.25,0,-1.])
        if phi>90:
            g=np.clip((phi-90)/90,0,1);v=(1-g)*v+g*np.array([.9,0,-.1])
        return nz(v)*np.cos(np.radians(ang))+tors@np.array([0,sg,0])*np.sin(np.radians(ang))
    t=stile['presa']
    if t in('sopra','corni'):
        cor=k['cor'] if 'cor' in k else (1. if t=='corni' else 0.)
        if stile.get('ass'):o=np.array([k['kx'],k['ky'],k['kz']])
        elif stile.get('tor'):o=M+tors@np.array([k['kx'],k['ky'],k['kz']])
        else:o=M+dirv(k['ph'],k['pl'])*k['r']
        b=dirv(k['ka'],k['kh']);ax=rot([0,0,1],k['ty'] if stile.get('gira') else 0)@Y;ax=nz(ax-(ax@b)*b)
        kb=(o,b,ax);phi=k['ph'] if not (stile.get('ass') or stile.get('tor')) else k.get('fg',40)
        for L,sg in (('R',-1),('L',1)):
            g=(1-cor)*(o+ax*sg*.030)+cor*(o+b*.050+ax*sg*.056);a=nz((1-cor)*(-ax*sg)+cor*-b)
            q['mano'+L]=dict(g=g,a=a,polo=polo(sg,k['gr'],phi))
    else:
        phi=k['ph'];S=sR
        a0=rot([0,0,1],k['ea'])@Y          # ea 0: palmo indietro/avanti (pronata); 90: manico avanti-dietro col pollice avanti
        if stile.get('ass1'):g=np.array([k['kx'],k['ky'],k['kz']])
        elif stile.get('gom'):
            E_=S+RR['l1']*dirv(k['al'],-3);g=E_+(RR['l2']+.094)*dirv(k['be'],2);k['px'],k['py'],k['pz']=nz(E_-(S+g)/2+1e-4*np.array([-1,0,0]))
        elif stile.get('arcl'):f_=np.radians(k['fl']);g=S+k['r']*np.array([k.get('fx',.05),-np.cos(f_),np.sin(f_)])
        elif stile.get('tor1'):g=S+tors@np.array([k['kx'],k['ky'],k['kz']])
        else:g=S+dirv(phi,k['pl'])*k['r']
        m=dict(g=g,a=a0,polo=polo(-1,k['gr'],phi))
        if 'px' in k:m['polo']=np.array([k['px'],k['py'],k['pz']],float)
        if stile.get('dd'):m['d']=np.array([k['dx'],k['dy'],k['dz']],float);m['dm']=k.get('dm',1)
        q['manoR']=m;q['_k1']=k['th']
        lp=dirv(k['lph'],k['lps'])*k['lr']
        if stile.get('lib_ass'):gl=np.array([k['lgx'],k['lgy'],k['lgz']])
        else:gl=sL+lp
        aL=rot([0,0,1],-k['lea'])@np.array([1.,0,0])
        q['manoL']=dict(g=gl,a=aL,polo=np.array([k['lpx'],k['lpy'],k['lpz']],float) if 'lpx' in k else polo(1,k['gl'],k['lph']),pugno=k.get('lpu',.35))
        if 'ldx' in k:q['manoL']['d']=np.array([k['ldx'],k['ldy'],k['ldz']],float);
        if 'lax' in k:q['manoL']['a']=np.array([k['lax'],k['lay'],k['laz']],float)
    return q,kb
def kb1(q,k,info):
    """kettlebell in una mano: calcolata dopo la cinematica, dalla mano destra"""
    f=info['f'];a=nz(q['manoR']['a'])
    d=nz(q['manoR']['d']) if 'd' in q['manoR'] else f
    d=nz(d-(d@a)*a);return q['_g'],nz(rot(a,k)@d),a
def hermite(K,t):
    """K: lista (durata, tipo, canali); tipo 0 fermo-fermo 1 parte 2 arriva 3 passa"""
    n=len(K);T=[x[0] for x in K];t%=sum(T);i=0
    while t>=T[i]:t-=T[i];i+=1
    ch=set().union(*[x[2] for x in K]);g=lambda j,c:K[j%n][2].get(c,BASE.get(c,0))
    def vel(j,c):
        a,b=K[(j-1)%n],K[j%n]
        if not(a[1] in(1,3) and b[1]>=2):return 0.
        d1=(g(j,c)-g(j-1,c))/a[0];d2=(g(j+1,c)-g(j,c))/b[0]
        return 0. if d1*d2<=0 else 3*(a[0]+b[0])/((2*b[0]+a[0])/d1+(b[0]+2*a[0])/d2)
    f=t/T[i];h=f*f*(3-2*f);o={}
    for c in ch:o[c]=g(i,c)+(g(i+1,c)-g(i,c))*h+vel(i,c)*f*(1-f)**2*T[i]-vel(i+1,c)*f*f*(1-f)*T[i]
    return o
def gambe(az,gin,y=.13,x=0,kout=0):
    """bacino indietro quanto serve perche' il ginocchio stia 'gin' metri davanti alla caviglia"""
    hy=abs(RR['H'][1]);dz=G2*G2-gin*gin-.0;kz=AZ+np.sqrt(max(dz-(kout)**2,.01));l=G1*G1-(az-kz)**2-(y+kout-hy)**2
    return x+gin-np.sqrt(max(l,0))
