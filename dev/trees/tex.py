"""The bark and the leaves of the forest, drawn from nothing but numbers: bark.png, bark_n.png, bark_r.png, leaf.png.
Then: upload them, send.py (meshes), put the ids into pack.luau, shapes.py, pack.luau."""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
rng=np.random.default_rng(7)
def tile(fx,fy,N,seed):
    "smooth noise that repeats, fx by fy cells"
    r=np.random.default_rng(seed); g=r.random((fy,fx))
    y=np.arange(N)*fy/N; x=np.arange(N)*fx/N
    return nd.map_coordinates(g,np.meshgrid(y,x,indexing='ij'),order=3,mode='grid-wrap')
def leaf():
    S=2; C=512*S; im=Image.new('RGBA',(2*C,2*C)); 
    def sprig(ox,oy,seed):
        r=np.random.default_rng(seed); d=ImageDraw.Draw(im); L=C*.93; n=int(r.integers(8,11)); bend=r.uniform(-.16,.16)
        def stem(t): return np.array([ox+C/2+bend*C*np.sin(t*2.2)*t*.7, oy+C*.985-L*.86*t])
        def leaflet(p,a,long,wide,tone):
            k=np.linspace(0,1,22); w=wide*np.sin(np.pi*k**.72)**.9*(1-k*.12); droop=r.uniform(-.35,.35)
            ax=np.array([np.cos(a),np.sin(a)]); nr=np.array([-ax[1],ax[0]])
            mid=np.array([p+ax*long*q+nr*long*droop*q*q*.45 for q in k])
            A=[tuple(m+nr*q) for m,q in zip(mid,w)]; B=[tuple(m-nr*q) for m,q in zip(mid,w)]
            base=np.array([196,204,158])*tone
            d.polygon(A+B[::-1],fill=tuple(int(v) for v in base)+(255,))
            d.polygon(A+[tuple(m) for m in mid][::-1],fill=tuple(int(min(255,v*1.1)) for v in base)+(255,))
            for q in range(3,20,2):   # side veins
                for s in (1,-1): d.line([tuple(mid[q]),tuple(mid[min(21,q+2)]+nr*s*w[min(21,q+2)]*.82)],fill=tuple(int(v*.9) for v in base)+(255,),width=S)
            d.line([tuple(m) for m in mid],fill=tuple(int(min(255,v*1.2)) for v in base)+(255,),width=2*S)
        for i in range(n):
            t=.16+.8*i/(n-1); p=stem(t); long=C*(.40-.17*abs(t-.42)*1.6)*r.uniform(.88,1.08)
            up=-np.pi/2
            for s in (-1,1): leaflet(p+np.array([0,r.uniform(-8,8)*S]),up+s*(1.12-.5*t)*r.uniform(.9,1.1),long,long*.118,r.uniform(.78,1.04))
        leaflet(stem(.97),-np.pi/2+r.uniform(-.1,.1),C*.2,C*.03,1)
        d.line([tuple(stem(t)) for t in np.linspace(0,.98,30)],fill=(150,128,92,255),width=5*S)
    for i in range(4): sprig((i%2)*C,(i//2)*C,40+i)
    im=im.resize((1024,1024),Image.LANCZOS); a=np.asarray(im).astype(float)
    al=a[...,3]; solid=al>110                                  # colour runs on under the edge, so no dark seam shows
    idx=nd.distance_transform_edt(~solid,return_distances=False,return_indices=True); rgb=a[...,:3][idx[0],idx[1]]
    rgb*= (1+.09*(tile(40,40,1024,3)-.5))[...,None]
    Image.fromarray(np.dstack([np.clip(rgb,0,255),al]).astype('uint8')).save('leaf.png')
def bark(N=1024):
    warpx=(tile(6,5,N,1)-.5)*16+(tile(14,7,N,2)-.5)*9
    Y,X=np.mgrid[0:N,0:N].astype(float)
    # long plates: cells stretched along the stem, cracks where two cells meet
    gx,gy=40,6; r=np.random.default_rng(11); px=r.random((gy,gx)); py=r.random((gy,gx))
    u=(X+warpx)/N*gx; v=(Y+(tile(9,4,N,5)-.5)*70)/N*gy
    f1=np.full((N,N),9.);f2=np.full((N,N),9.);who=np.zeros((N,N))
    iu,iv=np.floor(u).astype(int),np.floor(v).astype(int)
    for dy in(-1,0,1):
        for dx in(-1,0,1):
            cx,cy=(iu+dx)%gx,(iv+dy)%gy
            D=np.hypot((iu+dx+px[cy,cx]-u),(iv+dy+py[cy,cx]-v)*.62)
            n=D<f1; f2=np.where(n,f1,np.minimum(f2,D)); who=np.where(n,cy*gx+cx,who); f1=np.where(n,D,f1)
    plate=np.clip((f2-f1)*4.5,0,1)**.5
    def along(img,c): return np.take_along_axis(img,(np.arange(N)[None,:]+c.astype(int))%N,1)
    fib=sum(w*(along(tile(fx,fy,N,s),warpx)-.5) for fx,fy,w,s in((60,9,.55,21),(130,16,.42,22),(256,34,.3,23)))
    flake=along(tile(44,30,N,31),warpx); flake=np.clip((flake-.56)*5,0,1)
    grit=np.random.default_rng(5).random((N,N)); grit=nd.gaussian_filter(grit,(2.2,.7),mode='wrap'); grit=(grit-grit.mean())/grit.std()
    h=plate*.6+fib*.5+grit*.045
    h=(h-h.min())/(h.max()-h.min())
    tone=(np.random.default_rng(9).random(gx*gy))[who.astype(int)]
    dark,mid,lite=np.array([52,33,24.]),np.array([138,96,68.]),np.array([204,160,120.])
    k=np.clip(h*1.15,0,1)[...,None]
    c=np.where(k<.5,dark+(mid-dark)*k*2,mid+(lite-mid)*(k-.5)*2)
    c*= (.86+.26*tone)[...,None]; c*= (1+.16*(tile(5,4,N,61)-.5))[...,None]
    c[...,0]*=1+.1*(tile(30,12,N,62)-.5)
    Image.fromarray(np.clip(c,0,255).astype('uint8')).save('bark.png')
    H=nd.gaussian_filter(h,.8,mode='wrap')*17
    nx=-(np.roll(H,-1,1)-np.roll(H,1,1))/2; ny=(np.roll(H,-1,0)-np.roll(H,1,0))/2; nz=np.ones_like(nx)
    l=np.sqrt(nx*nx+ny*ny+1); Image.fromarray(((np.dstack([nx/l,ny/l,nz/l])*.5+.5)*255).astype('uint8')).save('bark_n.png')
    ro=np.clip(.97-.16*h,0,1); Image.fromarray((ro*255).astype('uint8')).save('bark_r.png')
leaf(); bark()
L=Image.open('leaf.png'); bg=Image.new('RGBA',L.size,(70,80,60,255)); bg.alpha_composite(L)
w=Image.new('RGB',(2100,700)); w.paste(bg.convert('RGB').resize((700,700)),(0,0)); w.paste(Image.open('bark.png').resize((700,700)),(700,0)); w.paste(Image.open('bark_n.png').resize((700,700)),(1400,0)); w.save('sheet.png')
