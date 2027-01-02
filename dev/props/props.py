"""The fountain and planters of the square and the cloth and ropes of the hammocks, as meshes of our own."""
import sys, pathlib, numpy as np
sys.path.insert(0, str(pathlib.Path(__file__).parent.parent/'trees'))
from tree import Mesh, tube, U
def normals(V):
    dv=np.gradient(V,axis=0); W=np.concatenate([V[:,-2:-1],V,V[:,1:2]],1); n=np.cross(dv,W[:,2:]-W[:,:-2]); return n/np.maximum(1e-9,np.linalg.norm(n,axis=2))[...,None]
def soft(p,n):
    "a profile with its corners rounded a little"
    p=np.array(p,float); o=[p[0]]
    for i in range(1,len(p)-1):
        a,b,c=p[i-1],p[i],p[i+1]; k=min(n,.45*np.linalg.norm(b-a),.45*np.linalg.norm(c-b)); q,r=b+(a-b)/np.linalg.norm(a-b)*k,b+(c-b)/np.linalg.norm(c-b)*k
        o+=[q,.25*q+.5*b+.25*r,r]
    return np.array(o+[p[-1]])
def lathe(m,profile,sides,round_=.05,flute=None):
    "profile from the bottom outside over the rim to the inside; flute(height, angle) bends the radius"
    P=soft(profile,round_); ang=np.linspace(0,2*np.pi,sides+1); r=P[:,0][:,None]*np.ones(sides+1)
    if flute: r=r*np.array([[flute(y,a) for a in ang] for y in P[:,1]])
    V=np.stack([r*np.cos(ang),np.broadcast_to(P[:,1][:,None],r.shape),r*np.sin(ang)],2); N=normals(V)
    d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]; T=np.stack([np.broadcast_to(ang/6.283*4,r.shape),np.broadcast_to(d[:,None]/3,r.shape)],2)
    # first along the profile, then round: the side of a wall that is walked upward on the outside looks out
    f=np.cross(V[1:,:-1]-V[:-1,:-1],V[:-1,1:]-V[:-1,:-1]); 
    s=np.sign((f*N[:-1,:-1]).sum())
    if s<0: V,N,T=V[:,::-1],N[:,::-1],T[:,::-1]
    m.grid(V,N,T)
def outward(m,i0,centre_is_solid=True): pass
def fountain():
    m=Mesh()
    lathe(m,[(6.75,0),(6.75,.42),(6.45,.55),(6.25,.8),(6.2,1.45),(6.42,1.66),(6.72,1.78),(6.72,2.04),(6.6,2.12),(5.72,2.12),(5.6,2.02),(5.55,.4),(5.3,.3)],36)
    g=lambda lo,hi,n,d:(lambda y,a:1+(d*np.cos(n*a)*np.sin(np.pi*np.clip((y-lo)/(hi-lo),0,1))))
    lathe(m,[(1.9,.25),(1.9,1.0),(1.55,1.2),(1.1,1.5),(.72,1.95),(.62,2.5),(.8,3.05),(1.0,3.25),(.7,3.5),(.9,3.72),(1.7,3.95),(2.6,4.35),(3.05,4.72),(3.22,4.8),(3.22,4.95),(3.05,4.98),(2.7,4.72),(1.6,4.4),(.3,4.36)],32,.05,g(3.72,4.78,16,.035))
    lathe(m,[(.62,4.3),(.62,4.85),(.42,5.1),(.33,5.6),(.45,6.0),(.58,6.12),(.4,6.28),(.6,6.42),(1.15,6.62),(1.6,6.95),(1.72,7.02),(1.72,7.12),(1.6,7.14),(1.3,6.95),(.2,6.84)],24,.04,g(6.42,7.0,12,.04))
    lathe(m,[(.34,6.8),(.34,7.15),(.2,7.3),(.17,7.5),(.3,7.62),(.2,7.74),(.36,7.95),(.42,8.2),(.32,8.5),(.14,8.8),(.02,9.0)],16,.03)
    return m
def planter():
    m=Mesh()
    lathe(m,[(1.25,0),(1.25,.24),(1.05,.36),(.98,.5),(1.15,.66),(1.6,.95),(1.9,1.4),(1.98,1.85),(2.14,1.98),(2.14,2.16),(2.04,2.22),(1.84,2.22),(1.76,2.1),(1.7,1.9),(.1,1.88)],32,.05)
    return m
HALF,RING=3.9,5.2        # half the length of the cloth; where the ropes meet, 3.1 above its lowest point
def cloth_y(x,z):
    u=x/HALF; w=1.55*(1-.62*abs(u)**2.6); return 1.62*abs(u)**2.1+.34*(z/w)**2*(1+.5*u*u)+.045*np.sin(9*z/w+2*x)*abs(u)**2
def cloth(stripes):
    "stripes: which of the seven long stripes this piece holds"
    m=Mesh(); X=np.linspace(-HALF,HALF,23)
    for s in stripes:
        Z=np.linspace(-1+s*2/7,-1+(s+1)*2/7,3); V=np.array([[[x,cloth_y(x,z*1.55*(1-.62*abs(x/HALF)**2.6)),z*1.55*(1-.62*abs(x/HALF)**2.6)] for z in Z] for x in X])
        n=np.cross(np.gradient(V,axis=1),np.gradient(V,axis=0)); n/=np.linalg.norm(n,axis=2)[...,None]; n*=np.sign(n[...,1:2]); T=np.stack([V[...,0]/3,V[...,2]/3],2)
        m.grid(V[:,::-1],n[:,::-1],T[:,::-1])
    return m
def ropes():
    m=Mesh(); r=np.random.default_rng(1)
    for e in(-1,1):
        ring=np.array([e*RING,3.1,0])
        for k in range(8):
            z=(k/7*2-1); w=1.55*(1-.62); a=np.array([e*HALF,cloth_y(e*HALF,z*w*.999),z*w]); mid=(a+ring)/2-np.array([0,.05,0]); tube(m,[a,mid,ring],[.035,.032,.035],4,.9,r)
        tube(m,[ring,ring+np.array([e*.32,.28,0]),ring+np.array([e*.62,.52,0])],[.085,.085,.085],6,.4,r)
    # a seam of cord along both long edges
    for s in(-1,1): tube(m,[np.array([x,cloth_y(x,s*1.55*(1-.62*abs(x/HALF)**2.6))+.02,s*1.55*(1-.62*abs(x/HALF)**2.6)]) for x in np.linspace(-HALF,HALF,23)],[.05]*23,4,.3,r)
    return m
ALL={'Fountain':fountain,'Planter':planter,'HammockA':lambda:cloth([0,2,4,6]),'HammockB':lambda:cloth([1,3,5]),'HammockRopes':ropes}
if __name__=='__main__':
    for k,f in ALL.items():
        m=f(); V,N,F=np.array(m.v),np.array(m.n),np.array(m.f); q=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); d=(q*N[F].mean(1)).sum(1)
        print(k,len(V),len(F),'wrong way',int((d<0).sum()),'flat',int((np.linalg.norm(q,axis=1)<1e-7).sum()),np.ptp(V,axis=0).round(2),V.min(0).round(2))
