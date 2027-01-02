import sys,json,time; sys.path.insert(0,'../live')
import numpy as np
from tree import *
from live import run
def pack(m,scale=1):
    V=np.array(m.v)*scale; lo,hi=V.min(0),V.max(0); mid=(lo+hi)/2
    fl=lambda a,d:",".join(f"{x:.{d}f}".rstrip('0').rstrip('.') if x else '0' for x in np.asarray(a).ravel())
    return (fl(V-mid,3),fl(m.n,2),fl(m.t,3),",".join(str(x+1) for x in np.array(m.f).ravel())),mid,hi-lo
LUA='''local AS = game:GetService("AssetService")
local function nums(s) local t = {} for w in string.gmatch(s, "[^,]+") do t[#t + 1] = tonumber(w) end return t end
local P, N, T, F = nums("%s"), nums("%s"), nums("%s"), nums("%s")
local em = AS:CreateEditableMesh() local v, n, u = {}, {}, {}
for i = 1, #P / 3 do local k = i * 3 - 2 v[i] = em:AddVertex(Vector3.new(P[k], P[k+1], P[k+2])) n[i] = em:AddNormal(Vector3.new(N[k], N[k+1], N[k+2]).Unit) u[i] = em:AddUV(Vector2.new(T[i*2-1], T[i*2])) end
local bad = 0
for i = 1, #F, 3 do local a, b, c = F[i], F[i+1], F[i+2] local ok, t = pcall(function() return em:AddTriangle(v[a], v[b], v[c]) end) if ok and t then em:SetFaceNormals(t, { n[a], n[b], n[c] }) em:SetFaceUVs(t, { u[a], u[b], u[c] }) else bad += 1 end end
local ok, r, id = pcall(function() return AS:CreateAssetAsync(em, Enum.AssetType.Mesh, { Name = "%s", Description = "Part of a tree" }) end)
local s = em:GetSize() em:Destroy() return tostring(ok) .. "|" .. tostring(r) .. "|" .. tostring(id) .. "|" .. bad .. "|" .. tostring(s)'''
if __name__=='__main__':
    want=sys.argv[1:]; 
    try: done=json.load(open('ids.json'))
    except FileNotFoundError: done={}
    jobs=[('SprayA',lambda:puff(*PUFF[0]),4),('SprayB',lambda:puff(*PUFF[1]),4)]+[('Wood'+str(i+1),(lambda k=k:build(k)[0]),1) for i,k in enumerate(K)]
    for name,f,sc in jobs:
        if name in done and name not in want: continue
        t=time.time(); p,mid,size=pack(f(),sc); r=run(LUA%(*p,name),'Edit',50); print(name,len(''.join(p))//1000,'KB',r,round(time.time()-t,1),flush=True)
        q=r.split('|')
        if 'Success' in r: done[name]=dict(id=q[2],mid=mid.tolist(),size=size.tolist()); json.dump(done,open('ids.json','w'))
        else: break
