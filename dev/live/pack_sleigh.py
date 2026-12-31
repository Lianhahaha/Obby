"""Turns the generated reindeer and sleigh standing in the open place into assets/Sleigh.rbxm.
Only needed when those two models are made again."""
import base64, pathlib
from live import run, ROOT
out = run('''
local store = game:GetService("ServerStorage")
local old = store:FindFirstChild("SleighParts") if old then old:Destroy() end
local pack = Instance.new("Folder") pack.Name = "SleighParts"
local function skin(from, name, tint, parent, cf, scale)
	local p = from:Clone() p:ClearAllChildren()
	p.Name = name p.Size = from.MeshSize * scale p.CFrame = cf
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.Material = Enum.Material.SmoothPlastic
	local s = Instance.new("SurfaceAppearance") s.ColorMap = from.TextureID s.RoughnessMap = "rbxassetid://5022686366" s.Color = tint s.Parent = p
	p.Parent = parent
	return p
end
local S = 1.65
local from = workspace.GenDeer2
local pivot, k = from:GetPivot().Position, S / 1.9
local low = 1e9
local parts = {}
for _, d in from:GetDescendants() do if d:IsA("MeshPart") then parts[d.Name] = d low = math.min(low, d.Position.Y - d.Size.Y / 2 - pivot.Y) end end
local deer = Instance.new("Model") deer.Name = "Deer"
local coat = Color3.new(0.66, 0.54, 0.46)
local names = { ["body with head and antlers_geom"] = "Body", ["front left leg_geom"] = "FrontLeft", ["front right leg_geom"] = "FrontRight", ["back left leg_geom"] = "BackLeft", ["back right leg_geom"] = "BackRight" }
local body
for was, name in names do
	local d = parts[was]
	local off = (d.Position - pivot - Vector3.new(0, low, 0)) * k
	local p = skin(d, name, coat, deer, CFrame.new(off), S)
	if name == "Body" then body = p else p:SetAttribute("Hip", off + Vector3.new(0, p.Size.Y / 2 - 0.55, 0)) end
end
for _, side in { -1, 1 } do
	local e = Instance.new("Part") e.Shape = Enum.PartType.Ball e.Name = "Eye"
	e.Size = Vector3.one * 0.2 * S e.CFrame = body.CFrame * CFrame.new(Vector3.new(side * 0.232, -0.13, -1.592) * S)
	e.Color = Color3.fromRGB(16, 10, 8) e.Material = Enum.Material.SmoothPlastic e.Reflectance = 0.12
	e.Anchored, e.CanCollide, e.CanTouch, e.CanQuery, e.CastShadow = true, false, false, false, false
	e.TopSurface, e.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	e.Parent = deer
end
deer.WorldPivot = CFrame.new()
deer.Parent = pack
local g = workspace.GenSleigh:FindFirstChildWhichIsA("MeshPart", true)
skin(g, "Santa", Color3.new(0.6, 0.52, 0.5), pack, CFrame.new(), Vector3.one)
pack.Parent = store
local Enc = game:GetService("EncodingService")
local text = buffer.tostring(Enc:Base64Encode(game:GetService("SerializationService"):SerializeInstancesAsync({ pack })))
_G.SleighPack = text
return #text
''')
# One reply holds 100,000 letters at most.
size = int(out.strip())
out = "".join(run(f"return string.sub(_G.SleighPack, {i + 1}, {i + 90000})").strip() for i in range(0, size, 90000))
try:
    data = base64.b64decode(out.strip().strip('"'), validate=True)
    assert data.startswith(b"<roblox!")
    (ROOT / "assets/Sleigh.rbxm").write_bytes(data)
    print("saved", len(data))
except Exception as e:
    print(e, out[:600])
