"""Adds a blossoming cherry from the Creator Store (11481663483) to assets/Nature.rbxm. Only its trunk and blossom
are kept: no scripts, no particles, no bump map (the low sun turned it into white glare)."""
import base64
from live import run, ROOT
size = int(run('''
local store = game:GetService("ServerStorage")
local pack = store.Nature:Clone()
for name, id in { Cherry = 11481663483 } do
	local old = pack:FindFirstChild(name) if old then old:Destroy() end
	local m = Instance.new("Model") m.Name = name
	local box = Instance.new("Model")
	for _, o in game:GetObjects("rbxassetid://" .. id) do o.Parent = box end
	for _, d in box:GetDescendants() do
		if d:IsA("MeshPart") and d.Name ~= "Soil" then
			local p = d:Clone()
			p.Name = if d.Name == "Trunk" then "Trunk" else "Leaves"
			for _, c in p:GetChildren() do if not c:IsA("SurfaceAppearance") then c:Destroy() end end
			local skin = p:FindFirstChildOfClass("SurfaceAppearance")
			if p.Name == "Leaves" then skin.NormalMap = "" end
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, true
			p.CollisionFidelity = Enum.CollisionFidelity.Box
			p.RenderFidelity = Enum.RenderFidelity.Precise -- simplified blossom looks like crumpled paper, and there are few of them
			p.Parent = m
		end
	end
	box:Destroy()
	local trunk = m.Trunk
	local foot = Vector3.new(trunk.Position.X, trunk.Position.Y - trunk.Size.Y / 2, trunk.Position.Z)
	local top = 0
	for _, p in m:GetChildren() do p.CFrame -= foot top = math.max(top, p.Position.Y + p.Size.Y / 2) end
	m.WorldPivot = CFrame.new()
	m:SetAttribute("Kind", "tree") m:SetAttribute("Tall", top) m:SetAttribute("Wide", top * 0.06)
	m:SetAttribute("Across", math.max(m.Leaves.Size.X, m.Leaves.Size.Z))
	m.Parent = pack
end
for _, p in pack:GetDescendants() do -- everything else grows by the hundred: from afar a lighter shape does
	if p:IsA("MeshPart") then
		p.RenderFidelity = if p:FindFirstAncestor("Cherry") then Enum.RenderFidelity.Precise else Enum.RenderFidelity.Performance
	end
end
store.Nature:Destroy() pack.Parent = store
_G.Pack = buffer.tostring(game:GetService("EncodingService"):Base64Encode(game:GetService("SerializationService"):SerializeInstancesAsync({ pack })))
return #_G.Pack''').strip())
data = base64.b64decode("".join(run(f"return string.sub(_G.Pack, {i + 1}, {i + 90000})").strip() for i in range(0, size, 90000)), validate=True)
assert data.startswith(b"<roblox!")
(ROOT / "assets/Nature.rbxm").write_bytes(data)
print("saved", len(data))
