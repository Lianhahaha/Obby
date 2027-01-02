-- Puts the wood and the leaves that send.py uploaded into assets/Nature.rbxm.
local fs, roblox = require("@lune/fs"), require("@lune/roblox")
local path = "assets/Nature.rbxm" -- run from the top folder
local top = roblox.deserializeModel(fs.readFile(path))
local home = top[1]
for _, t in {
	{ "SprayA", "140153030423473", { 10.522087048977333, 8.41864038686826, 10.669478931413611 } },
	{ "SprayB", "100487530352757", { 10.006192566077372, 7.705388369162545, 10.013819876193494 } },
	{ "Wood1", "113703968204739", { 22.918775910604378, 29.1382219610157, 19.499039764409673 } },
	{ "Wood2", "71662800898250", { 24.303317965500703, 28.28114633054611, 25.26758901541441 } },
	{ "Wood3", "131296155744703", { 23.19123930595376, 28.20627369790327, 19.34681078560395 } },
	{ "Wood4", "138733699523782", { 19.210830478948104, 38.00902107410507, 19.970051915326295 } },
	{ "Wood5", "117540830962829", { 27.241950090694395, 23.316767318304564, 23.823149916942498 } },
	{ "Wood6", "124723608045449", { 15.044515119897609, 19.54570404133712, 14.73440661023437 } },
	{ "Wood7", "103642949494056", { 11.680182278363773, 23.017391188714782, 10.776567536250727 } },
	{ "Wood8", "71280653518126", { 23.330129902543305, 25.851619501691587, 20.360625940821926 } },
} do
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
