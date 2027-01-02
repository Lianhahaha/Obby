-- Puts the meshes that send.py uploaded into assets/Nature.rbxm. Run from the top folder.
local fs, roblox, serde = require("@lune/fs"), require("@lune/roblox"), require("@lune/serde")
local path = "assets/Nature.rbxm"
local top = roblox.deserializeModel(fs.readFile(path))
local home = top[1]
for name, t in serde.decode("json", fs.readFile("dev/props/ids.json")) do
	local old = home:FindFirstChild(name) if old then old:Destroy() end
	local m = roblox.Instance.new("Model") m.Name = name
	m:SetAttribute("Mid", roblox.Vector3.new(t.mid[1], t.mid[2], t.mid[3]))
	local p = home:FindFirstChild("PuffC"):FindFirstChild("Leaves"):Clone()
	p:ClearAllChildren()
	p.Name, p.MeshId = "Shape", "rbxassetid://" .. t.id
	local v = roblox.Vector3.new(t.size[1], t.size[2], t.size[3])
	p.Size = v
	pcall(function() p.InitialSize = v end)
	p.RenderFidelity = roblox.Enum.RenderFidelity.Automatic
	p.DoubleSided = string.sub(name, 1, 7) == "Hammock"
	for _, k in { "PhysicalConfigData", "PhysicsData", "MeshData", "AeroMeshData" } do pcall(function() p[k] = "" end) end
	p.Parent = m m.Parent = home
	print(name, p.MeshId, p.Size)
end
fs.writeFile(path, roblox.serializeModel(top))
