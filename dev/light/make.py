"""make.py: light versions of the heavy plants in raw/. Flowers are simplified and carry their colours in their corners;
leaf clouds keep their picture, but have fewer and larger cards. Gives P,N,(T or C),F per name."""
import json,pathlib
import numpy as np
H=pathlib.Path(__file__).parent
WANT={'Lavender':2200,'Cosmos':1300,'BluePoppy':1000,'Iris':1100,'Hydrangea':1100}
def raw(n):
    d=json.loads((H/'raw'/f'{n}.json').read_text()); a=np.array(d['rows']); a[:,:3]/=10; return a
def weld(P,tol=1e-3):
    q=np.round(P/tol).astype(int); u,i,inv=np.unique(q,axis=0,return_index=True,return_inverse=True); return P[i],inv.ravel()
def bloom(name,want):
    if name!='Lavender': return shrink(raw(name),want)
    # its thin brown stems would be the first to go: they stay as they are, and only the rest is simplified
    a=raw(name); c=a[:,6:9].reshape(-1,3,3).mean(1); y=a[:,1].reshape(-1,3).mean(1); lo,hi=a[:,1].min(),a[:,1].max(); stem=(c[:,0]>c[:,1]*1.12)&(c[:,1]>c[:,2]*1.05)&(y>lo+.2*(hi-lo)); k=np.repeat(stem,3)
    P,N,C,F=shrink(a[~k],want-int(stem.sum())); b=a[k]; print('stems',stem.sum()); return np.vstack([P,b[:,:3]]),np.vstack([N,b[:,3:6]]),np.vstack([C,b[:,6:9]]),np.arange(len(P)+len(b)).reshape(-1,3)
def shrink(a,want):
    import fast_simplification as fs
    from scipy.spatial import cKDTree
    P,inv=weld(a[:,:3]); F=inv.reshape(-1,3)
    F=F[(F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2])]
    for agg in np.arange(2.5,9,.25): # as gently as will still reach the wanted number
        V,G=fs.simplify(P.astype(np.float64),F.astype(np.int64),target_reduction=max(0.01,1-want/len(F)),agg=float(agg))
        if len(G)<want*1.12: break
    # every face gets its own colour corners from the old face nearest to it, so a petal never bleeds into a stem
    old=a.reshape(-1,3,9); mid=old[:,:,:3].mean(1); fn=np.cross(old[:,1,:3]-old[:,0,:3],old[:,2,:3]-old[:,0,:3]); fn/=np.linalg.norm(fn,axis=1)[:,None]+1e-9
    t=V[G]; n=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]); area=np.linalg.norm(n,axis=1); keep=area>1e-7; G,t,n=G[keep],t[keep],n[keep]; n/=np.linalg.norm(n,axis=1)[:,None]
    size=np.ptp(P,axis=0).max(); tree=cKDTree(np.hstack([a[:,:3],np.repeat(fn,3,0)*size*.02]))
    out=[]; 
    c=t.reshape(-1,3)*.8+np.repeat(t.mean(1),3,0)*.2; _,j=tree.query(np.hstack([c,np.repeat(n,3,0)*size*.02]),k=6)
    col=a[j,6:9].mean(1); nn=a[j,3:6].mean(1)
    flip=(nn*np.repeat(n,3,0)).sum(1)<0; nn[flip]=np.repeat(n,3,0)[flip]; nn/=np.linalg.norm(nn,axis=1)[:,None]+1e-9
    return t.reshape(-1,3),nn,col,np.arange(len(t)*3).reshape(-1,3)
def parts(a):
    P,inv=weld(a[:,:3]); F=inv.reshape(-1,3); from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    e=np.vstack([F[:,[0,1]],F[:,[1,2]]]); k,l=connected_components(coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),shape=(len(P),)*2)); return k,l[F[:,0]]
def thin(t,want):
    import fast_simplification as fs
    from scipy.spatial import cKDTree
    if len(t)<=want: return t.copy()
    a=t.reshape(-1,8); P,inv=weld(a[:,:3]); F=inv.reshape(-1,3); best=t
    for agg in (3,4,5,6,7,8,9):
        V,G=fs.simplify(P.astype(np.float64),F.astype(np.int64),target_reduction=1-want/len(F),agg=float(agg)); best=(V,G)
        if len(G)<=want*1.3: break
    _,j=cKDTree(a[:,:3]).query(best[0]); b=a[j][best[1]]; area=np.linalg.norm(np.cross(b[:,1,:3]-b[:,0,:3],b[:,2,:3]-b[:,0,:3]),axis=1); return b[area>1e-6]
def cards(name,share,grow):
    a=raw(name); k,l=parts(a); T=a.reshape(-1,3,8); rng=np.random.default_rng(5)
    mid=np.array([T[l==i,:,:3].reshape(-1,3).mean(0) for i in range(k)]); 
    # keep cards spread evenly: take them one by one, each the farthest from those taken
    left=max(1,round(k*share)); take=[int(np.argmax(np.linalg.norm(mid-mid.mean(0),axis=1)))]; d=np.linalg.norm(mid-mid[take[0]],axis=1)
    while len(take)<left: i=int(np.argmax(d*rng.uniform(.75,1,len(d)))); take.append(i); d=np.minimum(d,np.linalg.norm(mid-mid[i],axis=1))
    lo,hi=a[:,:3].min(0),a[:,:3].max(0); out=[]
    for i in take:
        t=thin(T[l==i],10); p=t[:,:,:3]; p=mid[i]+(p-mid[i])*grow; over=np.maximum(0,p.reshape(-1,3).max(0)-hi)-np.maximum(0,lo-p.reshape(-1,3).min(0)); t[:,:,:3]=p-over; out.append(t)
    b=np.concatenate(out).reshape(-1,8); return b[:,:3],b[:,3:6],b[:,6:8],np.arange(len(b)).reshape(-1,3)
CARDS={'BeechSlim':(.5,1.4),'Broadleaf':(.42,1.5)}
BLOOMS=['Cosmos','Bellflower','BluePoppy','Lavender','Delphinium','Tulip','Rose','Iris','Lily','Hydrangea']
def light(n): return cards(n,*CARDS[n]) if n in CARDS else bloom(n,WANT.get(n,850))
