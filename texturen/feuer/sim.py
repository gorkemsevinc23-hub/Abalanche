import numpy as np, sys
from scipy.ndimage import map_coordinates as mc, gaussian_filter as gf, zoom
from scipy.fft import dstn,idstn
from PIL import Image
rng=np.random.default_rng(int(sys.argv[2]) if len(sys.argv)>2 else 3)
N=256
yy,xx=np.mgrid[0:N,0:N].astype(np.float32)   # y=0 unten
k=np.arange(1,N+1)*np.pi/(N+1)
lam=(2*np.cos(k)[:,None]-2)+(2*np.cos(k)[None,:]-2)
def proj(u,v):
    d=(np.roll(u,-1,1)-np.roll(u,1,1)+np.roll(v,-1,0)-np.roll(v,1,0))/2
    p=idstn(dstn(d,type=1)/lam,type=1)
    u=u-(np.roll(p,-1,1)-np.roll(p,1,1))/2; v=v-(np.roll(p,-1,0)-np.roll(p,1,0))/2
    return u,v
def adv(f,u,v,dt): return mc(f,[yy-dt*v,xx-dt*u],order=1,mode='constant')
def vort(u,v,e):
    w=(np.roll(v,-1,1)-np.roll(v,1,1)-np.roll(u,-1,0)+np.roll(u,1,0))/2
    a=np.abs(w); gy,gx=np.gradient(a); m=np.hypot(gx,gy)+1e-4
    return e*(gy/m)*w,-e*(gx/m)*w
def noise(s): 
    n=gf(rng.standard_normal((N,N)),s,mode='wrap'); return (n/n.std()).astype(np.float32)
def feuer():
    u=np.zeros((N,N),np.float32);v=u.copy();T=u.copy();fr=[]
    amp=None
    n1=[noise(9) for _ in range(6)]
    bett=np.exp(-((xx-N/2)/(N*.30))**6)*np.exp(-((yy-10)/8)**2)
    for s in range(560):
        a=s*.35; n=n1[0][(yy.astype(int)+int(a*3))%N,(xx.astype(int)+s//3)%N]
        src=bett*np.clip(.75+.55*n,0,1.4)
        T=np.maximum(T,src)
        cool=.010+.016*(yy/N)+.010*np.abs((xx-N/2)/(N/2))**2
        T=np.clip(T-cool*(.35+T**1.2)*.9,0,None)
        v+=T*.55; fx,fy=vort(u,v,.34); u+=fx; v+=fy
        # Turbulenz und Sog nach innen
        u+=.10*n1[1][(yy.astype(int)-s*2)%N,xx.astype(int)]*T; u-=.02*(xx-N/2)/(N/2)*(yy/N)*3
        u*=.992;v*=.985
        u,v=proj(u,v)
        rand=np.clip(np.minimum(xx,N-1-xx)/16,0,1); u*=rand
        u,v,T=adv(u,u,v,1),adv(v,u,v,1),adv(T,u,v,1)
        if s>=160 and s%4==0: fr.append(T.copy())
    return fr
def farbe(T):
    t=np.clip(gf(T,1.1),0,1.1)
    a=np.clip((t-.05)/.34,0,1)**1.15
    st=np.array([0,.14,.3,.5,.72,1.0]); 
    R=np.interp(t,st,[.30,.62,.93,1,1,1]);G=np.interp(t,st,[.03,.09,.27,.52,.78,.95]);B=np.interp(t,st,[.01,.015,.03,.08,.28,.66])
    rx=np.clip(np.minimum(xx,N-1-xx)/14,0,1)*np.clip((N-1-yy)/26,0,1)*np.clip(yy/7,0,1)
    return np.dstack([R,G,B,a*rx])[::-1]
def rauch():
    fr=[]; M=34
    w=rng.uniform(0,2*np.pi,M); r0=np.sqrt(rng.uniform(0,1,M)); R=rng.uniform(.10,.19,M); z=rng.uniform(-1,1,M); dr=rng.uniform(-.5,.5,M)
    n=[noise(c) for c in (26,12,6,3)]
    for i in range(64):
        u=i/63; g=.42+.58*(1-(1-u)**2)
        hx=xx/N-.5; hy=yy/N-.48
        # Wölbung verwirbelt die Ränder, die Muster wandern nach oben
        def nn(k,sp,ox): return mc(n[k],[(yy-u*sp)%N,(xx+ox+u*sp*.3)%N],order=1,mode='wrap')
        wx=nn(0,40,0)*.020+nn(1,70,31)*.013+nn(2,90,77)*.006; wy=nn(0,40,90)*.020+nn(1,70,120)*.013+nn(2,90,11)*.006
        X,Y=hx+wx*g,hy+wy*g
        H=np.full((N,N),-1.0); A=np.zeros((N,N)); NX=np.zeros((N,N)); NY=np.zeros((N,N))
        for j in range(M):
            th=w[j]+dr[j]*u; cx,cy=np.cos(th)*r0[j]*.25*g,np.sin(th)*r0[j]*.23*g+.02*u
            r=R[j]*(.62+.55*u); d2=((X-cx)**2+(Y-cy)**2)/r**2
            zz=np.sqrt(np.clip(1-d2,0,None))*r+z[j]*.07*g; m=(d2<1)
            A=1-(1-A)*(1-np.clip(1-d2,0,1)**.8*.85)
            q=m&(zz>H); H=np.where(q,zz,H); NX=np.where(q,(X-cx)/r,NX); NY=np.where(q,(Y-cy)/r,NY)
        NX,NY=gf(NX,4),gf(NY,4)
        det=nn(2,90,11)*.08+nn(3,110,50)*.05
        g_=np.clip(.52+.24*NY-.09*NX+det*.8-.18*(A*(1-np.clip((Y+.28)/.5,0,1))),.08,1)
        zer=np.clip((A-(.04+.62*max(0,u-.35)/.65*(.55+.28*nn(1,70,31)+.2*nn(2,90,7)))-.10*nn(1,70,31)-.07*nn(2,90,7))/.95,0,1)**1.25
        fr.append((g_,zer*np.clip(A*5,0,1)*(1-.25*u)*min(1,.35+u*6)))
    return fr
def rfarbe(D,i):
    g,a=D; a=a*np.clip(np.minimum(np.minimum(xx,N-1-xx),np.minimum(yy,N-1-yy))/12,0,1)
    return np.dstack([g,g,g,a])[::-1]
def blatt(fr,name):
    o=np.zeros((1024,1024,4))
    for i,f in enumerate(fr[:64]):
        c=f.copy(); c[...,:3]*=c[...,3:]; c=c.reshape(128,2,128,2,4).mean((1,3)); al=np.maximum(c[...,3:],1e-4)
        c[...,:3]/=al
        y,x=divmod(i,8);o[y*128:y*128+128,x*128:x*128+128]=c
    im=Image.fromarray((np.clip(o,0,1)*255).astype('uint8'),'RGBA'); im.save(name+'.png')
    bg=Image.new('RGBA',im.size,(40,44,56,255));bg.alpha_composite(im);bg.convert('RGB').save(name+'_v.jpg')
if sys.argv[1]=='feuer':
    F=feuer(); n=64;ue=24
    L=[]
    for i in range(64):
        a=F[i+ue]
        if i>=64-ue:
            w=(i-(64-ue)+1)/(ue+1); b=F[i-(64-ue)]; h=.35+.65*yy/N
            a=np.maximum(a-1.15*w*h*1.3*(w>.0),b-1.15*(1-w)*h*1.3); a=np.clip(a,0,None)
        L.append(farbe(a))
    blatt(L,'feuer')
else: blatt([rfarbe(d,i) for i,d in enumerate(rauch())],'rauch')
