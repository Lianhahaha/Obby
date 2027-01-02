-- Puts the wood and the leaves that send.py uploaded into assets/Nature.rbxm.
local fs, roblox = require("@lune/fs"), require("@lune/roblox")
local path = "assets/Nature.rbxm" -- run from the top folder
local top = roblox.deserializeModel(fs.readFile(path))
local home = top[1]
for name, d in require("@lune/serde").decode("json", fs.readFile("dev/trees/ids.json")) do
	local t = { name, d.id, d.size }
	local old = home:FindFirstChild(t[1]) if old then old:Destroy() end
	local wood = string.sub(t[1], 1, 4) == "Wood"
	local m = roblox.Instance.new("Model") m.Name = t[1]
	m:SetAttribute("Kind", "tree") m:SetAttribute("Tall", t[3][2])
	local p = home:FindFirstChild("PuffC"):FindFirstChild("Leaves"):Clone()
	p.Name = if wood then "Trunk" else "Leaves"
	p.MeshId = "rbxassetid://" .. t[2]
	local v = roblox.Vector3.new(t[3][1], t[3][2], t[3][3])
	p.Size = v
	pcall(function() p.InitialSize = v end)
	p.RenderFidelity = roblox.Enum.RenderFidelity.Automatic
	p.DoubleSided = not wood
	p.Material = if wood then roblox.Enum.Material.Wood else roblox.Enum.Material.Fabric
	for _, k in { "PhysicalConfigData", "PhysicsData", "MeshData", "AeroMeshData" } do pcall(function() p[k] = "" end) end
	local s = p:GetChildren()[1]
	s.TexturePack, s.MetalnessMap = "", ""
	s.ColorMap = if wood then "rbxassetid://104171168893759" else "rbxassetid://78887584830453"
	if wood then
		s.NormalMap, s.RoughnessMap = "rbxassetid://114495524262729", "rbxassetid://85505725856783"
		s.AlphaMode = roblox.Enum.AlphaMode.Overlay
	end
	p.Parent = m m.Parent = home
end
fs.writeFile(path, roblox.serializeModel(top))
local back = roblox.deserializeModel(fs.readFile(path))[1]
for _, n in { "Wood1", "SprayA" } do local p = back:FindFirstChild(n):GetChildren()[1] local s = p:GetChildren()[1] print(n, p.Name, p.MeshId, p.Size, s.ColorMap, s.NormalMap, "metal", s.MetalnessMap, s.AlphaMode) end
