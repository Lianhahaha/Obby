"""Grows the eight trees: wood as round tubes with bark that runs along them, and where the clouds of leaves hang."""
import numpy as np, json
U=lambda v:np.asarray(v,float)/max(1e-9,np.linalg.norm(v))
def out(a,r,y=0): return np.array([np.cos(a)*r,y,np.sin(a)*r])
class Mesh:
    def __init__(s): s.v=[];s.n=[];s.t=[];s.f=[]
    def grid(s,P,N,T):
        "rows x cols points to triangles"
        R,C=P.shape[:2]; b=len(s.v); s.v+=P.reshape(-1,3).tolist(); s.n+=N.reshape(-1,3).tolist(); s.t+=T.reshape(-1,2).tolist()
        for i in range(R-1):
            for j in range(C-1):
                a=b+i*C+j; s.f+=[[a,a+C,a+1],[a+1,a+C,a+C+1]]
def smooth(pts,rad,steps,round_=.3):
    "a line with its corners only just rounded, so that the elbows stay"
    pts=[np.asarray(p,float) for p in pts]; P=[pts[0]];R=[rad[0]]
    for i in range(1,len(pts)-1):
        a,b,c=pts[i-1],pts[i],pts[i+1]; k=round_*min(np.linalg.norm(b-a),np.linalg.norm(c-b))
        p,q=b+U(a-b)*k,b+U(c-b)*k
        for t in np.linspace(0,1,4): P.append((1-t)**2*p+2*t*(1-t)*b+t*t*q); R.append(rad[i]+(rad[i-1]-rad[i])*.12*(1-t))
    P.append(pts[-1]);R.append(rad[-1]); P=np.array(P);R=np.array(R)
    d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]; n=max(3,int(np.ceil(d[-1]/steps)))
    q=np.unique(np.r_[np.linspace(0,d[-1],n+1),d[1:-1]]); q=q[np.r_[True,np.diff(q)>steps*.22]]; q[-1]=d[-1]
    return np.stack([np.interp(q,d,P[:,k]) for k in range(3)],1),np.interp(q,d,R),q
def tube(m,pts,rad,sides,steps,rng,flare=0,toes=5,per=4.6):
    P,R,q=smooth(pts,rad,steps); n=len(P); tan=np.gradient(P,q,axis=0); tan/=np.linalg.norm(tan,axis=1)[:,None]
    x=U(np.cross(tan[0],[0.13,.2,1])); ang=np.linspace(0,2*np.pi,sides+1); V=np.zeros((n,sides+1,3)); ph=rng.uniform(0,6.28,4)
    for i in range(n):
        x=U(x-tan[i]*x.dot(tan[i])); z=np.cross(tan[i],x)
        r=R[i]*(1+.055*np.sin(3*ang+ph[0]+q[i]*.13)+.04*np.sin(5*ang+ph[1]-q[i]*.09)+.035*np.sin(q[i]*.9+ph[2]))
        if flare: r=r*(1+flare*np.exp(-max(0,P[i,1]+.3)/1.05)*(.2+.8*(.5+.5*np.cos(toes*ang+ph[3]))**1.5))
        V[i]=P[i]+np.outer(np.cos(ang)*r,x)+np.outer(np.sin(ang)*r,z)
    V[:,-1]=V[:,0]
    dv=np.gradient(V,axis=0); W=np.concatenate([V[:,-2:-1],V,V[:,1:2]],1); du=(W[:,2:]-W[:,:-2])
    N=np.cross(dv,du); N/=np.maximum(1e-9,np.linalg.norm(N,axis=2))[...,None]
    C=V-P[:,None]; s=np.sign((N*C).sum(2).sum()) ; N*=s
    k=max(1,round(2*np.pi*rad[0]/per)); rate=k/(2*np.pi*np.maximum(.35,np.median(rad)*1.05)); rate=min(rate,1/per*1.9)
    T=np.stack([np.broadcast_to(ang/(2*np.pi)*k,(n,sides+1))+ph[2],np.broadcast_to((-q*rate*.5)[:,None],(n,sides+1))],2)
    if s>0: V,N,T=V[:,::-1],N[:,::-1],T[:,::-1]
    V=V[:,::-1];N=N[:,::-1];T=T[:,::-1]
    m.grid(V,N,T); return P,R,q
def puff(seed,count,flat,long):
    "a cloud of long feathered leaves that spring from its heart, arch over and hang"
    r=np.random.default_rng(seed); m=Mesh()
    for i in range(count):
        y=1-(i+.5)/count*1.5; a=i*2.39996+r.uniform(-.25,.25); w=np.sqrt(max(0,1-y*y)); d=U([np.cos(a)*w,y*.9,np.sin(a)*w])
        L=long*r.uniform(.82,1.18); start=d*np.array([1,flat,1])*(r.uniform(.3,.62) if i%4 else r.uniform(.05,.3))
        side=U(np.cross(d,[0,1,0]) if abs(d[1])<.97 else [1,0,0]); up=U(np.cross(side,d)); tw=r.uniform(-.8,.8); side,up=side*np.cos(tw)+up*np.sin(tw),up*np.cos(tw)-side*np.sin(tw)
        cell=r.integers(0,4); cx,cy=(cell%2)*.5,(cell//2)*.5; W=L*.47; P=np.zeros((4,3,3));T=np.zeros((4,3,2)); sag=r.uniform(.05,.3) if y>.45 else r.uniform(.25,.65)
        for j,t in enumerate((0,.36,.7,1)):
            c=start+d*L*t*(1-.1*t)+np.array([0,-1,0])*L*sag*t*t
            for k,e in enumerate((-1,0,1)): P[j,k]=c+side*W*e-up*W*.24*abs(e); T[j,k]=[cx+.25+e*.245,cy+.495-.485*t]
        face=up if up[1]>0 else -up
        q=P*np.array([1,1/flat,1])+np.array([0,.25,0]); N=q/np.linalg.norm(q,axis=2)[...,None]; N=N*.72+face*.28; N/=np.linalg.norm(N,axis=2)[...,None]
        m.grid(P,N,T)
    return m
# name, trunk line (along, aside, high, thick), boughs: (height, azimuth, reach, rise, where the elbow is, thick), crown wide
K=[
 dict(name='ancient',heights=(28,38),trunk=[(0,0,-2,1.9),(.2,0,10,1.5),(1.3,.3,18,1.15),(1.1,.1,27,.3)],toes=5,seed=3,
  boughs=[(10.5,.3,11,8.5,.5,.85),(12.5,2.5,10,9,.45,.8),(14.5,4.3,10.5,8,.55,.75),(17.5,1.3,7.5,8.5,.5,.6),(18.5,5.5,7.5,8,.5,.55)],wide=11.5),
 dict(name='twofold',heights=(29,39),trunk=[(0,0,-2,2.5),(0,0,8,2.0),(-1.9,.4,15,1.35),(-3.6,.5,25,.3)],toes=6,seed=8,
  boughs=[(8.2,.1,9.5,17,.42,1.3),(12,3.3,11,8,.5,.8),(13.5,1.7,11,9,.5,.75),(15,4.7,11,9,.5,.75),(18.5,2.7,7,7,.5,.5)],wide=12.5),
 dict(name='leaning',heights=(25,34),trunk=[(-2,0,-2,1.75),(-1.2,0,7,1.4),(1.8,.4,15,1.1),(3.2,.2,26,.25)],toes=4,seed=14,
  boughs=[(9.5,3.0,10,10,.45,.8),(12,.2,10,6.5,.55,.7),(14,1.7,8.5,8.5,.5,.6),(16,4.6,9,8,.5,.6)],wide=11),
 dict(name='mast',heights=(36,48),trunk=[(0,0,-2,1.75),(0,0,13,1.35),(.9,-.5,24,.95),(.5,-.2,36,.25)],toes=5,seed=21,
  boughs=[(14,.9,9.5,7.5,.5,.7),(17,3.2,9.5,8,.5,.65),(20,5.2,9,7.5,.5,.6),(23.5,2,7.5,7,.5,.5),(26,4.2,6.5,6.5,.5,.45)],wide=10.5),
 dict(name='broad',heights=(24,31),trunk=[(0,0,-2,2.0),(-.3,.2,8,1.6),(.7,0,13.5,1.1),(.9,0,20,.3)],toes=6,seed=33,
  boughs=[(9,.6,13,6.5,.45,.9),(10,2.4,12.5,7,.5,.85),(11,3.9,13,6.5,.5,.85),(12,5.4,12,7,.5,.75),(14,1.5,7,7,.5,.5)],wide=11.5),
 dict(name='ember',heights=(21,26),trunk=[(-.8,0,-2,1.3),(-.5,0,5.5,1.0),(.8,.2,11,.75),(.5,0,17,.2)],toes=4,seed=41,
  boughs=[(7,.4,7.5,8,.45,.55),(8.5,2.6,7.5,7,.5,.5),(10,4.6,7.5,6.5,.5,.5)],wide=10),
 dict(name='young',heights=(20,28),trunk=[(0,0,-2,1.0),(.1,0,8,.75),(.7,.2,14,.5),(.5,0,21,.15)],toes=3,seed=52,
  boughs=[(9,.8,5.5,6.5,.5,.38),(11,3.1,5.5,6.5,.5,.36),(12.5,5.1,5,6,.5,.34)],wide=8.5),
 dict(name='blossom',heights=(28,34),trunk=[(-.8,0,-2,1.9),(-.4,0,8,1.5),(1,.2,14,1.05),(1.2,0,23,.25)],toes=5,seed=63,
  boughs=[(8.5,2.9,10,11,.45,.95),(10.5,.2,10.5,8,.5,.8),(12.5,1.6,9,9,.5,.65),(13.5,4.6,9.5,9,.5,.65)],wide=12.5),
]
def build(k):
    r=np.random.default_rng(k['seed']); m=Mesh(); clouds=[]; W=k['wide']
    tr=[np.array([p[0],p[2],p[1]]) for p in k['trunk']]; rad=[p[3]*.88 for p in k['trunk']]; W=W*1.34
    P,R,_=tube(m,tr,rad,12,2.0,r,flare=.5,toes=k['toes'])
    def at(y): return np.array([np.interp(y,P[:,1],P[:,c]) for c in range(3)]),np.interp(y,P[:,1],R)
    def cloud(c,w,lvl): clouds.append([*c,w,w*r.uniform(.94,1.08),lvl,r.uniform(0,6.28)])
    top=tr[-1]; cloud(top-np.array([0,.6,0]),W*.95,3); cloud(at(top[1]-W*.5)[0]+out(r.uniform(0,6.28),W*.2),W,2)
    for i,(y,a,reach,rise,el,th) in enumerate(k['boughs']):
        o,w=at(y); d=out(a,1); s=out(a+np.pi/2,1)*(1 if i%2 else -1); th=min(th,w*.72)
        # leaves the stem at about forty-five degrees, one elbow, then more upright: bare and angular, to a point
        elbow=o+d*reach*(el+.12)+np.array([0,rise*(el-.1),0])+s*reach*.1
        tip=o+d*reach+np.array([0,rise,0])-s*reach*.06
        tube(m,[o-np.array([0,th*.5,0]),elbow,tip],[th*1.18,th*.72,.07],8,2.2,r)
        cloud(tip+d*.4,W*r.uniform(.92,1.08),2 if y>k['boughs'][0][0]+3 else 1)
        mid=elbow+(tip-elbow)*.3
        for sgn in(-1,1):                                    # two twigs, each to its own cloud
            b=a+sgn*r.uniform(.75,1.1); L=reach*r.uniform(.42,.58); st=elbow+(tip-elbow)*(.05 if sgn>0 else .34)
            kn=st+out(b,L*.55,L*.28); en=kn+out(b-sgn*.35,L*.45,L*.62)
            tube(m,[st,kn,en],[th*.46,th*.3,.05],6,2.6,r)
            cloud(en,W*r.uniform(.74,.9),1 if sgn>0 else 2)
        if i%2==0: cloud(mid+np.array([0,W*.2,0]),W*.72,1)
    # no leaf lower than twelve studs, on the smallest tree of this kind
    tall=max(c[1]+c[3]*DEEP/2 for c in clouds)
    low=12*tall/k['heights'][0]
    for c in clouds: c[1]=max(c[1],low+c[3]*DEEP/2)
    return m,clouds
DEEP=.74
PUFF=[(5,112,.74,.72),(9,96,.62,.76)]
