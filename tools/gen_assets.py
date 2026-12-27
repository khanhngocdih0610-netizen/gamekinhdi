import numpy as np, struct, json, io, math
from PIL import Image
R=np.random.default_rng(11); N=128
y,x=np.mgrid[0:N,0:N]
def noise(c,a=18):
    n=R.normal(0,a,(N,N,1))+np.kron(R.normal(0,a,(8,8,1)),np.ones((16,16,1)))
    return np.array(c,float)+n
def mul(t,m,k=.55): t[m]*=k; return t
T={"wood":mul(noise((96,66,40),9),((x+6*np.sin(y/19))%21<2)),
"plaster":noise((158,150,118),8),
"brick":mul(noise((128,68,50)),(y%24<3)|((x+32*((y//24)%2))%64<3)),
"tile":mul(noise((120,108,86),7),(x%64<2)|(y%64<2)),
"cloth":mul(mul(noise((140,60,52),6),(x//16)%2==0),(y//16)%2==0),
"leaf":mul(noise((48,74,36),24),R.random((N,N))<.3),
"bark":mul(noise((70,52,36)),(x+R.integers(0,4,(N,N)))%14<4),
"roof":mul(noise((112,50,40),10),(y%20<3)|(x%18<2)),
"metal":noise((92,96,94),10),"dirt":noise((74,62,44),22),"road":noise((55,55,58),14),
"paper":mul(noise((206,194,158),6),(y%14<2)&(x>14)&(x<112)),
"white":noise((200,198,190),8),"black":noise((18,16,16),5)}
png={}
for k,v in T.items():
    b=io.BytesIO(); Image.fromarray(np.clip(v,0,255).astype(np.uint8)).save(b,"PNG")
    png[k]=b.getvalue(); open(f"assets/textures/{k}.png","wb").write(png[k])
def box(t,c,s):
    out=[]
    for ax in range(3):
        for sg in (-1,1):
            n=[0,0,0]; n[ax]=sg; u=(ax+1)%3; v=(ax+2)%3
            q=[]
            for a,b in ((-1,-1),(1,-1),(1,1),(-1,1)):
                p=[0,0,0]; p[ax]=sg; p[u]=a; p[v]=b
                q.append(([c[i]+p[i]*s[i]/2 for i in range(3)],n,[(a+1)*s[u]/2,(b+1)*s[v]/2]))
            if sg<0: q.reverse()
            out.append((t,q))
    return out
def cyl(t,base,r,h,r2=None,seg=14):
    r2=r if r2 is None else r2; out=[]; bx,by,bz=base
    for i in range(seg):
        a,b=[2*math.pi*j/seg for j in (i,i+1)]
        P=lambda an,rr,yy,uu,vv:([bx+rr*math.cos(an),by+yy,bz+rr*math.sin(an)],[math.cos(an),0,math.sin(an)],[uu,vv])
        out.append((t,[P(a,r,0,i/4,0),P(a,r2,h,i/4,h),P(b,r2,h,(i+1)/4,h),P(b,r,0,(i+1)/4,0)]))
        out.append((t,[([bx,by+h,bz],[0,1,0],[0,0]),P(b,r2,h,1,0),P(a,r2,h,0,1),([bx,by+h,bz],[0,1,0],[0,0])]))
    return out
def glb(name,faces):
    blob=bytearray(); views=[]; acc=[]; prims=[]; mats=[]; imgs=[]
    def view(d):
        while len(blob)%4: blob.append(0)
        views.append({"buffer":0,"byteOffset":len(blob),"byteLength":len(d)}); blob.extend(d); return len(views)-1
    def add(a,typ,ct):
        d={"bufferView":view(a.tobytes()),"componentType":ct,"count":len(a),"type":typ}
        if typ=="VEC3": d["min"]=a.min(0).tolist(); d["max"]=a.max(0).tolist()
        acc.append(d); return len(acc)-1
    for t in dict.fromkeys(f[0] for f in faces):
        qs=[q for k,q in faces if k==t]
        P,Nn,U=[np.array([v[i] for q in qs for v in q],np.float32) for i in range(3)]
        I=np.array([4*i+j for i in range(len(qs)) for j in (0,1,2,0,2,3)],np.uint32)
        imgs.append({"bufferView":view(png[t]),"mimeType":"image/png","name":t})
        mats.append({"name":t,"doubleSided":True,"pbrMetallicRoughness":{"baseColorTexture":{"index":len(imgs)-1},"metallicFactor":0,"roughnessFactor":.9}})
        prims.append({"attributes":{"POSITION":add(P,"VEC3",5126),"NORMAL":add(Nn,"VEC3",5126),"TEXCOORD_0":add(U,"VEC2",5126)},"indices":add(I,"SCALAR",5125),"material":len(mats)-1})
    while len(blob)%4: blob.append(0)
    j=json.dumps({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0,"name":name}],"meshes":[{"primitives":prims}],"materials":mats,"textures":[{"source":i} for i in range(len(imgs))],"images":imgs,"accessors":acc,"bufferViews":views,"buffers":[{"byteLength":len(blob)}]}).encode()
    j+=b" "*(-len(j)%4)
    open(f"assets/models/{name}.glb","wb").write(struct.pack("<III",0x46546C67,2,28+len(j)+len(blob))+struct.pack("<II",len(j),0x4E4F534A)+j+struct.pack("<II",len(blob),0x004E4942)+blob)
def legs(w,d,h,t="wood"): return sum([box(t,(a*w,h/2,b*d),(.07,h,.07)) for a in(-1,1) for b in(-1,1)],[])
glb("bed",legs(.5,.9,.3)+box("wood",(0,.33,0),(1.1,.1,1.9))+box("cloth",(0,.46,.15),(1.05,.18,1.5))+box("white",(0,.48,-.7),(.6,.16,.35))+box("wood",(0,.65,-.97),(1.1,.7,.06)))
glb("wardrobe",box("wood",(0,.9,0),(1.1,1.8,.5))+box("black",(0,.9,.255),(.02,1.6,.01))+cyl("metal",(-.08,.9,.27),.025,.12)+cyl("metal",(.08,.9,.27),.025,.12)+box("wood",(0,1.83,0),(1.2,.07,.56)))
glb("table",legs(.45,.25,.72)+box("wood",(0,.75,0),(1.05,.06,.62)))
glb("fan",cyl("metal",(0,0,0),.25,.05)+cyl("metal",(0,0,0),.025,1.1)+cyl("white",(0,1.05,0),.1,.18))
glb("blades",sum([box("white",(math.cos(a)*.15,math.sin(a)*.15,0),(.17,.17,.02)) for a in(1.57,3.66,5.76)],[])+cyl("metal",(0,-.04,0),.05,.08))
glb("door",box("wood",(0,1,0),(1.2,2,.08))+box("black",(0,1.4,.045),(.8,.6,.01))+cyl("metal",(.45,.95,.07),.04,.06))
glb("diary",box("cloth",(0,.02,0),(.24,.04,.32))+box("paper",(0,.043,0),(.21,.008,.29)))
glb("altar",box("wood",(0,.5,0),(1,1,.45))+box("wood",(0,1.3,-.18),(.45,.55,.05))+box("paper",(0,1.3,-.15),(.34,.44,.01))+cyl("metal",(0,1,.08),.1,.12)+sum([cyl("cloth",(i*.03,1.12,.08),.006,.25) for i in(-1,0,1)],[])+cyl("white",(-.35,1,.05),.035,.22)+cyl("white",(.35,1,.05),.035,.22))
glb("well",sum([box("brick",(math.cos(i*.524)*.7,.35,math.sin(i*.524)*.7),(.35,.7,.35)) for i in range(12)],[])+cyl("black",(0,0,0),.55,.1)+box("wood",(-.85,.9,0),(.1,1.8,.1))+box("wood",(.85,.9,0),(.1,1.8,.1))+box("wood",(0,1.8,0),(1.9,.1,.1)))
glb("tree",cyl("bark",(0,0,0),.25,2.2,.14)+cyl("leaf",(0,1.7,0),1.5,1.1,.9)+cyl("leaf",(0,2.8,0),1.1,1.1,.2))
glb("house",box("plaster",(0,1.5,0),(5,3,3))+cyl("roof",(0,3,0),3.6,1.4,.1,4)+box("wood",(0,1,1.51),(1,2,.04))+box("black",(-1.6,1.6,1.51),(.8,.7,.03))+box("black",(1.6,1.6,1.51),(.8,.7,.03)))
glb("motorbike",sum([cyl("black",(a,0,0),.04,.6,.04) for a in(-.6,.6)],[])+box("black",(-.6,.3,0),(.55,.55,.1))+box("black",(.6,.3,0),(.55,.55,.1))+box("cloth",(0,.6,0),(1.1,.3,.25))+box("black",(-.2,.8,0),(.6,.1,.22))+box("metal",(.6,.85,0),(.06,.5,.5)))
glb("shrine",box("brick",(0,.6,0),(1,1.2,.8))+box("black",(0,.95,.41),(.5,.4,.02))+cyl("roof",(0,1.2,0),.95,.55,.05,4)+cyl("metal",(0,.65,.55),.12,.14))
glb("ghost",cyl("white",(0,0,0),.35,1.35,.14)+cyl("white",(0,1.35,0),.15,.3,.12)+cyl("black",(0,1.45,-.04),.19,.25,.05)+box("black",(0,1.15,-.17),(.34,.8,.05)))
glb("lamppost",cyl("metal",(0,0,0),.07,3.2,.05)+box("white",(0,3.25,0),(.35,.15,.25)))
