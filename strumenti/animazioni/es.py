from mosse import *
E={};DR=.972
LATO=(-60,7);TRE=(-32,7)
def pari(y,w,k=4):return dict(ry=-y,ly=y,rw=-w,lw=w,rk=k,lk=k)
# --- swing ---
S=pari(.17,14,6)
top=dict(ax=.015,az=DR-.004,bp=-3,tp=-4,hp=0,**S)
hike=dict(ax=gambe(.80,.05,.17),az=.80,bp=58,tp=60,hp=28,**S)
sale=dict(ax=-.06,az=.925,bp=18,tp=20,hp=8,**S);scende=dict(ax=.0,az=DR-.008,bp=3,tp=3,hp=2,**S)
E['SWING']=dict(st=dict(presa='sopra'),cam=LATO,K=[
 (300,1,dict(**hike,ph=-34,ka=-50,r=.58)),(330,2,dict(**sale,ph=22,ka=14)),(330,1,dict(**top,ph=84,ka=88,r=.64)),(330,2,dict(**scende,ph=42,ka=44))])
E['SWING1']=dict(st=dict(presa='una',pend=1),cam=LATO,K=[
 (300,1,dict(**hike,ph=-34,ka=-50,r=.58,pl=14,lph=-50,lps=18)),(330,2,dict(**sale,ph=22,ka=14,pl=12,lph=-5)),(330,1,dict(**top,ph=84,ka=88,r=.64,pl=8,lph=38)),(330,2,dict(**scende,ph=42,ka=44,pl=10,lph=16))])
alto=dict(**{**top,'bp':0,'tp':0},ph=178,ka=181,r=.80,gr=20)
E['SWINGALTO']=dict(st=dict(presa='sopra'),cam=LATO,ctr=(0,0,1.06),lar=2.6,K=[
 (290,1,dict(**hike,ph=-34,ka=-50,r=.58)),(280,3,dict(**sale,ph=24,ka=16)),(380,2,dict(**top,ph=95,ka=98,r=.64)),(420,0,alto),(330,1,alto),(270,3,dict(**top,ph=95,ka=100,r=.64)),(330,2,dict(**scende,ph=42,ka=44))])
def gob(p,**k):return dict(tp=p,bp=p*.8,hp=min(p*.3,8),kx=.245,ky=0,kz=-.10,ka=0,gr=14,fg=90,**k)
GI=dict(az=.47,ax=gambe(.47,.15,.17,kout=.09))
def gs(p,ph,**k):return dict(tp=p,bp=p*.8,hp=min(p*.3,8),ph=ph,r=.265,ka=0,cor=1,gr=14,**k)
P=pari(.17,20,6)
E['SWINGSQUAT']=dict(st=dict(presa='sopra'),cam=(-52,7),K=[
 (300,1,dict(**hike,ph=-34,ka=-50,r=.58,cor=0)),(330,2,dict(**sale,ph=22,ka=14,cor=0)),(420,0,dict(**top,ph=80,ka=80,cor=0)),(650,0,gs(0,68,az=DR,ax=0,**S)),(150,0,gs(20,52,**GI,**S)),(700,0,gs(20,52,**GI,**S)),(380,1,gs(0,68,az=DR,ax=0,**S)),(300,3,dict(**top,ph=66,ka=62,r=.56,cor=0)),(300,2,dict(**scende,ph=36,ka=36,cor=0))])
# --- stacchi ---
A=pari(.15,8,3);tz=68;azb=.224+.583-TL*np.cos(np.radians(tz))
giuS=dict(az=azb,ax=gambe(azb,.09,.15),bp=tz,tp=tz,hp=30,ph=2,r=.583,ka=0,gr=35,**A);suS=dict(az=DR-.002,ax=.012,bp=-2,tp=-3,hp=0,ph=24,r=.66,ka=0,gr=80,**A)
E['STACCO']=dict(st=dict(presa='sopra'),cam=LATO,K=[(950,0,giuS),(350,0,suS),(1000,0,suS),(250,0,giuS)])
B=pari(.34,36,4);azs=.224+.583-TL*np.cos(np.radians(52))
E['SUMOSTACCO']=dict(st=dict(presa='sopra'),cam=(-28,8),K=[(950,0,dict(az=azs,ax=-.24,bp=50,tp=52,hp=18,ph=-9,r=.583,gr=45,**B)),(350,0,dict(az=.905,ax=.01,bp=-1,tp=-2,ph=23,r=.66,gr=80,**B)),(1000,0,dict(az=.905,ax=.01,bp=-1,tp=-2,ph=23,r=.66,gr=80,**B)),(250,0,dict(az=azs,ax=-.24,bp=50,tp=52,hp=18,ph=-9,r=.583,gr=45,**B))])
s0=dict(ay=.045,ly=.10,lw=4,az=DR-.004,ax=.0,rgp=-4,rgl=.955,ph=12,r=.66,ea=30,lph=4,lps=14,gap=2);s1=dict(ay=.05,ly=.10,lw=4,az=.935,ax=-.10,bp=78,tp=76,hp=40,rgp=-79,rgl=.985,ph=3,r=.66,ea=30,lph=6,lps=12,gap=2)
E['STACCO1']=dict(st=dict(presa='una',pend=1),cam=(-66,7),ctr=(-.12,0,.92),lar=2.5,K=[(1200,0,s0),(300,0,s1),(1100,0,s1),(300,0,s0)])
E['MENSOLA']=dict(st=dict(presa='sopra'),cam=LATO,scaf=(.70,1.20),ctr=(.12,0,.92),K=[(750,1,giuS),(450,3,dict(az=DR-.01,ax=0,bp=0,tp=0,ph=42,r=.46,gr=50,**A)),(420,3,dict(az=DR,ax=.01,ph=96,r=.36,gr=45,**A)),(500,2,dict(az=DR,ax=.03,bp=2,tp=5,ph=94,r=.56,gr=30,**A)),
 (350,0,dict(az=DR,ax=.03,bp=2,tp=6,hp=4,ph=88.5,r=.575,gr=25,**A)),(420,1,dict(az=DR,ax=.03,bp=2,tp=6,hp=4,ph=88.5,r=.575,gr=25,**A)),(420,3,dict(az=DR,ax=.01,ph=96,r=.36,gr=45,**A)),(750,2,dict(az=DR-.01,ax=0,bp=0,tp=0,ph=40,r=.47,gr=50,**A)),(250,0,giuS)])
# --- squat ---
def quattro(a,b,g=1000,f1=300,s_=900,f2=250):return [(g,0,a),(f1,0,b),(s_,0,b),(f2,0,a)]
E['GOBLET']=dict(st=dict(presa='corni',tor=1),cam=TRE,K=quattro(gob(0,az=DR,ax=0,**P),gob(20,**GI,**{**P,'rk':12,'lk':12})))
N=pari(.13,10,3);E['SQUAT']=dict(st=dict(presa='corni',tor=1),cam=LATO,K=quattro(gob(0,az=DR,ax=0,**N),gob(30,az=.50,ax=gambe(.50,.15,.13,kout=.02),**{**N,'rk':6,'lk':6})))
E['SUMOSQUAT']=dict(st=dict(presa='sopra'),cam=(-24,8),K=quattro(dict(az=.905,ax=.0,ph=23,r=.66,gr=80,**B),dict(az=.50,ax=-.10,bp=14,tp=16,hp=4,ph=17,r=.66,gr=80,**B)))
def aff(**k):return gob(2,**k)
f0=aff(az=DR,ax=0)
def meta(c):o='l' if c=='r' else 'r';return aff(**{'az':.80,'ax':-.17,c+'x':-.55,c+'z':.05,c+'p':38})
def fondo(c):return aff(**{'az':.555,'ax':-.33,c+'x':-.95,c+'p':66})
E['AFFONDI']=dict(st=dict(presa='corni',tor=1),cam=(-55,7),ctr=(-.2,0,.92),pav=(-.2,0,.85,.55),K=[(480,1,f0),(520,2,meta('l')),(180,0,fondo('l')),(480,1,fondo('l')),(480,2,meta('l')),(180,0,f0),(480,1,f0),(520,2,meta('r')),(180,0,fondo('r')),(480,1,fondo('r')),(480,2,meta('r')),(180,0,f0)])
# --- parte alta ---
st_=dict(ax=-.12,az=.80,bp=58,tp=60,hp=34,lx=.30,ly=.13,lw=4,rx=-.34,ry=-.14,rw=-18,rp=0,ea=90,lgx=.27,lgy=.15,lgz=.625,lax=.25,lay=-1,laz=.2,ldx=.75,ldy=0,ldz=-.65,lpu=.12,lpx=-.2,lpy=1,lpz=.5)
E['REMATORE']=dict(st=dict(presa='una',pend=1,lib_ass=1),cam=(-62,7),K=[(700,0,dict(**st_,ph=2,r=.612,gr=8)),(350,0,dict(**st_,ph=-50,r=.35,gr=14)),(900,0,dict(**st_,ph=-50,r=.35,gr=14)),(200,0,dict(**st_,ph=2,r=.612,gr=8))])
RK=dict(kx=.115,ky=.0,kz=.13,ea=58,th=-127,px=.3,py=-.45,pz=-1,dx=.05,dy=-.05,dz=1,lps=12)
MK=dict(kx=.06,ky=-.15,kz=.40,ea=35,th=-127,px=.15,py=-1,pz=-.55,dx=.02,dy=0,dz=1,lps=16)
LK=dict(kx=.0,ky=-.02,kz=.82,ea=12,th=-127,px=-.1,py=-1,pz=-.25,dx=0,dy=0,dz=1,lps=20)
E['SPINTA']=dict(st=dict(presa='una',tor1=1,dd=1),cam=(-26,6),ctr=(0,0,1.05),K=[(430,1,dict(**RK,az=DR)),(470,2,dict(**MK,az=DR)),(400,0,dict(**LK,az=DR)),(520,1,dict(**LK,az=DR)),(500,2,dict(**MK,az=DR)),(300,0,dict(**RK,az=DR))])
SDR=dict(ax=0,az=.108,bp=-90,tp=-90,hp=-84,rx=.46,ry=-.15,lx=.46,ly=.15,rw=-6,lw=6)
lib=dict(lgx=-.12,lgy=.44,lgz=.045,lax=0,lay=-1,laz=0,ldx=1,ldy=.2,ldz=0,lpu=.1,lpx=0,lpy=1,lpz=.2)
E['PANCA']=dict(st=dict(presa='una',ass1=1,dd=1,lib_ass=1),cam=(-42,16),ctr=(-.12,0,.38),lar=2.1,pav=(-.12,0,.95,.6),K=[(800,0,dict(**SDR,**lib,kx=-.30,ky=-.40,kz=.41,ea=55,th=-127,px=.6,py=-1,pz=-.8,dx=0,dy=.0,dz=1)),(350,0,dict(**SDR,**lib,kx=-.45,ky=-.21,kz=.95,ea=30,th=-127,px=.6,py=-1,pz=0,dx=0,dy=0,dz=1)),(1000,0,dict(**SDR,**lib,kx=-.45,ky=-.21,kz=.95,ea=30,th=-127,px=.6,py=-1,pz=0,dx=0,dy=0,dz=1)),(250,0,dict(**SDR,**lib,kx=-.30,ky=-.40,kz=.41,ea=55,th=-127,px=.6,py=-1,pz=-.8,dx=0,dy=.0,dz=1))])
cr0=dict(**SDR,**lib,fl=20,r=.57,ea=90,th=-127,px=.3,py=-.3,pz=-1);cr1=dict(**SDR,**lib,fl=95,r=.66,ea=90,th=-127,px=.3,py=-1,pz=0)
E['CROCI']=dict(st=dict(presa='una',arcl=1,lib_ass=1),cam=(-24,24),ctr=(-.05,-.05,.36),lar=2.0,pav=(-.12,0,.95,.75),K=[(1000,0,cr0),(350,0,cr1),(1300,0,cr1),(300,0,cr0)])
def cu(al,be):return dict(az=DR,al=al,be=be,ea=180,lps=10)
E['CURL']=dict(st=dict(presa='una',gom=1,pend=1),cam=(-56,7),K=[(900,0,cu(2,8)),(350,0,cu(12,138)),(1100,0,cu(12,138)),(300,0,cu(2,8))])
L_=dict(lps=20)
E['STRAPPO']=dict(st=dict(presa='una'),cam=(-52,6),ctr=(0,0,1.02),lar=2.55,K=[
 (290,1,dict(**hike,ph=-34,r=.58,pl=14,th=-12,lph=-48,**L_)),(260,3,dict(**sale,ph=24,r=.575,pl=12,th=6,lph=0,**L_)),(230,3,dict(**top,ph=70,r=.40,pl=6,th=-18,gr=55,lph=18,**L_)),(280,2,dict(**top,ph=135,r=.50,pl=2,th=-75,gr=45,lph=22,**L_)),(550,0,dict(**{**top,'tp':0,'bp':0},ph=180,r=.84,th=-127,gr=20,lph=16,lps=26)),
 (320,1,dict(**{**top,'tp':0,'bp':0},ph=180,r=.84,th=-127,gr=20,lph=16,lps=26)),(260,3,dict(**top,ph=118,r=.46,pl=2,th=-82,gr=45,lph=20,**L_)),(320,2,dict(**scende,ph=48,r=.56,pl=10,th=-4,gr=20,lph=12,**L_))])
W0=dict(ry=-.26,ly=.26,rw=22,lw=40,rk=0,lk=0,ax=0,ay=0,az=.952,ph=180,r=.86,ea=5,th=-127,px=0,py=-1,pz=0,dx=0,dy=0,dz=1,lgx=.08,lgy=.32,lgz=.86,lpx=-.6,lpy=1,lpz=0,lax=1,lay=0,laz=0,lpu=.15)
W1={**W0,**dict(ay=-.13,ax=-.10,az=.918,br=-42,bp=14,tr=-80,tp=26,hr=-66,hp=0,lgx=.13,lgy=.36,lgz=.24)}
E['WINDMILL']=dict(st=dict(presa='una',dd=1,lib_ass=1),cam=(-12,6),ctr=(0,.02,1.08),lar=2.65,K=[(1500,0,W0),(450,0,W1),(1400,0,W1),(350,0,W0)])
def tw(y,**k):return dict(ax=-.12,az=.108,bp=-28,tp=-24,ty=y,hp=-4,hy=y*.35,rx=.42,lx=.42,ry=-.10,ly=.10,rz=.07,lz=.07,rw=-4,lw=4,rp=-14,lp=-14,ka=0,fg=80,gr=30,**k)
tC=tw(0,kx=.31,ky=0,kz=-.10);tL=tw(52,kx=.36,ky=.0,kz=-.27);tR=tw(-52,kx=.36,ky=0,kz=-.27)
E['TWIST']=dict(terra=[(.62,-.2,0),(.62,.2,0)],dm=.12,st=dict(presa='corni',tor=1,spin=1,punta=0,polog=(0,0,3)),cam=(-10,17),ctr=(0,0,.42),lar=1.9,pav=(0,0,.75,.6),K=[(480,1,tR),(480,2,tC),(480,1,tL),(480,2,tC)])
def si(bp,tp,hp,kz=-.10):return dict(ax=0,az=.108,bp=bp,tp=tp,hp=hp,rx=.46,lx=.46,ry=-.13,ly=.13,rw=-6,lw=6,kx=.20,ky=0,kz=kz,ka=-tp,gr=62,fg=90)
E['SITUP']=dict(st=dict(presa='corni',tor=1),cam=(-60,10),ctr=(-.12,0,.40),lar=2.1,pav=(-.12,0,.95,.6),K=[(450,1,si(-90,-90,-82)),(650,2,si(-58,-38,-18)),(350,0,si(-10,6,8)),(600,1,si(-10,6,8)),(650,2,si(-58,-42,-24)),(300,0,si(-90,-90,-82))])
def le(a,bp):return dict(ax=.0,az=.108,bp=bp,tp=-90,hp=-84,rgp=a,lgp=a,gap=2,kx=-1.08,ky=0,kz=.088,ka=-90,gr=90,fg=170)
E['GAMBE']=dict(st=dict(presa='sopra',ass=1),cam=(-62,12),ctr=(-.10,0,.46),lar=2.55,pav=(-.1,0,1.15,.6),K=[(1050,0,le(84,-90)),(250,0,le(172,-97)),(1400,0,le(172,-97)),(250,0,le(84,-90))])
ov=dict(ph=180,r=.86,ea=5,th=-127,px=0,py=-1,pz=-.1,dx=0,dy=0,dz=1,tp=1,bp=2)
def passo(c,**k):o='l' if c=='r' else 'r';return {c:0} and dict(**ov,**k)
E['CAMMINATA']=dict(st=dict(presa='una',dd=1),cam=(-48,6),ctr=(0,0,1.05),lar=2.6,K=[
 (330,3,dict(**ov,az=.935,rx=.30,rp=-16,lx=-.34,lp=34,by=6,ty=-3,lph=22,lps=10,ry=-.09,ly=.09)),(330,3,dict(**ov,az=.962,rx=.0,rp=0,lx=-.10,lz=.09,lp=30,lph=0,lps=10,ry=-.09,ly=.09)),
 (330,3,dict(**ov,az=.935,rx=-.34,rp=34,lx=.30,lp=-16,by=-6,ty=3,lph=-22,lps=10,ry=-.09,ly=.09)),(330,3,dict(**ov,az=.962,rx=-.10,rz=.09,rp=30,lx=.0,lp=0,lph=0,lps=10,ry=-.09,ly=.09))])
ORD='SWING SWING1 SWINGALTO SWINGSQUAT STACCO SUMOSTACCO STACCO1 MENSOLA GOBLET SQUAT SUMOSQUAT AFFONDI REMATORE SPINTA PANCA CROCI CURL STRAPPO WINDMILL TWIST SITUP GAMBE CAMMINATA'.split()
