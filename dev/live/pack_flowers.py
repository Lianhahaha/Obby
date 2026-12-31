"""Puts the generated flowers and pots standing in the open place (workspace.Fresh, one every six studs) into
assets/Nature.rbxm and into the open place. No bump maps: against the low sun they made petals glare white."""
import base64
from live import run, ROOT
size = int(run('''
local pack = game:GetService("ServerStorage").Nature:Clone()
local AT = { [406] = "Cosmos", [412] = "Trough", [424] = "Rose", [430] = "Tulip", [436] = "Delphinium", [442] = "Hydrangea", [448] = "Urn", [454] = "Iris", [466] = "Lavender", [472] = "Bellflower", [486] = "BluePoppy", [498] = "Lily" }
for _, gone in { "Sunflower", "Poppy", "Daisy", "Foxglove" } do local old = pack:FindFirstChild(gone) if old then old:Destroy() end end
for _, d in workspace.Fresh:GetChildren() do
	local name = AT[math.round(d.Position.X)]
	if name then
		local pot = name == "Urn" or name == "Trough"
		local old = pack:FindFirstChild(name) if old then old:Destroy() end
		local m = Instance.new("Model") m.Name = name
		local p = d:Clone() p:ClearAllChildren() p.Name = if pot then "Pot" else "Leaves" p.CFrame = CFrame.new(0, p.Size.Y / 2, 0)
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, pot, false, false, pot
		p.CollisionFidelity = Enum.CollisionFidelity.Box
		p.RenderFidelity = Enum.RenderFidelity.Performance -- thousands of them stand in the garden
		local s = Instance.new("SurfaceAppearance") s.ColorMap = d.TextureID s.RoughnessMap = "rbxassetid://5022686366" s.Parent = p
		p.TextureID = ""
		p.Parent = m
		m.WorldPivot = CFrame.new() m:SetAttribute("Kind", if pot then "rock" else "bush") m:SetAttribute("Tall", p.Size.Y) m.Parent = pack
	end
end
local store = game:GetService("ServerStorage") store.Nature:Destroy() pack.Parent = store
_G.Pack = buffer.tostring(game:GetService("EncodingService"):Base64Encode(game:GetService("SerializationService"):SerializeInstancesAsync({ pack })))
return #_G.Pack''').strip())
data = base64.b64decode("".join(run(f"return string.sub(_G.Pack, {i + 1}, {i + 90000})").strip() for i in range(0, size, 90000)), validate=True)
assert data.startswith(b"<roblox!")
(ROOT / "assets/Nature.rbxm").write_bytes(data)
print("saved", len(data))
