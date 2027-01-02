"""view.py: old (top) and light (bottom) flowers side by side in both.png."""
import sys,pathlib; import numpy as np; from PIL import Image; from multiprocessing import get_context
H=pathlib.Path(__file__).parent; sys.path.insert(0,str(H)); import make
S=230
def draw(V,N,C,F):
    lo,hi=V.min(0),V.max(0); V=(V-(lo+hi)/2)/(hi-lo).max(); img=np.ones((S,S,3))*.72; Z=np.full((S,S),-9.); sun=np.array([-.5,.7,.5]); sun/=np.linalg.norm(sun)
    x=S/2+V[:,0]*S*.92; y=S/2-V[:,1]*S*.92; z=V[:,2]
    for i in F:
        X,Y=x[i],y[i]; x0,x1,y0,y1=max(0,int(X.min())),min(S-1,int(X.max())+1),max(0,int(Y.min())),min(S-1,int(Y.max())+1); d=(Y[1]-Y[2])*(X[0]-X[2])+(X[2]-X[1])*(Y[0]-Y[2])
        if abs(d)<1e-9 or x0>x1 or y0>y1: continue
        gy,gx=np.mgrid[y0:y1+1,x0:x1+1]; p=((Y[1]-Y[2])*(gx-X[2])+(X[2]-X[1])*(gy-Y[2]))/d; q=((Y[2]-Y[0])*(gx-X[2])+(X[0]-X[2])*(gy-Y[2]))/d; w=1-p-q; B=np.stack([p,q,w],-1); zz=B@z[i]; ok=(B.min(-1)>=0)&(zz>Z[y0:y1+1,x0:x1+1])
        n=B@N[i]; l=np.clip(n@sun,0,1)[...,None]; c=(B@C[i])/255*(.5+.75*l); img[y0:y1+1,x0:x1+1][ok]=np.clip(c,0,1)[ok]; Z[y0:y1+1,x0:x1+1][ok]=zz[ok]
    return Image.fromarray((img*255).astype('uint8'))
NAMES=['Cosmos','Bellflower','BluePoppy','Lavender','Delphinium','Tulip','Rose','Iris','Lily','Hydrangea']
def one(n):
    a=make.raw(n); b=make.bloom(n,make.WANT.get(n,850)); return n,len(b[3]),draw(a[:,:3],a[:,3:6],a[:,6:9],np.arange(len(a)).reshape(-1,3)),draw(*b)
if __name__=='__main__':
    o=Image.new('RGB',(S*10,S*2))
    with get_context('fork').Pool(4) as p:
        for i,(n,c,a,b) in enumerate(p.imap(one,NAMES)): print(n,c); o.paste(a,(i*S,0)); o.paste(b,(i*S,S))
    o.save(H/'both.png')
