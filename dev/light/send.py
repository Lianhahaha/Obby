"""send.py [names]: uploads the light plants of make.py and notes them in ids.json. send.py place: puts them into the open
place. Then, from the top folder, lune run dev/light/pack.luau does the same to assets/Nature.rbxm."""
import sys,json,pathlib,time; import numpy as np
H=pathlib.Path(__file__).parent; sys.path[:0]=[str(H),str(H.parent/'live')]
import make; from live import run
J=H/'ids.json'; done=json.loads(J.read_text()) if J.exists() else {}
def fl(a,d):
    return ",".join((f"{x:.{d}f}".rstrip('0').rstrip('.') or '0') if d else str(round(x)) for x in np.asarray(a,float).ravel())
LUA='''local AS=game:GetService("AssetService") local function nums(s) local t={} for w in string.gmatch(s,"[^,]+") do t[#t+1]=tonumber(w) end return t end
local P,N,T,F=nums("%s"),nums("%s"),nums("%s"),nums("%s") local flat=%s local em=AS:CreateEditableMesh() local v,n,u={},{},{}
for i=1,#P/3 do local k=i*3-2 v[i]=em:AddVertex(Vector3.new(P[k],P[k+1],P[k+2])) n[i]=em:AddNormal(Vector3.new(N[k],N[k+1],N[k+2]).Unit) end
if flat then for i=1,#T/2 do u[i]=em:AddUV(Vector2.new(T[i*2-1],T[i*2])) end else for i=1,#T/3 do u[i]=em:AddColor(Color3.fromRGB(T[i*3-2],T[i*3-1],T[i*3]),1) end end
local bad=0 for i=1,#F,3 do local a,b,c=F[i],F[i+1],F[i+2] local ok,t=pcall(function() return em:AddTriangle(v[a],v[b],v[c]) end) if ok and t then em:SetFaceNormals(t,{n[a],n[b],n[c]}) if flat then em:SetFaceUVs(t,{u[a],u[b],u[c]}) else em:SetFaceColors(t,{u[a],u[b],u[c]}) end else bad+=1 end end
local ok,r,id=pcall(function() return AS:CreateAssetAsync(em,Enum.AssetType.Mesh,{Name="%s",Description="A plant"}) end) em:Destroy() return tostring(ok).."|"..tostring(r).."|"..tostring(id).."|"..bad'''
def send(name):
    V,N,T,F=make.light(name); a=make.raw(name)[:,:3]; lo,hi=a.min(0),a.max(0); l2,h2=V.min(0),V.max(0); uv=T.shape[1]==2
    row=np.round(np.hstack([V,np.round(N,1),T if uv else np.round(T/4)*4]),3); u,inv=np.unique(row,axis=0,return_inverse=True); F=inv.ravel()[F]
    mid=(l2+h2)/2; r=run(LUA%(fl(u[:,:3]-mid,3),fl(u[:,3:6]+1e-4,2),fl(u[:,6:],4 if uv else 0),",".join(map(str,(F+1).ravel())),"true" if uv else "false",name+"Light"),'Edit',50); q=r.split('|'); print(name,len(F),'tris',len(u),'corners',r[:90],flush=True)
    if 'Success' not in r: sys.exit('stopped')
    done[name]=dict(id=q[2],size=((h2-l2)/(hi-lo)).tolist(),mid=((mid-(lo+hi)/2)/(hi-lo)).tolist(),plain=not uv); J.write_text(json.dumps(done)) # both as shares of the old size
if __name__=='__main__':
    if sys.argv[1:]!=['place']:
        for n in sys.argv[1:] or make.BLOOMS+list(make.CARDS): send(n)
    for n,d in done.items():
        print(n,run('''local p=game.ServerStorage.Nature["%s"].Leaves if p.MeshId=="rbxassetid://%s" then return "there" end local s,m=Vector3.new(%s),Vector3.new(%s) if p:GetAttribute("Light") then s,m=Vector3.one,Vector3.zero end -- sizes are shares of the old plant
local q=game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri("rbxassetid://%s"),{CollisionFidelity=Enum.CollisionFidelity.Default,RenderFidelity=Enum.RenderFidelity.Automatic})
q.Name="Leaves" q.Size=p.Size*s q.CFrame=p.CFrame*CFrame.new(p.Size*m) q.Anchored,q.CanCollide,q.CanTouch,q.CanQuery,q.CastShadow,q.DoubleSided=p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow,p.DoubleSided
if %s then q.Color=Color3.new(1,1,1) q.Material=Enum.Material.SmoothPlastic else q.Color,q.Material=p.Color,p.Material for _,c in p:GetChildren() do c:Clone().Parent=q end end
q:SetAttribute("Light",true) q.Parent=p.Parent p:Destroy() return tostring(q.Size)'''%(n,d['id'],','.join(map(str,d['size'])),','.join(map(str,d['mid'])),d['id'],"true" if d['plain'] else "false"),'Edit',40),flush=True)
