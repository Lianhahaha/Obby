from view import *
for p in PLUME:
    V,N,T,F=arr(plume(*p)); print('plume',len(V),len(F),np.ptp(V,axis=0).round(2),'nan',int(np.isnan(N).sum()))
for k in K:
    m,c=build(k); V,N,T,F=arr(m); f=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); a=np.linalg.norm(f,axis=1); d=(f*N[F].mean(1)).sum(1); tall=max(x[1]+half(x) for x in c)
    print(k['name'],'v',len(V),'f',len(F),'wrong way',int((d<0).sum()),'flat',int((a<1e-5).sum()),'nan',int(np.isnan(N).sum()),'lowest leaf on the smallest',round(min(x[1]-half(x) for x in c)*k['heights'][0]/tall,1),'tall',round(tall,1),'reach',round(max(np.hypot(x[0],x[2])+x[3]/2 for x in c),1),'all triangles',len(F)+sum(len(plume(*PLUME[i%2]).f) for i in range(len(c))))
