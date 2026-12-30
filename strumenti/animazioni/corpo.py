# Corpo umano 3D (base MakeHuman, CC0): carica, modella, mette in posa. Assi: x avanti, y sinistra, z su. Metri.
import json,os,numpy as np
D=os.path.join(os.environ.get('MAKEHUMAN','makehuman'),'makehuman/data/')
P=np.array([[0,0,1],[1,0,0],[0,1,0]],float)          # da MakeHuman (x sinistra, y su, z avanti)
def nz(v):
    v=np.asarray(v,float);n=np.linalg.norm(v);return v/n if n>1e-9 else v
def rot(ax,deg):
    ax=nz(ax);t=np.radians(deg);K=np.array([[0,-ax[2],ax[1]],[ax[2],0,-ax[0]],[-ax[1],ax[0],0]]);return np.eye(3)+np.sin(t)*K+(1-np.cos(t))*K@K
def porta(a,b):
    a=nz(a);b=nz(b);c=np.cross(a,b);s=np.linalg.norm(c);d=a@b
    if s<1e-7:return np.eye(3) if d>0 else rot([0,1,0] if abs(a[1])<.9 else [1,0,0],180)
    return rot(c,np.degrees(np.arctan2(s,d)))
def tel(u,n):
    u=nz(u);n=nz(np.asarray(n)-(np.asarray(n)@u)*u);return np.stack([u,n,np.cross(u,n)],1)
def r2q(R):
    t=np.trace(R)
    if t>0:s=np.sqrt(t+1)*2;q=[s/4,(R[2,1]-R[1,2])/s,(R[0,2]-R[2,0])/s,(R[1,0]-R[0,1])/s]
    else:
        i=int(np.argmax(np.diag(R)));j=(i+1)%3;k=(i+2)%3;s=np.sqrt(max(1+R[i,i]-R[j,j]-R[k,k],1e-12))*2
        q=[0]*4;q[0]=(R[k,j]-R[j,k])/s;q[i+1]=s/4;q[j+1]=(R[j,i]+R[i,j])/s;q[k+1]=(R[k,i]+R[i,k])/s
    return nz(q)
def q2r(q):
    w,x,y,z=nz(q);return np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
def mix(A,B,f):
    a=r2q(A);b=r2q(B)
    if a@b<0:b=-b
    th=np.arccos(np.clip(a@b,-1,1))
    return q2r(a*(1-f)+b*f) if th<1e-4 else q2r((np.sin((1-f)*th)*a+np.sin(f*th)*b)/np.sin(th))
class Corpo:
    def __init__(s,muscoli=.55):
        vs=[];s.fac={};g=None
        for L in open(D+'3dobjs/base.obj'):
            p=L.split()
            if not p:continue
            if p[0]=='v':vs.append([float(x) for x in p[1:4]])
            elif p[0]=='g':g=p[1]
            elif p[0]=='f':s.fac.setdefault(g,[]).append([int(q.split('/')[0])-1 for q in p[1:]])
        V=np.array(vs)
        def tg(n,w):
            for L in open(D+'targets/macrodetails/'+n+'.target'):
                if L[0]=='#' or not L.strip():continue
                p=L.split();V[int(p[0])]+=w*np.array([float(x) for x in p[1:4]])
        tg('caucasian-male-young',1)
        for m,w in (('averagemuscle',1-muscoli),('maxmuscle',muscoli)):
            tg(f'universal-male-young-{m}-averageweight',w);tg(f'proportions/male-young-{m}-averageweight-idealproportions',w*.6)
        r=json.load(open(D+'rigs/default.mhskel'));J={k:V[i].mean(0) for k,i in r['joints'].items()}
        V=V@P.T*.1;J={k:v@P.T*.1 for k,v in J.items()}
        body=np.unique([i for f in s.fac['body'] for i in f]);z0=V[body,2].min();V[:,2]-=z0
        for k in J:J[k]=J[k]-[0,0,z0]
        k=1.78/V[body,2].max();V*=k;s.V=V
        s.B={b:dict(p=q['parent'],h=J[q['head']]*k,t=J[q['tail']]*k) for b,q in r['bones'].items()}
        s.ord=[];
        def giu(b):
            s.ord.append(b);[giu(c) for c in s.B if s.B[c]['p']==b]
        giu('root')
        W=json.load(open(D+'rigs/default_weights.mhw'))['weights'];n=len(V)
        M=np.zeros((n,len(s.ord)),np.float32)
        for b,l in W.items():
            j=s.ord.index(b)
            for i,x in l:M[i,j]+=x
        s.M=M/M.sum(1,keepdims=True)
        h=lambda b:s.B[b]['h']
        s.R={}
        for L,sg in (('L',1),('R',-1)):
            S,E_,W_=h('upperarm01.'+L),h('lowerarm01.'+L),h('wrist.'+L)
            m3=h('finger3-1.'+L);d0=nz(m3-W_);a0=nz(h('finger2-1.'+L)-h('finger5-1.'+L));a0=nz(a0-(a0@d0)*d0)   # verso l'indice
            pm=np.cross(d0,a0)*sg*-1
            tip=np.mean([s.B[f'finger{i}-3.{L}']['t'] for i in (2,3,4,5)],0)
            if (tip-m3)@pm<0:pm=-pm
            H,K,A=h('upperleg01.'+L),h('lowerleg01.'+L),h('foot.'+L)
            toe=h('toe2-1.'+L)-A;toe[2]=0
            s.R[L]=dict(S=S,E=E_,W=W_,d=d0,a=a0,p=pm,g=m3-W_+pm*.020+d0*.006,l1=np.linalg.norm(E_-S),l2=np.linalg.norm(W_-E_),
                na=nz(np.cross(E_-S,W_-E_)),H=H,K=K,A=A,g1=np.linalg.norm(K-H),g2=np.linalg.norm(A-K),toe=nz(toe),
                nl=nz(np.cross(K-H,A-K)) )
            # ginocchio quasi dritto a riposo: asse della cerniera = laterale rispetto alla punta del piede
            u=nz(K-H);lat=np.cross([0,0,1],nz(toe));s.R[L]['nl']=nz(-(-lat)) 
        s.anca=(s.R['L']['H']+s.R['R']['H'])/2
        s.spm=(s.R['L']['S']+s.R['R']['S'])/2
    @staticmethod
    def ik(A,C,polo,l1,l2):
        w=C-A;d=np.linalg.norm(w);dm=(l1+l2)*.9995
        if d>dm:C=A+w/d*dm;w=C-A;d=dm
        w=w/d;p=np.asarray(polo,float);p=nz(p-(p@w)*w);a=(l1*l1-l2*l2+d*d)/(2*d);h=np.sqrt(max(l1*l1-a*a,0))
        return A+w*a+p*h,C,nz(np.cross(p,w))
    def posa(s,q):
        """q: bacino(pos,R), torace R, testa R, mano L/R dict(g=punto presa,a=asse verso l'indice,polo,pugno,(d)), piede L/R dict(pos caviglia,yaw,pitch,polo)"""
        G={};R={};ord=s.ord;B=s.B
        Rp,Rc,Rh=q['Rp'],q['Rc'],q['Rh']
        R['root']=Rp
        for b,f in (('spine05',.12),('spine04',.3),('spine03',.52),('spine02',.78),('spine01',1)):R[b]=mix(Rp,Rc,f)
        for b,f in (('neck01',.25),('neck02',.5),('neck03',.75),('head',1)):R[b]=mix(Rc,Rh,f)
        t0=q['anca']-Rp@(s.anca-B['root']['h']);head={'root':t0}
        def testa(b):
            if b in head:return head[b]
            p=B[b]['p'];hp=testa(p);head[b]=hp+rr(p)@(B[b]['h']-B[p]['h']);return head[b]
        def rr(b):
            if b in R:return R[b]
            R[b]=rr(B[b]['p']);return R[b]
        s.info={}
        for L,sg in (('L',1),('R',-1)):
            r=s.R[L];m=q['mano'+L];c='clavicle.'+L;sh='shoulder01.'+L
            up=np.zeros(3);u=None
            a=nz(m['a'])
            for it in range(6):
                if u is None:el=0;fw=0
                else:
                    loc=Rc.T@u;ang=np.degrees(np.arccos(np.clip(-loc[2],-1,1)));el=max(0,ang-25)*.21*(1 if True else 0);fw=np.clip(loc[0],-1,1)*9*np.sin(np.radians(ang))
                    el*=min(1,max(0,.35+.65*(abs(loc[1])+max(loc[2],0)+.5*max(loc[0],0))))
                R[c]=Rc@rot([1,0,0],sg*(el+m.get('spalla',0)))@rot([0,0,1],-sg*0+sg*-fw)
                base=mix(np.eye(3),np.eye(3),0) if u is None else porta(R[c]@nz(r['E']-r['S']),u)
                R[sh]=mix(R[c],base@R[c],.35)
                for b in (c,sh,'upperarm01.'+L):head.pop(b,None)
                S=testa('upperarm01.'+L)
                if m.get('rel'):g=S+m['g']
                else:g=m['g']
                # orientamento della mano: dita lungo l'avambraccio, nocche lungo il manico
                f=nz(g-S) if u is None else f
                d=nz(m['d']) if 'd' in m else f
                if 'd' in m and 'dm' in m:d=nz(m['dm']*nz(m['d'])+(1-m['dm'])*f)
                d=nz(d-(d@a)*a)
                Rw=tel(d,a)@tel(r['d'],r['a']).T
                W=g-Rw@r['g']
                E_,W2,n=s.ik(S,W,m['polo'],r['l1'],r['l2'])
                u=nz(E_-S);f=nz(W2-E_)
            head['wrist.'+L]=W2
            Ru=tel(u,n)@tel(r['E']-r['S'],r['na']).T;Rf=tel(f,n)@tel(r['W']-r['E'],r['na']).T
            sw=porta(R[c]@nz(r['E']-r['S']),u)@R[c]
            R['upperarm01.'+L]=mix(sw,Ru,.5);R['upperarm02.'+L]=Ru;R['lowerarm01.'+L]=Rf
            tw=porta(Rw@nz(r['W']-r['E']),f)@Rw
            R['lowerarm02.'+L]=mix(Rf,tw,.55);R['wrist.'+L]=Rw
            k=m.get('pugno',1.);ax=np.cross(r['d'],r['p'])
            for i in (2,3,4,5):
                cu=0
                for j,x in ((1,62),(2,82),(3,48)):
                    cu+=x*k;R[f'finger{i}-{j}.{L}']=Rw@rot(ax,cu)
            pa=r['p']
            t1=rot(ax,18*k)@rot(r['d'],-sg*0)
            # pollice: si chiude sopra le dita, verso il mignolo
            th0=nz(s.B['finger1-3.'+L]['t']-s.B['finger1-1.'+L]['h'])
            for j,x in ((1,.45),(2,.8),(3,1.15)):
                meta=nz(r['p']*.75+r['d']*.35-r['a']*.6);R[f'finger1-{j}.{L}']=Rw@mix(np.eye(3),porta(th0,meta),min(x*k,1.0))
            s.info[L]=dict(S=S,E=E_,W=W2,f=f,u=u)
            r2=s.R[L];p=q['piede'+L];H=testa('upperleg01.'+L)
            toe=rot([0,0,1],p.get('yaw',0))@np.array([1,0,0]);Rfoot=rot(np.cross([0,0,1],toe),p.get('pitch',0))@porta(r2['toe'],toe) if 'R' not in p else p['R']@porta(r2['toe'],np.array([1.,0,0]))
            K,A,n=s.ik(H,np.asarray(p['pos'],float),p.get('polo',toe),r2['g1'],r2['g2'])
            # asse cerniera: polo x direzione gamba -> per il ginocchio punta a destra
            n0=nz(np.cross(r2['toe'],nz(r2['A']-r2['H'])))
            Rt=tel(K-H,n)@tel(r2['K']-r2['H'],n0).T;Rs=tel(A-K,n)@tel(r2['A']-r2['K'],n0).T
            sw=porta(Rp@nz(r2['K']-r2['H']),nz(K-H))@Rp
            R['upperleg01.'+L]=mix(sw,Rt,.6);R['upperleg02.'+L]=Rt;R['lowerleg01.'+L]=Rs;R['lowerleg02.'+L]=mix(Rs,Rfoot@np.eye(3),.12);R['foot.'+L]=Rfoot
            head['foot.'+L]=A
            for t in range(1,6):
                for j in (1,2,3):
                    if f'toe{t}-{j}.{L}' in B:R[f'toe{t}-{j}.{L}']=rot(np.cross([0,0,1],toe),p.get('dita',0))@Rfoot
            s.info[L].update(H=H,K=K,A=A)
        Rs=np.stack([rr(b) for b in ord]);T=np.stack([testa(b)-rr(b)@B[b]['h'] for b in ord])
        s.Rs,s.T=Rs,T
        # miscela lineare + doppi quaternioni: pieghe piene senza rigonfiamenti
        lin=np.einsum('nb,bij->nij',s.M,Rs);lt=s.M@T
        v1=np.einsum('nij,nj->ni',lin,s.V)+lt
        Q=np.stack([r2q(x) for x in Rs]);Q[(Q@Q[0])<0]*=-1
        # stesso emisfero dell'osso principale di ogni vertice
        mj=s.M.argmax(1);sg=np.sign(np.einsum('nk,bk->nb',Q[mj],Q));sg[sg==0]=1
        t4=np.concatenate([np.zeros((len(T),1)),T],1)
        def qm(a,b):
            w1,x1,y1,z1=a.T;w2,x2,y2,z2=b.T;return np.stack([w1*w2-x1*x2-y1*y2-z1*z2,w1*x2+x1*w2+y1*z2-z1*y2,w1*y2-x1*z2+y1*w2+z1*x2,w1*z2+x1*y2-y1*x2+z1*w2],1)
        Dq=.5*qm(t4,Q);w=s.M*sg;q0=w@Q;qd=w@Dq;nn=np.linalg.norm(q0,axis=1,keepdims=True);q0/=nn;qd/=nn
        cj=q0*[1,-1,-1,-1];tr=2*qm(qd,cj)[:,1:];x=np.concatenate([np.zeros((len(s.V),1)),s.V],1);v2=qm(qm(q0,x),cj)[:,1:]+tr
        return .45*v1+.55*v2
