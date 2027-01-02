from view import *
for p in PUFF:
    V,N,T,F=arr(puff(*p)); s=np.ptp(V,axis=0); print('puff',len(V),len(F),s.round(2),'deep/wide',round(s[1]/max(s[0],s[2]),3))
for k in K:
    m,c=build(k); V,N,T,F=arr(m); f=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]); a=np.linalg.norm(f,axis=1); d=(f*N[F].mean(1)).sum(1); c=np.array(c)
    print(k['name'],'v',len(V),'f',len(F),'wrong way',int((d<0).sum()),'flat',int((a<1e-5).sum()),'nan',int(np.isnan(N).sum()),'lowest leaf',round((c[:,1]-c[:,3]*.31).min(),1),'top',round((c[:,1]+c[:,3]*.31).max(),1),'reach',round(np.hypot(c[:,0],c[:,2]).max()+c[0,3]/2,1))
