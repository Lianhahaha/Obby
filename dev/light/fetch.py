"""fetch.py: copies the heavy plants out of the open place (shape, and the colour of its picture at every corner) into raw/*.json."""
import sys,json,pathlib
H=pathlib.Path(__file__).parent; sys.path.insert(0,str(H.parent/'live'))
from live import run
CARDS=['BeechSlim','Broadleaf']; BLOOMS=['Cosmos','Bellflower','BluePoppy','Lavender','Delphinium','Tulip','Rose','Iris','Lily','Hydrangea']
OPEN='''local AS=game:GetService("AssetService") local p=game.ServerStorage.Nature["%s"].Leaves local em=AS:CreateEditableMeshAsync(Content.fromUri(p.MeshId)) local F=em:GetFaces() local s=p:FindFirstChildOfClass("SurfaceAppearance") '''
def fetch(name,colour):
    out=[]; lo=1
    head=run(OPEN%name+'''local V=em:GetVertices() local r=#F.."|"..#V.."|"..tostring(s.ColorMap).."|"..tostring(s.Color).."|"..tostring(s.AlphaMode).."|"..tostring(em:GetSize()).."|"..tostring(p.Size) em:Destroy() return r''','Edit',40)
    print(name,head,flush=True); n=int(head.split('|')[0])
    while lo<=n:
        pic='local img=AS:CreateEditableImageAsync(Content.fromUri(s.ColorMap)) local W,Q=img.Size.X,img.Size.Y local B=img:ReadPixelsBuffer(Vector2.zero,img.Size) local function col(u) local r,g,b,w=0,0,0,0 for dx=-2,2,2 do for dy=-2,2,2 do local x,y=math.clamp(math.floor(u.X%1*W)+dx,0,W-1),math.clamp(math.floor(u.Y%1*Q)+dy,0,Q-1) local i=(y*W+x)*4 local a=buffer.readu8(B,i+3) r+=buffer.readu8(B,i)*a g+=buffer.readu8(B,i+1)*a b+=buffer.readu8(B,i+2)*a w+=a end end w=math.max(w,1) return string.format("%d,%d,%d",r/w,g/w,b/w) end' if colour else 'local function col(u) return string.format("%.4f,%.4f",u.X,u.Y) end'
        r=run(OPEN%name+pic+''' local o={} for i=%d,math.min(#F,%d) do local f=F[i] local v,u,n=em:GetFaceVertices(f),em:GetFaceUVs(f),em:GetFaceNormals(f) for k=1,3 do local q,m=em:GetPosition(v[k]),em:GetNormal(n[k]) o[#o+1]=string.format("%%.3f,%%.3f,%%.3f,%%.2f,%%.2f,%%.2f,",q.X*10,q.Y*10,q.Z*10,m.X,m.Y,m.Z)..col(em:GetUV(u[k])) end end em:Destroy() return table.concat(o," ")'''%(lo,lo+599),'Edit',50)
        rows=[list(map(float,x.split(','))) for x in r.split()]; assert len(rows)==3*min(600,n-lo+1),(name,r[:200]); out+=rows; lo+=600
    (H/'raw').mkdir(exist_ok=True); (H/'raw'/f'{name}.json').write_text(json.dumps(dict(head=head,rows=out)))
for n in sys.argv[1:] or CARDS+BLOOMS: fetch(n,n in BLOOMS)
