--!strict
-- The trees of these woods: a stout round stem, a few bare boughs that leave it half way up and bend once like an elbow,
-- and long feathered leaves that hang over in open clouds, dark below and olive where the sun lies on them. Bark, leaves
-- and wood are our own (drawn and grown by dev/trees). Each kind is put together once and then only copied.
local Models = game:GetService("ServerStorage"):WaitForChild("Nature")
local Shapes = require(script.Parent.Shapes)

local Elder = {}
local V = Vector3.new
local RGB = Color3.fromRGB

-- "room": how near another tree may stand. "share": how common it is. "shades": of its leaves below, between and on top.
type Look = { room: number, share: number, shades: { Color3 }, bark: Color3, falls: Color3, leaf: string? }
local DARK = { RGB(97, 115, 76), RGB(118, 136, 82), RGB(141, 155, 91) }
local OLIVE = { RGB(111, 118, 72), RGB(136, 140, 79), RGB(161, 161, 89) }
local WARM, GREY = RGB(214, 198, 182), RGB(190, 184, 176)
local LOOKS: { Look } = {
	{ room = 14.5, share = 4, shades = DARK, bark = WARM, falls = RGB(74, 82, 46) }, -- a straight stem and five arms
	{ room = 16, share = 2, shades = DARK, bark = GREY, falls = RGB(70, 80, 46) }, -- two stems from one foot
	{ room = 13.5, share = 3, shades = OLIVE, bark = WARM, falls = RGB(92, 92, 48) }, -- leans and comes back
	{ room = 12.5, share = 3, shades = DARK, bark = WARM, falls = RGB(74, 84, 48) }, -- the tall one
	{ room = 16, share = 2, shades = OLIVE, bark = GREY, falls = RGB(90, 92, 48) }, -- low and wide
	{ room = 11, share = 1, shades = { RGB(226, 138, 62), RGB(240, 164, 72), RGB(250, 190, 88) }, bark = GREY, falls = RGB(206, 112, 48) }, -- small, turned to autumn
	{ room = 9, share = 2, shades = OLIVE, bark = WARM, falls = RGB(104, 112, 56) }, -- young
	{ room = 15, share = 0, shades = { RGB(236, 226, 226), RGB(246, 246, 240), RGB(255, 255, 250) }, bark = GREY, falls = RGB(244, 176, 196), leaf = "Cherry" }, -- in blossom: three in all the land
}
Elder.Kinds = #LOOKS
Elder.Young, Elder.Blossom = 7, 8

function Elder.room(kind: number): number
	return LOOKS[kind].room
end
function Elder.height(kind: number, random: Random): number
	return random:NextNumber(Shapes[kind].low, Shapes[kind].high)
end
function Elder.pick(random: Random): number
	local all = 0
	for _, l in LOOKS do
		all += l.share
	end
	local n = random:NextNumber() * all
	for i, l in LOOKS do
		n -= l.share
		if n < 0 then
			return i
		end
	end
	return 1
end

local function still(p: BasePart)
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
end

function Elder.make(kind: number): Model
	local look, shape = LOOKS[kind], Shapes[kind]
	local m = Instance.new("Model")
	m.Name = "Elder" .. kind
	m.WorldPivot = CFrame.new()
	m:SetAttribute("Kind", "tree")
	m:SetAttribute("Tall", shape.tall)
	m:SetAttribute("Wide", shape.wide)
	m:SetAttribute("Leaf", look.falls)

	local trunk = ((Models:FindFirstChild("Wood" .. kind) :: Model):FindFirstChild("Trunk") :: MeshPart):Clone()
	trunk.Size = V(shape.size[1], shape.size[2], shape.size[3])
	trunk.CFrame = CFrame.new(shape.mid[1], shape.mid[2], shape.mid[3])
	still(trunk)
	local bark = trunk:FindFirstChildOfClass("SurfaceAppearance") :: any
	bark.Color = look.bark
	trunk.Parent = m

	for i, l in shape.leaves do
		local from = (Models:FindFirstChild(look.leaf or (if i % 2 == 1 then "SprayA" else "SprayB")) :: Model):FindFirstChild("Leaves") :: MeshPart
		local p = from:Clone()
		p.Name = "Leaves"
		p.Size = V(l[4], l[4] * 0.74, l[5])
		p.CFrame = CFrame.new(l[1], l[2], l[3]) * CFrame.Angles(math.sin(l[7] * 5) * 0.22, l[7], math.cos(l[7] * 7) * 0.22)
		still(p)
		local skin = p:FindFirstChildOfClass("SurfaceAppearance") :: any
		skin.Color = look.shades[l[6]]
		-- Weak phones leave some of the lowest clouds out from a distance (Ease.luau).
		local more = l[6] == 1 and i % 3 == 0
		p:SetAttribute("More", more)
		p.CastShadow = not more
		p.Parent = m
	end
	return m
end

return Elder
