"""Grows the eight trees: wood as round tubes with bark that runs along them, and where the plumes of leaves stand."""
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
def plume(seed,count,tall,wide):
    "a tall flame of feathered leaves: they spring from one stem, sweep out and then up, and end in loose points"
    r=np.random.default_rng(seed); m=Mesh(); tops=[(0,0,1.),(.34,r.uniform(0,6),.74),(.42,r.uniform(2,8),.56)]   # three points of different height
    for i in range(count):
        h=((i+.5)/count)**.85; k=tops[(0,0,1,0,2)[i%5]]; stem=np.array([np.cos(k[1])*k[0]*wide*h,tall*k[2]*h*.84,np.sin(k[1])*k[0]*wide*h])
        a=i*2.39996+r.uniform(-.3,.3); full=np.sin(np.pi*min(1,(h**.75*.8+.2)))**.9                                # widest low in the crown, thin on top
        e=np.radians(12+68*h**1.2+r.uniform(-16,16)); d=np.array([np.cos(a)*np.cos(e),np.sin(e),np.sin(a)*np.cos(e)])
        L=wide*(.36+.72*full)*r.uniform(.72,1.15)*(1.42 if i%7==3 else 1); start=stem+d*wide*(r.uniform(.1,.42)*full if i%3 else .02)
        side=U(np.cross(d,[0,1,0])); up=U(np.cross(side,d)); tw=r.uniform(-.9,.9); side,up=side*np.cos(tw)+up*np.sin(tw),up*np.cos(tw)-side*np.sin(tw)
        cell=r.integers(0,4); cx,cy=(cell%2)*.5,(cell//2)*.5; W=L*.43; P=np.zeros((4,3,3));T=np.zeros((4,3,2)); lift=r.uniform(.12,.5) if i%6 else r.uniform(-.35,-.1)
        for j,t in enumerate((0,.36,.7,1)):
            c=start+d*L*t*(1-.08*t)+np.array([0,1,0])*L*lift*t*t
            for q,s in enumerate((-1,0,1)): P[j,q]=c+side*W*s-up*W*.22*abs(s); T[j,q]=[cx+.25+s*.245,cy+.495-.485*t]
        face=up if up[1]>0 else -up; mid=np.array([0,tall*.34,0])
        q=(P-mid)*np.array([1,.55,1])+np.array([0,.1,0]); N=q/np.linalg.norm(q,axis=2)[...,None]; N=N*.78+face*.22; N/=np.linalg.norm(N,axis=2)[...,None]
        m.grid(P,N,T)
    return m
PLUME=[(5,104,2.5,.84),(9,92,2.1,.92)]
# name, trunk line (along, aside, high, thick) with a low fork, and the boughs that sweep up from it: (height, azimuth, reach, top, thick)
# stub: a bare broken bough, seen on old trees. wide: of a plume
K=[
 dict(name='ancient',heights=(31,41),trunk=[(0,0,-2,2.3),(.3,0,4,1.95),(.7,.3,8.5,1.6),(.2,.9,18,.8),(.9,.5,27,.15)],toes=5,seed=3,wide=13,stub=(6.5,1.9,5.5,9),
  boughs=[(5.5,.3,9.5,23,1.05),(7.2,2.5,8.5,27,1.0),(7.8,4.3,9.5,21,.95),(9.5,5.5,6,30,.7)]),
 dict(name='twofold',heights=(33,43),trunk=[(0,0,-2,2.7),(0,0,4.5,2.3),(-2.2,.4,11,1.5),(-3.2,.9,20,.8),(-2.6,.4,30,.15)],toes=6,seed=8,wide=13.6,stub=None,
  boughs=[(4.8,.1,7.5,29,1.5),(7.5,3.4,9.5,20,.95),(8.5,1.7,9,23,.9),(9,4.8,9,25,.85)]),
 dict(name='leaning',heights=(28,37),trunk=[(-2.2,0,-2,1.95),(-1,0,4.5,1.6),(1.6,.5,9.5,1.2),(2.4,.4,18,.65),(1.2,0,26,.12)],toes=4,seed=14,wide=12.4,stub=None,
  boughs=[(5.2,3.0,8.5,22,.95),(7.5,.3,8.5,19,.8),(8,1.8,7.5,25,.75),(9.5,4.7,8,21,.7)]),
 dict(name='mast',heights=(37,48),trunk=[(0,0,-2,2.0),(0,0,6,1.7),(.8,-.4,12,1.35),(.1,.3,23,.75),(.9,0,34,.15)],toes=5,seed=21,wide=12.6,stub=(8.5,5.9,4.5,8),
  boughs=[(8,.9,8,27,.85),(9,3.2,8.5,24,.85),(11,5.1,7,31,.75),(13.5,2,5.5,33,.55)]),
 dict(name='broad',heights=(27,35),trunk=[(0,0,-2,2.5),(-.3,.2,3.5,2.1),(.3,0,7,1.7),(-.6,.5,14,.8),(.2,0,22,.15)],toes=6,seed=33,wide=13.4,stub=None,
  boughs=[(4.2,.6,11.5,18,1.1),(5.5,2.3,10.5,21,1.05),(5.8,3.8,11.5,17,1.05),(6.5,5.3,10,20,.95)]),
 dict(name='ember',heights=(23,29),trunk=[(-.8,0,-2,1.4),(-.4,0,3.5,1.1),(.5,.2,7.5,.8),(0,0,18,.12)],toes=4,seed=41,wide=10.6,stub=None,
  boughs=[(4.2,.4,6.5,16,.65),(5.5,2.6,6,18.5,.6),(6.5,4.6,6.5,15,.55)]),
 dict(name='young',heights=(21,29),trunk=[(0,0,-2,1.0),(.1,0,4.5,.8),(.6,.2,9,.55),(.2,0,18,.1)],toes=3,seed=52,wide=9.4,stub=None,
  boughs=[(5,.8,4.2,14.5,.42),(6.5,3.1,4,17,.4),(7.5,5.1,4,13.5,.36)]),
 dict(name='blossom',heights=(29,35),trunk=[(-.8,0,-2,2.0),(-.4,0,4,1.65),(.8,.2,8,1.25),(.3,.4,15,.7),(.8,0,23,.15)],toes=5,seed=63,wide=13.4,stub=None,
  boughs=[(5,2.9,9,21,1.0),(6.5,.2,9,18.5,.9),(7.5,1.6,8,22,.8),(8,4.6,8.5,19.5,.8)]),
]
half=lambda c:(np.cos(c[7])*c[4]+np.sin(c[7])*c[3])/2      # how far a leaning plume reaches up and down
def build(k):
    "the wood, and the plumes: x, y, z of the middle, width, height, storey, turn, how far it leans and which way"
    r=np.random.default_rng(k['seed']); m=Mesh(); plumes=[]; W=k['wide']*1.24 # a few long leaves reach past the rest
    tr=[np.array([p[0],p[2],p[1]]) for p in k['trunk']]; rad=[p[3]*.9 for p in k['trunk']]
    P,R,_=tube(m,tr,rad,12,1.7,r,flare=.6,toes=k['toes'])
    def at(y): return np.array([np.interp(y,P[:,1],P[:,c]) for c in range(3)]),np.interp(y,P[:,1],R)
    def hang(foot,w,tall,lvl,lean,a):
        "foot: where its stem grows out of the wood"
        ax=np.array([np.cos(a)*np.sin(lean),np.cos(lean),np.sin(a)*np.sin(lean)]); plumes.append([*(foot+ax*w*tall*.36),w,w*tall*r.uniform(.94,1.08),lvl,r.uniform(0,6.28),lean,a])
    H=tr[-1][1]
    hang(at(H*.62)[0],W*.96,2.1,3,r.uniform(0,.08),r.uniform(0,6.28)); hang(at(H*.45)[0],W*1.1,1.5,1,.2,r.uniform(0,6.28))
    for i,(y,a,reach,top,th) in enumerate(k['boughs']):
        o,w=at(y); d=out(a,1); s=out(a+np.pi/2,1)*(1 if i%2 else -1); th=min(th,w*.8); up=top-y; j=lambda v:s*reach*r.uniform(-v,v)
        # out at a slant, round one elbow, then up in a long loose curve
        line=[o-np.array([0,th*.4,0]),o+d*reach*.5+np.array([0,up*.2,0])+j(.1),o+d*reach*.82+np.array([0,up*.48,0])+s*reach*.16,o+d*reach*.9+np.array([0,up*.76,0])-s*reach*.06,o+d*reach+np.array([0,up,0])+j(.16)]
        tube(m,line,[th*1.15,th*.86,th*.58,th*.33,.06],8,2.0,r)
        B=lambda t:line[int(t)]*(1-t%1)+line[min(4,int(t)+1)]*(t%1)
        hang(B(2.5),W*r.uniform(.8,1.0),r.uniform(1.5,2.15),3 if top>H*.85 else 2,r.uniform(.05,.2),a)
        hang(B(1.8)+d*.3,W*r.uniform(.84,1),r.uniform(1.15,1.45),1,r.uniform(.45,.75),a+r.uniform(-.25,.25))
        for sgn in(-1,1):                                    # two lesser limbs that turn up as well
            t0=1.25 if sgn>0 else 2.1; st=B(t0); b=a+sgn*r.uniform(.8,1.2); L=reach*r.uniform(.42,.6); hi=up*r.uniform(.3,.46)
            en=st+out(b,L,hi); tube(m,[st,st+out(b,L*.6,hi*.28),st+out(b+.2*sgn,L*.92,hi*.62),en],[th*.5,th*.36,th*.22,.05],6,2.4,r)
            hang(st+out(b,L*.72,hi*.3),W*r.uniform(.62,.86),r.uniform(1.25,2),1 if sgn>0 else 2,r.uniform(.25,.6),b)
    if k['stub']:
        y,a,L,hi=k['stub']; o,w=at(y); tube(m,[o,o+out(a,L*.6,hi*.35),o+out(a+.15,L*.72,hi*.7),o+out(a,L,hi)],[w*.62,w*.5,w*.3,.04],8,1.8,r)
    # no leaf lower than nine and a half studs, on the smallest tree of this kind
    tall=max(c[1]+half(c) for c in plumes); low=9.5*tall/k['heights'][0]
    for c in plumes:
        miss=low+r.uniform(0,1.4)-(c[1]-half(c))
        if miss>0:                                           # a shorter plume first, and only then a higher one
            cut=min(miss,max(0,c[4]-c[3]*.95)); c[4]-=cut; c[1]+=cut/2; c[1]+=max(0,low-(c[1]-half(c)))
    return m,plumes
