# Scena Blender: vestiti, luci, kettlebell, resa di un fotogramma
import bpy,numpy as np,math
from corpo import *
def mat(nome,col,ruv=.6,spec=.3,ss=0):
    m=bpy.data.materials.new(nome);m.use_nodes=True;b=m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value=(*[ (c/255/12.92 if c/255<=.04045 else ((c/255+.055)/1.055)**2.4) for c in col],1);b.inputs['Roughness'].default_value=ruv
    b.inputs['Specular IOR Level'].default_value=spec;return m
class Scena:
    def __init__(s,corpo,W=300,H=200,campioni=48):
        s.c=corpo;bpy.ops.wm.read_factory_settings(use_empty=True);sc=s.sc=bpy.context.scene
        sc.render.engine='CYCLES';sc.cycles.device='CPU';sc.cycles.samples=campioni;sc.cycles.use_denoising=True;sc.cycles.max_bounces=4
        sc.render.film_transparent=True;sc.render.resolution_x=W;sc.render.resolution_y=H;sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGBA'
        sc.view_settings.view_transform='Standard';sc.render.use_persistent_data=True;sc.cycles.pixel_filter_type='BLACKMAN_HARRIS';sc.cycles.filter_width=1.3
        w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.75,.85,1,1);w.node_tree.nodes['Background'].inputs[1].default_value=.55
        V=corpo.V;R=corpo.R
        s.parti=[]
        tz=np.array(V)
        arm=np.zeros(len(V))
        for L in 'LR':
            r=R[L];u=r['E']-r['S'];f=((V-r['S'])@u)/(u@u);near=(V[:,1]*(1 if L=='L' else -1))>abs(r['S'][1])*.98
            arm=np.where(near,np.maximum(arm,f),arm)
        gin=R['L']['K'][2];anca=R['L']['H'][2];vita=anca+.115
        z=V[:,2]
        orlo=gin+.09;manica=.52
        tf=corpo.fac['helper-tights'];bf=corpo.fac['body'];x,y=V[:,0],V[:,1]
        collo=corpo.B['neck01']['h'][2];hc=corpo.B['head']['h']
        br=(np.abs(y)>abs(R['L']['S'][1])*.98)&(arm>0)&(z>1.0)
        tor=np.where(br&(arm>.05),1.,0.)
        s.nor=s.normali(V,bf+tf)
        # orli tagliati di netto: campo >0 = si tiene
        fm=[np.where(z>1.0,manica-arm,1.), np.where(tor>0,1.,z-(vita-.075)), collo+.004-z-.35*np.clip(x-.02,0,1)*1.0]
        fs=[z-orlo, vita+.012-z, .32-np.abs(y)]
        gm=np.abs(y)<.32
        s.agg('maglia',tf,mat('maglia',(24,170,155),.8,.15),gonfia=.011,campi=fm)
        s.agg('short',tf,mat('short',(62,104,196),.85,.1),gonfia=.008,campi=fs)
        # pelle: solo dove si vede, un po' sotto i vestiti
        coperta=np.minimum(np.minimum(manica-.12-np.where(z>1.0,arm,0), z-(orlo+.035)), collo-.05-.35*np.clip(x-.02,0,1)-z)
        s.agg('pelle',bf,mat('pelle',(226,172,134),.55,.25),campi=[-coperta, z-.070])
        X=x-hc[0];h=z-hc[2]
        hair=np.minimum(h-.012, 1.05*np.maximum(h-.045,0)-.35*np.maximum(.045-h,0)-.012-X)
        lato_=np.where((np.abs(y)>.064)&(h<.050)&(X>-.034),-.01,1.)
        s.agg('capelli',bf,mat('capelli',(70,44,30),.7,.2),gonfia=.009,campi=[hair,lato_])
        s.agg('scarpe',bf,mat('scarpe',(235,235,238),.5,.3),gonfia=.017,liscia=45,campi=[.100-z])
        s.occhi()
        s.kb();s.luci()
        bpy.ops.mesh.primitive_cube_add(size=1);o=s.scaf=bpy.context.object;o.scale=(.36,.5,.04);o.data.materials.append(mat('legno',(150,112,74),.7,.2));o.hide_render=True
        bpy.ops.mesh.primitive_cube_add(size=1);g=s.gamba=bpy.context.object;g.scale=(.05,.44,1.2);g.data.materials.append(mat('legno2',(96,72,50),.7,.2));g.hide_render=True
    @staticmethod
    def normali(V,F):
        n=np.zeros_like(V)
        F=np.array(F);a=np.cross(V[F[:,2]]-V[F[:,0]],V[F[:,3]]-V[F[:,1]])
        for k in range(4):np.add.at(n,F[:,k],a)
        l=np.linalg.norm(n,axis=1,keepdims=True);return n/np.maximum(l,1e-9)
    def agg(s,nome,fac,m,gonfia=0,liscia=0,campi=()):
        from scipy.sparse import csr_matrix
        n=len(s.c.V);vert=[{i:1.} for i in range(n)];F=[list(f) for f in fac];val=[list(c) for c in campi]
        for q in range(len(campi)):
            c=val[q];cache={};G=[]
            for f in F:
                if all(c[i]>0 for i in f):G.append(f);continue
                if all(c[i]<=0 for i in f):continue
                o=[]
                for i,j in zip(f,f[1:]+f[:1]):
                    if c[i]>0:o.append(i)
                    if (c[i]>0)!=(c[j]>0):
                        k=(min(i,j),max(i,j))
                        if k not in cache:
                            a_,b_=k;t=c[a_]/(c[a_]-c[b_]);t=min(max(t,.02),.98);w={}
                            for u,x in vert[a_].items():w[u]=w.get(u,0)+x*(1-t)
                            for u,x in vert[b_].items():w[u]=w.get(u,0)+x*t
                            cache[k]=len(vert);vert.append(w)
                            for z in range(len(val)):val[z].append(val[z][a_]*(1-t)+val[z][b_]*t)
                            val[q][-1]=1e-9
                        o.append(cache[k])
                if len(o)>2:G.append(o)
            F=G
        ids=sorted({i for f in F for i in f});mp={i:k for k,i in enumerate(ids)};F=[[mp[i] for i in f] for f in F]
        rr,cc,xx=[],[],[]
        for k,i in enumerate(ids):
            for u,x in vert[i].items():rr.append(k);cc.append(u);xx.append(x)
        W=csr_matrix((xx,(rr,cc)),shape=(len(ids),n))
        me=bpy.data.meshes.new(nome);me.from_pydata([(0,0,0)]*len(ids),[],F);ob=bpy.data.objects.new(nome,me);s.sc.collection.objects.link(ob);me.materials.append(m)
        me.polygons.foreach_set('use_smooth',[True]*len(F))
        if nome in('maglia','short'):
            so=ob.modifiers.new('sp','SOLIDIFY');so.thickness=.007;so.offset=-1
        sub=ob.modifiers.new('s','SUBSURF');sub.levels=1;sub.render_levels=1
        E=set()
        for f in F:
            for a,b in zip(f,f[1:]+f[:1]):E.add((min(a,b),max(a,b)))
        s.parti.append(dict(W=W,me=me,ob=ob,g=gonfia,l=liscia,E=np.array(sorted(E)),nome=nome))
    def occhi(s):
        m=mat('occhio',(40,30,28),.3,.5);s.oc=[]
        for k in ('helper-l-eye','helper-r-eye'):
            ids=np.unique([i for f in s.c.fac[k] for i in f]);bpy.ops.mesh.primitive_uv_sphere_add(radius=.0125,segments=16,ring_count=10);o=bpy.context.object;o.data.materials.append(m);s.oc.append((ids,o))
    def kb(s):
        # origine = centro del manico, palla verso -z, manico lungo y
        fe=mat('ferro',(255,122,26),.38,.5);gr=mat('manico',(170,172,176),.35,.6)
        e=bpy.data.objects.new('KB',None);s.sc.collection.objects.link(e);s.K=e;s.rb=.082;s.hb=.150
        bpy.ops.mesh.primitive_uv_sphere_add(radius=s.rb,segments=48,ring_count=24,location=(0,0,-s.hb));o=bpy.context.object;o.data.materials.append(fe)
        for v in o.data.vertices:
            if v.co.z<-.072:v.co.z=-.072
        o.data.polygons.foreach_set('use_smooth',[True]*len(o.data.polygons));o.parent=e
        cu=bpy.data.curves.new('m','CURVE');cu.dimensions='3D';cu.bevel_depth=.0155;cu.bevel_resolution=6;sp=cu.splines.new('BEZIER')
        pts=[((0,-.052,-.095),(0,-.056,-.12),(0,-.060,-.06)),((0,-.046,-.004),(0,-.060,-.02),(0,-.038,.002)),((0,.046,-.004),(0,.038,.002),(0,.060,-.02)),((0,.052,-.095),(0,.060,-.06),(0,.056,-.12))]
        sp.bezier_points.add(3)
        for b,(c,l,r) in zip(sp.bezier_points,pts):b.co=c;b.handle_left=l;b.handle_right=r
        o=bpy.data.objects.new('m',cu);s.sc.collection.objects.link(o);cu.materials.append(gr);o.parent=e
    def luci(s):
        def area(n,loc,en,dim,col=(1,1,1)):
            l=bpy.data.lights.new(n,'AREA');l.energy=en;l.size=dim;l.color=col;o=bpy.data.objects.new(n,l);s.sc.collection.objects.link(o);s.L.append((o,np.array(loc,float)));return o
        s.L=[];area('chiave',(2.2,-2.0,3.2),150,1.2,(1,.96,.9));area('riemp',(2.5,2.5,1.4),35,2,(.8,.9,1));area('contro',(-2.6,1.6,2.6),190,1.0,(.85,.93,1));area('contro2',(-2.2,-2.4,1.6),70,1.0)
        # pavimento: disco scuro che sfuma
        bpy.ops.mesh.primitive_circle_add(vertices=96,radius=1,fill_type='NGON');o=bpy.context.object;s.pav=o
        m=bpy.data.materials.new('pav');m.use_nodes=True;nt=m.node_tree;b=nt.nodes['Principled BSDF'];b.inputs['Base Color'].default_value=(.03,.034,.042,1);b.inputs['Roughness'].default_value=.85;b.inputs['Specular IOR Level'].default_value=.1
        tc=nt.nodes.new('ShaderNodeTexCoord');ln=nt.nodes.new('ShaderNodeVectorMath');ln.operation='LENGTH';mr=nt.nodes.new('ShaderNodeMapRange');mr.interpolation_type='SMOOTHSTEP';mr.inputs[1].default_value=.55;mr.inputs[2].default_value=1.;mr.inputs[3].default_value=1;mr.inputs[4].default_value=0
        nt.links.new(tc.outputs['Object'],ln.inputs[0]);nt.links.new(ln.outputs['Value'],mr.inputs[0]);nt.links.new(mr.outputs[0],b.inputs['Alpha']);o.data.materials.append(m)
        cam=bpy.data.cameras.new('c');s.cam=bpy.data.objects.new('c',cam);s.sc.collection.objects.link(s.cam);s.sc.camera=s.cam;cam.lens_unit='FOV'
    def camera(s,az,el,centro,largo,pav=(0,0,.62,.5),dist=6.):
        """az: 0 di fronte, -90 lato destro della persona, el gradi sopra; largo = metri inquadrati in orizzontale"""
        from mathutils import Matrix
        a,e=math.radians(az),math.radians(el);d=np.array([math.cos(a)*math.cos(e),math.sin(a)*math.cos(e),math.sin(e)]);c=np.array(centro,float)
        z=d;x=nz(np.cross([0,0,1],z));y=np.cross(z,x);p=c+d*dist
        s.cam.matrix_world=Matrix([[x[0],y[0],z[0],p[0]],[x[1],y[1],z[1],p[1]],[x[2],y[2],z[2],p[2]],[0,0,0,1]]);s.cam.data.sensor_fit='HORIZONTAL';s.cam.data.type='ORTHO';s.cam.data.ortho_scale=largo
        # luci solidali con la vista: chiave davanti a sinistra di chi guarda, controluce dietro
        from mathutils import Vector
        for (o,_),(lx,ly,lz) in zip(s.L,((-1.7,3.0,2.6),(2.6,.9,2.2),(1.6,2.4,-2.6),(-2.2,1.2,-2.2))):
            q=np.array([c[0],c[1],0])+x*lx+np.array([0,0,1.])*ly+nz([z[0],z[1],0])*lz;o.location=q
            o.rotation_mode='QUATERNION';o.rotation_quaternion=(Vector((c[0],c[1],.8))-Vector(q)).to_track_quat('-Z','Y')
        s.pav.location=(pav[0],pav[1],0);s.pav.scale=(pav[2],pav[3],1);s.pav.rotation_euler=(0,0,pav[4] if len(pav)>4 else 0)
    def metti(s,q,kb):
        v=s.c.posa(q);allf=s.c.fac['body']+s.c.fac['helper-tights'];n=s.normali(v,allf);s.v=v
        for p in s.parti:
            c=p['W']@(v+n*p['g'])
            if p['l']:
                E=p['E'];dg=np.bincount(E.ravel(),minlength=len(c))[:,None]
                for _ in range(p['l']):
                    a=np.zeros_like(c);np.add.at(a,E[:,0],c[E[:,1]]);np.add.at(a,E[:,1],c[E[:,0]]);c=.5*c+.5*a/dg
            p['me'].vertices.foreach_set('co',c.astype(np.float32).ravel());p['me'].update()
        for ids,o in s.oc:o.location=v[ids].mean(0)+s.occhio_avanti(q)*.003
        from mathutils import Matrix
        if kb is not None:
            o,b,a=kb;z=-nz(b);y=nz(np.asarray(a)-(np.asarray(a)@z)*z);x=np.cross(y,z)
            s.K.matrix_world=Matrix([[x[0],y[0],z[0],o[0]],[x[1],y[1],z[1],o[1]],[x[2],y[2],z[2],o[2]],[0,0,0,1]])
    def occhio_avanti(s,q):return q['Rh']@np.array([1.,0,0])
    def scatta(s,f):
        s.sc.render.filepath=f;bpy.ops.render.render(write_still=True)
