"""send.py [names]: uploads the meshes of props.py, puts them into the open place and notes their numbers in ids.json.
Then run from the top folder: lune run dev/props/pack.luau (the same into assets/Nature.rbxm)."""
import sys,json,pathlib
H=pathlib.Path(__file__).parent; sys.path[:0]=[str(H.parent/'live'),str(H),str(H.parent/'trees')]
import importlib.util
sp=importlib.util.spec_from_file_location('treesend',H.parent/'trees'/'send.py'); ts=importlib.util.module_from_spec(sp); sp.loader.exec_module(ts)
import props
from live import run
J=H/'ids.json'; done=json.loads(J.read_text()) if J.exists() else {}
for name,f in props.ALL.items():
    if sys.argv[1:] and name not in sys.argv[1:]: continue
    p,mid,size=ts.pack(f()); r=run(ts.LUA%(*p,name),'Edit',50); q=r.split('|'); print(name,r[:120])
    if 'Success' not in r: sys.exit('stopped')
    done[name]=dict(id=q[2],mid=mid.round(4).tolist(),size=size.round(4).tolist())
    print(run(f'''local N=game.ServerStorage.Nature local o=N:FindFirstChild("{name}") if o then o:Destroy() end local p=game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri("rbxassetid://{q[2]}"),{{CollisionFidelity=Enum.CollisionFidelity.Default,RenderFidelity=Enum.RenderFidelity.Automatic}}) p.Name="Shape" p.DoubleSided={"true" if name[:7]=="Hammock" else "false"} local m=Instance.new("Model") m.Name="{name}" m:SetAttribute("Mid",Vector3.new({",".join(f"{v:.4f}" for v in mid)})) p.Parent=m m.Parent=N return tostring(p.Size)''','Edit',40))
J.write_text(json.dumps(done))
