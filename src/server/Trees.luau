--!strict
-- Trees made of several trunks twisted together, like the old drawings of Yggdrasil.
local CollectionService = game:GetService("CollectionService")
local Build = require(script.Parent.Build)
local Forest = require(script.Parent.Forest)

local Trees = {}

export type Shape = {
	height: number,
	trunk: number, -- how far the trunks stand from the middle at the ground
	strands: number,
	leaves: number, -- how many branch ends carry a crown, from 0 to 1
	seed: number,
	lights: number?, -- hang this many lights in the crown
	veins: boolean?,
}

function Trees.grow(parent: Instance, x: number, z: number, shape: Shape): Model
	local random = Random.new(shape.seed)
	local tree = Build.group(parent, "Tree")
	local base = Build.ground(x, z)
	local H, R = shape.height, shape.trunk
	local ends: { Vector3 } = {}

	local function wood(a: Vector3, b: Vector3, width: number)
		local shade = Color3.fromRGB(186, 172, 160):Lerp(Color3.fromRGB(140, 130, 128), random:NextNumber())
		local limb = Build.rod(tree, "Wood", a, b, width, shade, Enum.Material.Wood)
		local knot = Build.ball(tree, "Wood", b, width * 0.99, shade, Enum.Material.Wood)
		limb.MaterialVariant, knot.MaterialVariant = "Bark", "Bark"
		local solid = width > 1.6
		limb.CanCollide, knot.CanCollide = solid, solid
		knot.CastShadow = false
	end

	local function leaves(at: Vector3)
		if shape.leaves >= 1 or random:NextNumber() < shape.leaves then
			Forest.crown(tree, at, H * random:NextNumber(0.17, 0.23), random)
		end
	end

	local function branch(from: Vector3, direction: Vector3, length: number, width: number, depth: number)
		-- Two pieces, so a limb bends on its way out.
		local middle = from + direction * length * 0.5
		local bent = (direction + Vector3.new(0, 0.28, 0) + random:NextUnitVector() * 0.2).Unit
		local tip = middle + bent * length * 0.5
		wood(from, middle, width)
		wood(middle, tip, width * 0.82)
		if depth == 0 then
			leaves(tip)
			table.insert(ends, tip)
			return
		end
		local flat = Vector3.new(bent.X, 0, bent.Z).Unit
		local across = Vector3.new(-flat.Z, 0, flat.X)
		for _, side in { -0.95, 0.05, 0.95 } do
			local out = (bent * 0.7 + across * (side + random:NextNumber(-0.2, 0.2)) + Vector3.new(0, random:NextNumber(-0.1, 0.35), 0)).Unit
			branch(tip, out, length * random:NextNumber(0.58, 0.76), width * 0.58, depth - 1)
		end
	end

	for s = 1, shape.strands do
		local start = s / shape.strands * math.pi * 2 + random:NextNumber(-0.15, 0.15)
		local function twist(t: number): Vector3
			local angle = start + t * 2.3
			local r = R * (1 - 0.62 * t ^ 0.6)
			return Vector3.new(x + math.cos(angle) * r, base.Y + t * H * 0.42, z + math.sin(angle) * r)
		end
		local pieces = 8
		-- A point on the bark, so one line of light can run unbroken up the trunk.
		local function bark(i: number): Vector3
			local p = twist(i / pieces)
			return p + Vector3.new(p.X - x, 0, p.Z - z).Unit * R * (0.98 - 0.42 * i / pieces) * 0.52
		end
		for i = 1, pieces do
			local a, b = twist((i - 1) / pieces), twist(i / pieces)
			wood(a, b, R * (0.98 - 0.42 * i / pieces))
			if shape.veins and i > 1 then
				local vein = Build.rod(tree, "Vein", bark(i - 1), bark(i), 0.42 - 0.03 * i, Color3.fromRGB(120, 214, 226), Enum.Material.Neon)
				vein.CanCollide = false
				vein.CastShadow = false
				vein.Transparency = 0.25
			end
		end

		-- The same trunk carries on under the ground line as a root.
		local last = twist(0)
		local bend = random:NextNumber(-0.25, 0.25)
		for j = 1, 6 do
			local angle = start + bend * j
			local r = R * (1 + j * 0.62)
			local rx, rz = x + math.cos(angle) * r, z + math.sin(angle) * r
			local lift = R * 0.75 * (1 - j / 6) ^ 1.6
			local here = Build.ground(rx, rz) + Vector3.new(0, lift - (if j == 6 then 1.5 else 0), 0)
			wood(last, here, R * (0.82 - 0.12 * j))
			last = here
		end

		local top = twist(1)
		local out = Vector3.new(math.cos(start + 2.3), random:NextNumber(0.5, 0.85), math.sin(start + 2.3)).Unit
		branch(top, out, H * 0.25, R * 0.5, 2)
	end
	-- One leader goes straight up and closes the crown.
	branch(Vector3.new(x, base.Y + H * 0.4, z), Vector3.new(0.08, 1, 0.05).Unit, H * 0.3, R * 0.6, 2)

	if shape.lights then
		random:Shuffle(ends)
		for i = 1, math.min(shape.lights, #ends) do
			local long = random:NextNumber(4, 15)
			local from = ends[i]
			local cord = Build.rod(tree, "Cord", from, from - Vector3.new(0, long, 0), 0.08, Build.Iron, Enum.Material.Fabric)
			cord.CanCollide = false
			cord.CastShadow = false
			local bulb = Build.ball(tree, "TreeLight", from - Vector3.new(0, long + 0.7, 0), 1.7, Build.Flame, Enum.Material.Glass)
			bulb.CanCollide = false
			bulb.CastShadow = false
			bulb:SetAttribute("Order", i)
			if i % 4 == 0 then
				Build.glow(bulb, 34, 1.1, Build.Warm).Enabled = false
			end
			CollectionService:AddTag(bulb, "TreeLight")
		end
	end
	return tree
end

return Trees
