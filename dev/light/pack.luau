-- Puts the light plants (dev/light/ids.json) and the far land (dev/far/ids.json) into assets/Nature.rbxm. Run from the top folder.
local fs, roblox, serde = require("@lune/fs"), require("@lune/roblox"), require("@lune/serde")
local path = "assets/Nature.rbxm"
local top = roblox.deserializeModel(fs.readFile(path))
local home = top[1]
local V = roblox.Vector3.new
local function fresh(p, id, size)
	p.MeshId, p.Size = "rbxassetid://" .. id, size
	pcall(function() p.InitialSize = size end)
	for _, k in { "PhysicalConfigData", "PhysicsData", "MeshData", "AeroMeshData" } do pcall(function() p[k] = "" end) end
end
for name, d in serde.decode("json", fs.readFile("dev/light/ids.json")) do
	local p = home:FindFirstChild(name):FindFirstChild("Leaves")
	if p.MeshId == "rbxassetid://" .. d.id then continue end
	local was = p.Size
	p.CFrame = p.CFrame * roblox.CFrame.new(was.X * d.mid[1], was.Y * d.mid[2], was.Z * d.mid[3])
	fresh(p, d.id, V(was.X * d.size[1], was.Y * d.size[2], was.Z * d.size[3]))
	p.RenderFidelity = roblox.Enum.RenderFidelity.Automatic
	if d.plain then
		p:ClearAllChildren()
		p.Color, p.Material, p.TextureID = roblox.Color3.new(1, 1, 1), roblox.Enum.Material.SmoothPlastic, ""
	end
	print(name, p.MeshId, p.Size)
end
local old = home:FindFirstChild("FarLand") if old then old:Destroy() end
local far = roblox.Instance.new("Model") far.Name = "FarLand"
for name, d in serde.decode("json", fs.readFile("dev/far/ids.json")).parts do
	local p = home:FindFirstChild("PuffC"):FindFirstChild("Leaves"):Clone()
	p:ClearAllChildren()
	p.Name, p.CFrame = name, roblox.CFrame.new()
	fresh(p, d.id, V(d.size[1], d.size[2], d.size[3]))
	p.RenderFidelity, p.DoubleSided, p.CastShadow = roblox.Enum.RenderFidelity.Precise, false, false
	p:SetAttribute("At", V(d.at[1], d.at[2], d.at[3]))
	p.Parent = far
	print(name, p.MeshId, p.Size)
end
far.Parent = home
fs.writeFile(path, roblox.serializeModel(top))
