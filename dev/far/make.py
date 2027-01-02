"""make.py: the land as it is seen from afar, as smooth meshes. Run heights.luau first, then this, then pack.luau.
Land: the whole square, a little under the real ground. Hills: four quarters of soft mounds round it, out to the haze."""
import sys,json,pathlib; import numpy as np
H=pathlib.Path(__file__).parent; sys.path[:0]=[str(H.parent/'live'),str(H.parent/'light')]
LEVEL,HALF=7,800
def normals(P,F):
    n=np.zeros_like(P); f=np.cross(P[F[:,1]]-P[F[:,0]],P[F[:,2]]-P[F[:,0]]); [np.add.at(n,F[:,k],f) for k in range(3)]; return n/np.linalg.norm(n,axis=1)[:,None]
def land():
    h=np.array(json.loads((H/'heights.json').read_text())).reshape(161,161); v=h[::2,::2]-1.6
    for _ in range(12): # lower the corners until nothing between them comes near the real ground
        f=np.empty_like(h); f[::2,::2]=v; f[1::2,::2]=(v[1:]+v[:-1])/2; f[::2,1::2]=(v[:,1:]+v[:,:-1])/2; f[1::2,1::2]=(v[1:,:-1]+v[:-1,1:])/2
        o=np.maximum(0,f+1.3-h); g=np.pad(o,1); w=np.max([g[1+a:162+a,1+b:162+b] for a in (-1,0,1) for b in (-1,0,1)],0)[::2,::2]
        if w.max()<.05: break
        v-=w
    i,k=np.mgrid[0:81,0:81]; P=np.stack([i*20-HALF,v,k*20-HALF],-1).reshape(-1,3).astype(float); q=(i*81+k)[:-1,:-1].ravel()
    F=np.vstack([np.stack([q,q+1,q+81],1),np.stack([q+82,q+81,q+1],1)])
    # the light falls on the true slope, not on the coarse one
    dx,dz=np.gradient(h,10); n=np.stack([-dx[::2,::2],np.ones((81,81)),-dz[::2,::2]],-1).reshape(-1,3); return P,n/np.linalg.norm(n,axis=1)[:,None],F
def mounds():
    """wide soft mounds that overlap, and grow a little with the distance"""
    r=np.random.default_rng(77); out=[]
    while len(out)<230:
        a,d=r.uniform(0,2*np.pi),np.sqrt(r.uniform(880**2,2150**2)); far=(d-880)/1270; w=r.uniform(130,230)*(1+far*.7)
        out.append((np.cos(a)*d,np.sin(a)*d,w,w*r.uniform(1,1.9),r.uniform(0,np.pi),r.uniform(16,34)*(1+far*.9)))
    return out
def hills():
    A,R=168,30; a=np.arange(A+1)/A*2*np.pi; c,s=np.cos(a),np.sin(a); sq=786/np.maximum(abs(c),abs(s)); t=(np.arange(R+1)/R)[:,None]**1.15; d=sq*(1-t)+2040*t
    x,z=d*c,d*s; h=np.zeros_like(x)
    for mx,mz,w,l,turn,up in mounds():
        u=((x-mx)*np.cos(turn)+(z-mz)*np.sin(turn))/l; v=((z-mz)*np.cos(turn)-(x-mx)*np.sin(turn))/w; h+=(up*np.exp(-(u*u+v*v)*2.1))**2.5
    h=h**.4; box=np.maximum(abs(x),abs(z)); k=np.clip((box-815)/190,0,1); h=LEVEL-2.2+(h+3)*k*k*(3-2*k)
    P=np.stack([x,h,z],-1); I=np.arange((R+1)*(A+1)).reshape(R+1,A+1); q=I[:-1,:-1].ravel(); w=A+1
    F=np.vstack([np.stack([q,q+1,q+w],1),np.stack([q+w+1,q+w,q+1],1)]); p=P.reshape(-1,3).copy(); N=normals(p,F)
    N=N.reshape(R+1,A+1,3); N[:,0]=N[:,-1]=(N[:,0]+N[:,-1]); N/=np.linalg.norm(N,axis=-1)[...,None]
    if N[...,1].mean()<0: N=-N; F=F[:,::-1]
    for b in range(4):
        i=I[:,b*A//4:(b+1)*A//4+1]; m,n=i.shape; L=np.arange(m*n).reshape(m,n); q=L[:-1,:-1].ravel(); f=np.vstack([np.stack([q,q+1,q+n],1),np.stack([q+n+1,q+n,q+1],1)])
        pp=P.reshape(-1,3)[i.ravel()]; 
        if np.cross(pp[f[:,1]]-pp[f[:,0]],pp[f[:,2]]-pp[f[:,0]])[:,1].mean()<0: f=f[:,::-1]
        yield pp,N.reshape(-1,3)[i.ravel()],f
if __name__=='__main__':
    import send; from live import run
    sheets={'Land':land(),**{f'Hills{i+1}':q for i,q in enumerate(hills())}}; done={}
    for name,(P,N,F) in sheets.items():
        up=np.cross(P[F[:,1]]-P[F[:,0]],P[F[:,2]]-P[F[:,0]])[:,1]
        if up.mean()<0: F=F[:,::-1]
        lo,hi=P.min(0),P.max(0); mid=(lo+hi)/2; fl=send.fl
        r=run(send.LUA%(fl(P-mid,1),fl(N+1e-5,2),fl((P[:,[0,2]]/40),2),",".join(map(str,(F+1).ravel())),"true",'Far'+name),'Edit',50); q=r.split('|'); print(name,len(F),'tris, size',(hi-lo).round(),'high',hi[1].round(1),r[:80],flush=True)
        if 'Success' not in r: sys.exit('stopped')
        done[name]=dict(id=q[2],at=mid.round(3).tolist(),size=(hi-lo).round(3).tolist())
    h=json.loads((H/'heights.json').read_text()); (H/'ids.json').write_text(json.dumps(dict(parts=done,sample=h[::997])))
    print(run('local N=game.ServerStorage.Nature local o=N:FindFirstChild("FarLand") if o then o:Destroy() end local m=Instance.new("Model") m.Name="FarLand" '+' '.join(f'''do local p=game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri("rbxassetid://{d['id']}"),{{CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Precise}}) p.Name="{n}" p:SetAttribute("At",Vector3.new({",".join(map(str,d["at"]))})) p.Parent=m end''' for n,d in done.items())+' m.Parent=N local o={} for _,p in m:GetChildren() do table.insert(o,p.Name.." "..tostring(p.Size)) end return table.concat(o,"; ")','Edit',50))
