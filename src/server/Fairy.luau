--!strict
-- Small things made by small hands: bellflowers that give light, toadstools, round doors in the bark and acorn cottages on
-- cords. Fairies.luau on every player's side brings those who live here.
local CollectionService = game:GetService("CollectionService")
local Build = require(script.Parent.Build)
local Forest = require(script.Parent.Forest)

local Fairy = {}
local V, C = Vector3.new, Color3.fromRGB
local part, rod, ball, egg = Build.part, Build.rod, Build.ball, Build.egg
local wood, metal, smooth = Enum.Material.Wood, Enum.Material.Metal, Enum.Material.SmoothPlastic
local BRASS, WALNUT, VINE, MOSS = C(190, 146, 78), C(84, 62, 50), C(84, 102, 58), C(88, 110, 62)
-- Forest colours: old teal, honey, evening blue, moss, and cream to rest between them.
Fairy.Teal, Fairy.Honey, Fairy.Dusk, Fairy.Cream, Fairy.Sage = C(62, 112, 112), C(204, 156, 84), C(112, 126, 172), C(226, 212, 188), C(118, 142, 92)

local function small(p: BasePart): any
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	return p
end
Fairy.small = small

local function swinging(parent: Instance, name: string, at: Vector3, long: number): Model
	local m = Instance.new("Model")
	m.Name = name
	m.WorldPivot = CFrame.new(at)
	m:SetAttribute("Kind", "hang")
	m:SetAttribute("Tall", long)
	CollectionService:AddTag(m, "Sway")
	m.Parent = parent
	return m
end

-- Flowers put together by somebody with taste: one tall kind behind, one full kind in the middle, one light kind at the rim.
local BUNCHES = {
	{ "Delphinium", "Rose", "Cosmos" }, { "Bellflower", "Hydrangea", "Lavender" }, { "Lily", "Rose", "Lavender" }, { "Iris", "Hydrangea", "Cosmos" }, { "Tulip", "Cosmos", "Lavender" },
}
local function bunch(parent: Instance, at: CFrame, long: number, deep: number, tall: number, n: number)
	local b = BUNCHES[(n - 1) % #BUNCHES + 1]
	local count = math.max(1, math.floor(long / (tall * 0.62)))
	for i = 1, count do
		local x = (i - (count + 1) / 2) * long / count
		Forest.put(parent, b[1], at * CFrame.new(x, 0, deep * 0.18) * CFrame.Angles(0, i * 2.3 + n, 0), tall * (1.25 + (i % 2) * 0.15))
		Forest.put(parent, b[2], at * CFrame.new(x + long / count * 0.3, -0.05, -deep * 0.05) * CFrame.Angles(0, i * 1.7, 0), tall * 0.85)
	end
	for i = 0, count do
		Forest.put(parent, b[3], at * CFrame.new((i / count - 0.5) * long * 0.92, -0.1, -deep * 0.24) * CFrame.Angles(0, i * 2.9, 0), tall * 0.62)
	end
end

-- An ivory urn with a gold rim, and an oval trough of the same make. n picks the flowers.
function Fairy.urn(parent: Instance, at: CFrame, tall: number, n: number, bloom: number?)
	Forest.put(parent, "Urn", at, tall)
	small(rod(parent, "Soil", at * V(0, tall * 0.86, 0), at * V(0, tall * 0.9, 0), tall * 0.62, C(58, 44, 36), Enum.Material.Ground))
	bunch(parent, at * CFrame.new(0, tall * 0.88, 0), tall * 0.5, tall * 0.5, bloom or tall * 0.9, n)
end
function Fairy.trough(parent: Instance, at: CFrame, long: number, tall: number, deep: number, n: number, bloom: number?)
	local m = Forest.put(parent, "Trough", at, tall)
	local pot = m:FindFirstChildWhichIsA("MeshPart") :: MeshPart
	pot.Size = V(long, tall, deep)
	pot.CFrame = at * CFrame.new(0, tall * 0.34, 0) -- its little feet are let into the ground
	small(egg(parent, "Soil", V(long * 0.86, 0.3, deep * 0.76), at * CFrame.new(0, tall * 0.72, 0), C(58, 44, 36), Enum.Material.Ground))
	bunch(parent, at * CFrame.new(0, tall * 0.74, 0), long * 0.72, deep, bloom or tall * 1.2, n)
end

-- Where fairies like to be.
local function home(p: BasePart)
	CollectionService:AddTag(p, "FairyHome")
end
Fairy.home = home

-- A bellflower on its stem, open side down. light is the brightness of its lamp; without it the flower only glows.
function Fairy.bell(parent: Instance, at: Vector3, drop: number, big: number, color: Color3, light: number?): Model
	local m = swinging(parent, "Hanging", at, drop + big)
	small(rod(m, "Stem", at, at - V(0, drop, 0), 0.07 + big * 0.03, VINE, wood))
	local top = CFrame.new(at - V(0, drop, 0))
	small(egg(m, "Cup", V(big * 0.62, big * 0.42, big * 0.62), top, VINE, wood))
	for i = 0, 5 do
		local petal = top * CFrame.Angles(0, i / 6 * math.pi * 2, 0) * CFrame.new(0, -big * 0.46, -big * 0.27) * CFrame.Angles(math.rad(-17), 0, 0)
		small(egg(m, "Petal", V(big * 0.4, big * 1.08, big * 0.1), petal, if i % 2 == 0 then color else color:Lerp(Color3.new(1, 1, 1), 0.16), smooth))
	end
	local heart = small(egg(m, "Flame", V(big * 0.24, big * 0.5, big * 0.24), top * CFrame.new(0, -big * 0.62, 0), Build.Flame, Enum.Material.Neon))
	if light then
		Build.glow(heart, 9 + big * 6, light, C(255, 214, 176))
	end
	return m
end

-- A bronze lantern on a cord, for places where a flower would be too much.
function Fairy.lantern(parent: Instance, at: Vector3, drop: number, big: number, light: number?): Model
	local m = swinging(parent, "Hanging", at, drop + big)
	local top, bronze = at - V(0, drop, 0), C(122, 84, 48)
	small(rod(m, "Cord", at, top, 0.07, C(70, 54, 42), Enum.Material.Fabric))
	small(egg(m, "Cap", V(big * 0.72, big * 0.4, big * 0.72), CFrame.new(top), bronze, metal))
	small(rod(m, "Glass", top - V(0, big * 0.1, 0), top - V(0, big * 0.9, 0), big * 0.52, C(236, 214, 170), Enum.Material.Glass)).Transparency = 0.6
	local flame = small(egg(m, "Flame", V(big * 0.2, big * 0.44, big * 0.2), CFrame.new(top - V(0, big * 0.52, 0)), Build.Flame, Enum.Material.Neon))
	for i = 0, 3 do
		local a = i / 4 * math.pi * 2 + 0.4
		local out = V(math.cos(a), 0, math.sin(a)) * big * 0.29
		small(rod(m, "Rib", top + out - V(0, big * 0.06, 0), top + out - V(0, big * 0.92, 0), 0.07, bronze, metal))
	end
	small(rod(m, "Base", top - V(0, big * 0.88, 0), top - V(0, big, 0), big * 0.68, bronze, metal))
	if light then
		Build.glow(flame, 9 + big * 6, light, C(255, 214, 176))
	end
	return m
end

function Fairy.toadstool(parent: Instance, at: CFrame, tall: number, color: Color3, glows: boolean?)
	local lean = at * CFrame.Angles(math.sin(at.X * 3) * 0.13, 0, math.cos(at.Z * 3) * 0.13)
	small(rod(parent, "Stalk", lean * V(0, -0.1, 0), lean * V(0, tall, 0), tall * 0.24, C(212, 200, 178), smooth))
	local wide = tall * 1.12
	local cap = small(egg(parent, "Cap", V(wide, tall * 0.56, wide), lean * CFrame.new(0, tall, 0), color, if glows then Enum.Material.Neon else smooth))
	if glows then
		cap.Transparency = 0.12
	else
		small(rod(parent, "Gills", lean * V(0, tall * 0.91, 0), lean * V(0, tall * 0.98, 0), wide * 0.92, C(204, 188, 160), smooth))
		for k = 0, if tall > 0.8 then 4 else 0 do
			small(ball(parent, "Spot", lean * V(math.cos(k * 1.9) * wide * 0.27, tall * 1.2, math.sin(k * 1.9) * wide * 0.27), wide * 0.13, C(224, 214, 198), smooth))
		end
	end
end

local GLOW = C(224, 112, 40) -- a lit window
-- A round disc that lies in the plane of a CFrame and looks along its -Z.
local function disc(m: Instance, name: string, at: CFrame, wide: number, thick: number, color: Color3, material: Enum.Material): any
	return small(rod(m, name, at * V(0, 0, thick / 2), at * V(0, 0, -thick / 2), wide, color, material))
end

-- A front door in the bark. at lies on the bark and looks away from the wood.
function Fairy.door(parent: Instance, at: CFrame, color: Color3)
	local m = Build.group(parent, "FairyDoor")
	disc(m, "Frame", at * CFrame.new(0, 1, -0.1), 2.3, 0.9, C(70, 52, 42), wood)
	disc(m, "Door", at * CFrame.new(0, 1, -0.2), 1.86, 0.84, color, wood)
	for _, x in { -0.45, 0, 0.45 } do
		small(part(m, "Groove", V(0.05, 1.5, 0.04), at * CFrame.new(x, 1, -0.63), color:Lerp(Color3.new(), 0.4), wood))
	end
	disc(m, "Pane", at * CFrame.new(0, 1.42, -0.64), 0.54, 0.06, GLOW, Enum.Material.Neon)
	small(ball(m, "Knob", at * V(0.55, 0.85, -0.7), 0.16, BRASS, metal))
	-- A shelf of bark to step out on, with moss at its edge and a lamp.
	local shelf = small(egg(m, "Step", V(3.6, 0.5, 2.6), at * CFrame.new(0, -0.18, -0.5), C(104, 80, 60), wood))
	home(shelf)
	for i = -2, 2 do
		small(egg(m, "Moss", V(0.9, 0.34, 0.7), at * CFrame.new(i * 0.72, -0.05, -1.45 + math.abs(i) * 0.3), MOSS, Enum.Material.LeafyGrass))
	end
	Fairy.toadstool(m, at * CFrame.new(-1.35, 0, -0.8), 0.7, C(116, 34, 30))
	Fairy.toadstool(m, at * CFrame.new(1.4, 0, -0.7), 0.5, C(46, 90, 84), true)
	-- An upstairs window, and a lantern on a hook between the two.
	local up = at * CFrame.new(1.5, 2.7, 0)
	disc(m, "Frame", up, 1.05, 0.7, C(70, 52, 42), wood)
	disc(m, "Pane", up * CFrame.new(0, 0, -0.08), 0.8, 0.62, GLOW, Enum.Material.Neon)
	small(part(m, "Bar", V(0.07, 0.8, 0.05), up * CFrame.new(0, 0, -0.41), C(70, 52, 42), wood))
	small(part(m, "Bar", V(0.8, 0.07, 0.05), up * CFrame.new(0, 0, -0.41), C(70, 52, 42), wood))
	small(rod(m, "Hook", at * V(-1.2, 2.7, 0.3), at * V(-1.2, 2.8, -1), 0.1, VINE, wood))
	Fairy.bell(m, at * V(-1.2, 2.8, -0.95), 0.2, 0.7, Fairy.Cream, 0.16)
end

-- An acorn somebody moved into. It hangs on a cord and turns its door to "look".
function Fairy.cottage(parent: Instance, from: Vector3, drop: number, look: Vector3, color: Color3): Model
	local m = swinging(parent, "Cottage", from, drop + 3)
	local at = from - V(0, drop, 0)
	local cf = CFrame.lookAt(at, V(look.X, at.Y, look.Z))
	small(rod(m, "Cord", from, at + V(0, 1.6, 0), 0.12, C(150, 124, 88), Enum.Material.Fabric))
	local body = small(egg(m, "Body", V(2.7, 3.2, 2.7), cf * CFrame.new(0, -0.6, 0), C(176, 126, 76), wood))
	home(body)
	small(egg(m, "Cap", V(3.5, 2, 3.5), cf * CFrame.new(0, 0.7, 0), color, Enum.Material.Pebble))
	small(egg(m, "Brim", V(3.7, 0.5, 3.7), cf * CFrame.new(0, 0.32, 0), color:Lerp(Color3.new(), 0.25), wood))
	small(rod(m, "Stem", cf * V(0, 1.4, 0), cf * V(0.15, 2.3, 0), 0.36, WALNUT, wood))
	disc(m, "Frame", cf * CFrame.new(0, -0.85, -1.2), 1.24, 0.34, C(70, 52, 42), wood)
	disc(m, "Door", cf * CFrame.new(0, -0.85, -1.26), 0.98, 0.32, Fairy.Sage:Lerp(C(60, 80, 60), 0.4), wood)
	small(ball(m, "Knob", cf * V(0.28, -0.9, -1.45), 0.1, BRASS, metal))
	for _, turn in { 62, -62, 180 } do
		local side = cf * CFrame.Angles(0, math.rad(turn), 0) * CFrame.new(0, -0.45, -1.28)
		disc(m, "Frame", side, 0.74, 0.2, C(70, 52, 42), wood)
		disc(m, "Pane", side * CFrame.new(0, 0, -0.04), 0.54, 0.2, GLOW, Enum.Material.Neon)
	end
	-- A round landing under it with a rope ladder.
	small(rod(m, "Landing", cf * V(0, -2.2, 0), cf * V(0, -2.02, 0), 4, C(140, 112, 82), wood))
	for i = 0, 3 do
		small(rod(m, "Rung", cf * V(-0.3, -2.6 - i * 0.55, -1.7), cf * V(0.3, -2.6 - i * 0.55, -1.7), 0.09, C(150, 124, 88), wood))
	end
	for _, x in { -0.3, 0.3 } do
		small(rod(m, "Rope", cf * V(x, -2.1, -1.7), cf * V(x, -4.5, -1.7), 0.06, C(158, 130, 92), Enum.Material.Fabric))
	end
	return m
end

-- A vine that hangs: tufts of wisteria on one stem, thinner toward its end, a bellflower at the tip now and then.
function Fairy.vine(parent: Instance, at: Vector3, long: number, random: Random, bell: boolean?)
	small(rod(parent, "Vine", at, at - V(0, long, 0), 0.14, VINE, wood))
	local y = 0
	while y < long - 0.6 do
		local tuft = math.min(random:NextNumber(2.2, 3.4), long - y + 0.8) * (1 - 0.3 * y / long)
		Forest.wisteria(parent, at - V(random:NextNumber(-0.25, 0.25), y, random:NextNumber(-0.25, 0.25)), tuft, random)
		y += tuft * 0.8
	end
	if bell then
		Fairy.bell(parent, at - V(0, long, 0), 0.5, 1, if random:NextNumber() < 0.5 then Fairy.Cream else Fairy.Dusk)
	end
end

return Fairy
