import numpy as np,sys
from PIL import Image
from tree import *
leaf=np.asarray(Image.open('leaf.png')).astype(float)/255; bark=np.asarray(Image.open('bark.png')).astype(float)/255
S=520
def draw(items,eye,look,fov,W=S,H=S,fog=.008):
    img=np.ones((H,W,3))*[.80,.72,.64]; Z=np.full((H,W),1e9); f=U(np.subtract(look,eye)); r=U(np.cross(f,[0,1,0])); u=np.cross(r,f); k=H/2/np.tan(np.radians(fov/2)); sun=U([-.8,.42,.35])
    for V,N,T,F,tex,tint in items:
        c=V-eye; z=c@f; x=W/2+k*(c@r)/z; y=H/2-k*(c@u)/z
        for a,b,d in F:
            i=[a,b,d]
            if z[i].min()<.5: continue
            X,Y=x[i],y[i]; x0,x1=max(0,int(X.min())),min(W-1,int(X.max())+1); y0,y1=max(0,int(Y.min())),min(H-1,int(Y.max())+1)
            if x0>x1 or y0>y1: continue
            det=(Y[1]-Y[2])*(X[0]-X[2])+(X[2]-X[1])*(Y[0]-Y[2])
            if abs(det)<1e-6: continue
            if tex is bark and det<0: pass
            gy,gx=np.mgrid[y0:y1+1,x0:x1+1]; p=((Y[1]-Y[2])*(gx-X[2])+(X[2]-X[1])*(gy-Y[2]))/det; q=((Y[2]-Y[0])*(gx-X[2])+(X[0]-X[2])*(gy-Y[2]))/det; w=1-p-q
            ok=(p>=0)&(q>=0)&(w>=0)
            if not ok.any(): continue
            B=np.stack([p/z[a],q/z[b],w/z[d]],-1); zz=1/B.sum(-1); B=B*zz[...,None]; ok&=zz<Z[y0:y1+1,x0:x1+1]
            uv=B@T[i]; h,wd=tex.shape[:2]; t=tex[(uv[...,1]*h).astype(int)%h,(uv[...,0]*wd).astype(int)%wd]
            if t.shape[-1]==4: ok&=t[...,3]>.45
            n=B@N[i]; n/=np.linalg.norm(n,axis=-1)[...,None]; l=np.clip(n@sun,0,1)
            col=t[...,:3]*tint*(np.array([.42,.43,.48])+l[...,None]*np.array([1.25,.98,.66])); g=np.exp(-fog*zz)[...,None]; col=col*g+np.array([.80,.72,.64])*(1-g)
            img[y0:y1+1,x0:x1+1][ok]=np.clip(col,0,1)[ok]; Z[y0:y1+1,x0:x1+1][ok]=zz[ok]
    return Image.fromarray((img*255).astype('uint8'))
arr=lambda m:(np.array(m.v),np.array(m.n),np.array(m.t),np.array(m.f))
puffs=[arr(puff(*p)) for p in PUFF]
SH={1:[.34,.42,.25],2:[.43,.51,.28],3:[.52,.59,.32]}
def items(k,off=(0,0,0)):
    m,cl=build(k); V,N,T,F=arr(m); it=[(V+off,N,T,F,bark,np.ones(3))]
    for i,(x,y,z,w,w2,lvl,ro) in enumerate(cl):
        V,N,T,F=puffs[i%2]; size=np.ptp(V,axis=0); c,s=np.cos(ro),np.sin(ro); R=np.array([[c,0,s],[0,1,0],[-s,0,c]]); mid=(V.max(0)+V.min(0))/2
        it.append((((V-mid)*(w/max(size[0],size[2])))@R.T+[x,y,z]+off,N@R.T,T,F,leaf,np.array(SH[lvl])*1.25))
    return it,len(m.f),len(cl)
def one(i):
    it,a,b=items(K[i]); print(K[i]['name'],'wood',a,'clouds',b,'all',a+sum(len(x[3]) for x in it[1:]),flush=True); return draw(it,np.array([0,6,50.]),[0,17,0],54)
if __name__=='__main__':
    import multiprocessing as mp
    with mp.get_context('fork').Pool(6) as p: ims=p.map(one,range(8),1)
    o=Image.new('RGB',(S*4,S*2)); [o.paste(im,((i%4)*S,i//4*S)) for i,im in enumerate(ims)]; o.save('trees.png')
