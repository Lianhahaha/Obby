"""Adds the generated flowers standing in the open place (workspace.Row, Row2) to assets/Nature.rbxm, and takes the bump map
off all leaves: against the low sun it made them glare white."""
import base64
from live import run, ROOT
size = int(run('''
local pack = game:GetService("ServerStorage").Nature:Clone()
for _, d in pack:GetDescendants() do if d:IsA("SurfaceAppearance") and d.Parent.Name == "Leaves" then d.NormalMap = "" end end
local FROM = { Tulip = "Tulip", Lavender = "Lavender", Hydrangea = "Hydrangea", Poppy = "Poppy", Iris = "Iris", Rose2 = "Rose", Sunflower2 = "Sunflower", Daisy2 = "Daisy", Foxglove = "Foxglove", Lily = "Lily" }
for _, row in { workspace.Row, workspace.Row2 } do for _, d in row:GetChildren() do
	local name = FROM[d.Name]
	if name then
		local old = pack:FindFirstChild(name) if old then old:Destroy() end
		local m = Instance.new("Model") m.Name = name
		local p = d:Clone() p:ClearAllChildren() p.Name = "Leaves" p.CFrame = CFrame.new(0, p.Size.Y / 2, 0)
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.CollisionFidelity = Enum.CollisionFidelity.Box
		p.RenderFidelity = Enum.RenderFidelity.Performance -- thousands of them stand in the garden
		local s = Instance.new("SurfaceAppearance") s.ColorMap = d.TextureID s.RoughnessMap = "rbxassetid://5022686366" s.Parent = p
		p.TextureID = ""
		p.Parent = m
		m.WorldPivot = CFrame.new() m:SetAttribute("Kind", "bush") m:SetAttribute("Tall", p.Size.Y) m.Parent = pack
	end
end end
local store = game:GetService("ServerStorage") store.Nature:Destroy() pack.Parent = store
_G.Pack = buffer.tostring(game:GetService("EncodingService"):Base64Encode(game:GetService("SerializationService"):SerializeInstancesAsync({ pack })))
return #_G.Pack''').strip())
data = base64.b64decode("".join(run(f"return string.sub(_G.Pack, {i + 1}, {i + 90000})").strip() for i in range(0, size, 90000)), validate=True)
assert data.startswith(b"<roblox!")
(ROOT / "assets/Nature.rbxm").write_bytes(data)
print("saved", len(data))
