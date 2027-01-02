--!strict
-- Where everything in the great tree goes: branches, houses, bridges and stairs. Numbers only, so the tests can run it.
-- Points are { x, y, z } measured from the foot of the tree.
--
-- The branches grow by space colonization (Runions, Lane and Prusinkiewicz, 2007): points of light are scattered where
-- the crown should be, and wood grows toward the light nearest to it.
local TreePlan = {}

export type P = { number }
export type Node = { at: P, from: number, width: number, kids: number, weight: number }
export type House = { name: string, angle: number, far: number, y: number, back: number? }

TreePlan.Height, TreePlan.Radius, TreePlan.Strands = 372, 24, 7
TreePlan.Crown = { r = 228, y = 236, tall = 136 } -- the dome of leaves: how far it reaches, its middle, how far up and down from there
TreePlan.Split = 128.1 -- where the trunks part
-- The market square: a round deck with the trunk in its middle. Its boards lie in bands from ring to ring.
TreePlan.Ring = { y = 60, inner = 22.5, outer = 82, bands = { 22.5, 31.5, 44.5, 55, 68, 82 } }
-- Some avatars are twice as wide and tall as others, so the whole way up is eleven wide with fourteen free overhead.
TreePlan.Stair = { r = 38, wide = 11, hole = math.rad(40), land = 13.8 } -- the winding flight comes up through the second band
TreePlan.Deck = { side = 20, front = -15, back = 20 } -- of a house: x from -side to side, the front looks at the trunk
-- The library in the heart of the trunk, with its door on the side of the reading room. low and high are its floor and ceiling.
TreePlan.Heart = { angle = math.rad(47.7), low = 60, high = 86, gallery = 73, r = 15.6, upper = 13.8, open = 9.6 }
TreePlan.Falls = { x = 86, z = -119, r = 52, y = 50 } -- the falls, seen from the foot of the tree (Land.Falls)
TreePlan.Walk = -9 -- how far out on the porch the bridges between houses begin

local TAU = math.pi * 2
-- The first flight climbs between two roots, on the side people come from. The second winds up from there to the ring.
TreePlan.Foot = math.rad(25.7)
TreePlan.Landing = 16
local OPEN = TreePlan.Foot - math.rad(112) -- the stairs end here; the houses follow from it, so no limb crosses them
TreePlan.Open = OPEN
local FIFTH = TAU / 5
TreePlan.Houses = {
	{ name = "Hearth", angle = OPEN - math.rad(10), far = 138, y = 64 },
	{ name = "Tea", angle = OPEN - math.rad(10) + FIFTH, far = 138, y = 68 },
	{ name = "Books", angle = OPEN - math.rad(10) + FIFTH * 2, far = 139, y = 73 },
	{ name = "Dream", angle = OPEN - math.rad(10) + FIFTH * 3, far = 138, y = 70 },
	{ name = "Lookout", angle = OPEN - math.rad(10) + FIFTH * 4, far = 138, y = 66, back = 34 },
} :: { House }

-- How far the crown reaches at a height, from 0 to 1. y runs from -1 at its underside to 1 at its top: a round, broad dome.
function TreePlan.dome(y: number): number
	return if y > 0 then (1 - y) ^ 0.52 else math.sqrt(1 - y * y)
end

-- The trunk is this thick at a height, bark included.
function TreePlan.girth(y: number): number
	local t = math.clamp(y / TreePlan.Split, 0, 1)
	local R = TreePlan.Radius
	return R * (1 - 0.62 * t ^ 0.6) + R * (0.98 - 0.42 * t) / 2
end

-- A point beside a house: x to its right, z away from the trunk.
function TreePlan.beside(house: House, x: number, y: number, z: number): P
	local c, s = math.cos(house.angle), math.sin(house.angle)
	local r = house.far + z
	return { c * r + s * x, house.y + y, s * r - c * x }
end

-- The limb every house rests on.
-- One crosses over the stairs: it lies close under the boards there, and is thinner, so nobody's head comes near it.
function TreePlan.overStairs(house: House): boolean
	return (house.angle - TreePlan.Open) % (math.pi * 2) < TreePlan.Foot - TreePlan.Open
end
function TreePlan.limb(house: House): { P }
	local out: { P } = {}
	local up = if TreePlan.overStairs(house) then 1 else 0
	for _, p in {
		{ 11, 40 + up * 6 }, { 26, 48 + up * 5.4 }, { 46, 51 + up * 2.9 }, { 66, 52.4 + up * 1.5 }, { 86, 53.5 }, { house.far - 12, house.y - 6.2 }, -- under the square, then up to the house
		{ house.far + 20, house.y - (if house.back then 6.6 else 5) }, { house.far + 42, house.y + (if house.back then -6 else 1) }, { house.far + 62, house.y + (if house.back then 6 else 10) }, -- it stays under a long deck
	} do
		table.insert(out, { math.cos(house.angle) * p[1], p[2], math.sin(house.angle) * p[1] })
	end
	return out
end

-- Warm air beside the square, and the two lines people ride down. "from" and "to" are where hands hold the line.
TreePlan.Lift = { angle = math.rad(12), r = 89.5 }
export type Line = { from: P, x: number, z: number } -- x and z: where on the land it ends, measured from the foot of the tree
TreePlan.Lines = {
	{ from = { 79.5 * math.cos(math.rad(29)), TreePlan.Ring.y + 8, 79.5 * math.sin(math.rad(29)) }, x = 150, z = 78 }, -- to the fire
	{ from = TreePlan.beside(TreePlan.Houses[2], -19.4, 8, 12), x = 250, z = 86 }, -- to Santa's clearing
} :: { Line }

-- No wood and no leaves here: houses with their roofs, porches, bridges and the way round the trunk.
-- close: only the walls, the roof and the porch of a house count, so leaves may lie against them (Canopy.luau).
function TreePlan.taken(x: number, y: number, z: number, room: number, close: boolean?): boolean
	local flat = math.sqrt(x * x + z * z)
	if flat < 85 + room and y < TreePlan.Ring.y + 27 + room then
		return true
	end
	local lift = TreePlan.Lift
	if y < TreePlan.Ring.y + 34 and (x - math.cos(lift.angle) * lift.r) ^ 2 + (z - math.sin(lift.angle) * lift.r) ^ 2 < (8 + room) ^ 2 then
		return true
	end
	for _, line in TreePlan.Lines do
		local dx, dz = line.x - line.from[1], line.z - line.from[3]
		local t = math.clamp(((x - line.from[1]) * dx + (z - line.from[3]) * dz) / (dx * dx + dz * dz), 0, 1)
		local level = line.from[2] + (18 - line.from[2]) * t
		if (x - line.from[1] - dx * t) ^ 2 + (z - line.from[3] - dz * t) ^ 2 < (4 + room) ^ 2 and y > level - 12 - room and y < level + 4 + room then
			return true
		end
	end
	-- The hill with the falls, and the air in front of them.
	local fall = TreePlan.Falls
	if y < fall.y + 34 + room and (x - fall.x) ^ 2 + (z - fall.z) ^ 2 < (fall.r + room) ^ 2 then
		return true
	end
	for i, h in TreePlan.Houses do
		local c, s = math.cos(h.angle), math.sin(h.angle)
		local back = h.back or TreePlan.Deck.back
		local out, across = x * c + z * s - h.far, x * s - z * c
		if close then
			local inside = math.abs(across) < 15 and out > -4.5 and out < 18.5 and y < h.y + 27 - math.abs(across) * 1.03
			local porch = math.abs(across) < 20 + room and out > -16 - room and out < back + room and y > h.y - 2 - room and y < h.y + (if out < -3 or math.abs(across) > 15 then 11 else 0) + room
			if inside or porch then
				return true
			end
		elseif math.abs(across) < 20 + room and out > -16 - room and out < back + 1 + room and y > h.y - 2 - room and y < h.y + 29 + room then
			return true
		end
		local n = TreePlan.Houses[i % #TreePlan.Houses + 1]
		local a, b = TreePlan.beside(h, -TreePlan.Deck.side, 0, TreePlan.Walk), TreePlan.beside(n, TreePlan.Deck.side, 0, TreePlan.Walk)
		local dx, dz = b[1] - a[1], b[3] - a[3]
		local t = math.clamp(((x - a[1]) * dx + (z - a[3]) * dz) / (dx * dx + dz * dz), 0, 1)
		local away = math.sqrt((x - a[1] - dx * t) ^ 2 + (z - a[3] - dz * t) ^ 2)
		local level = a[2] + (b[2] - a[2]) * t
		if away < 3.5 + room and y > level - 4 - room and y < level + 9 + room then
			return true
		end
	end
	return false
end

-- Wood that reaches for the light. "random" gives a number from 0 to 1.
function TreePlan.grow(random: () -> number): { Node }
	local STEP, SEE, REACHED = 9.4, 92, 16.5
	local nodes: { Node } = {}
	local dirs: { P } = {}
	local function add(x: number, y: number, z: number, from: number, dx: number, dy: number, dz: number): number
		table.insert(nodes, { at = { x, y, z }, from = from, width = 0, kids = 0, weight = 0 })
		table.insert(dirs, { dx, dy, dz })
		return #nodes
	end
	-- It starts at the end of every trunk, and in the middle.
	local top = TreePlan.Split
	for s = 1, TreePlan.Strands do
		local a = s / TreePlan.Strands * TAU + 2.3
		local r = TreePlan.Radius * 0.38
		add(math.cos(a) * r, top, math.sin(a) * r, 0, math.cos(a), 0.9, math.sin(a))
	end
	add(0, top - 3, 0, 0, 0, 1, 0)
	-- Limbs that carry a house end in leaves of their own.
	for _, h in TreePlan.Houses do
		local limb = TreePlan.limb(h)
		local p, q = limb[#limb], limb[#limb - 1]
		add(p[1], p[2], p[3], 0, p[1] - q[1], p[2] - q[2], p[3] - q[3])
	end
	local lights: { P } = {}
	local trunks = #nodes - #TreePlan.Houses -- every light calls either the trunks or the limbs of the houses
	local function light(x: number, y: number, z: number, low: number)
		if not TreePlan.taken(x, y, z, 5) then
			table.insert(lights, { x, y, z, low })
		end
	end
	-- The crown is a wide dome, fuller toward its skin than in its heart.
	while #lights < 1350 do
		local x, y, z = random() * 2 - 1, random() * 2 - 1, random() * 2 - 1
		local d = math.sqrt(x * x + y * y + z * z)
		if d < 1 and d > 0.4 and y > -0.62 and math.sqrt(x * x + z * z) < TreePlan.dome(y) and random() < 0.35 + d * 0.65 then
			local bump = 0.93 + 0.07 * math.sin(math.atan2(z, x) * 5 + y * 3)
			local crown = TreePlan.Crown
			light(x * crown.r * bump, crown.y + y * crown.tall * bump, z * crown.r * bump, 0)
		end
	end
	-- And a skirt of leaves hangs round the houses, so they sit inside the tree and not under it.
	while #lights < 1800 do
		local a, r = random() * TAU, 148 + random() * 58
		light(math.cos(a) * r, 84 + random() * 48, math.sin(a) * r, 1)
	end
	local kin: { number } = {}
	for n = 1, #nodes do
		kin[n] = if n > trunks then 1 else 0
	end
	local near: { number }, far: { number } = {}, {}
	local function look(from: number)
		for i, l in lights do
			for n = from, #nodes do
				local p = nodes[n].at
				local d = (l[1] - p[1]) ^ 2 + (l[2] - p[2]) ^ 2 + (l[3] - p[3]) ^ 2
				if kin[n] == l[4] and d < (far[i] or math.huge) then
					near[i], far[i] = n, d
				end
			end
		end
	end
	look(1)
	for _ = 1, 90 do
		local pull: { [number]: P } = {}
		for i, l in lights do
			if far[i] < SEE * SEE then
				local p, d = nodes[near[i]].at, math.sqrt(far[i]) + 1e-3
				local sum = pull[near[i]] or { 0, 0, 0 }
				pull[near[i]] = { sum[1] + (l[1] - p[1]) / d, sum[2] + (l[2] - p[2]) / d, sum[3] + (l[3] - p[3]) / d }
			end
		end
		local before = #nodes + 1
		local order = {}
		for n in pull do
			table.insert(order, n)
		end
		table.sort(order)
		for _, n in order do
			local sum, was, p = pull[n], dirs[n], nodes[n].at
			local long = math.sqrt(sum[1] ^ 2 + sum[2] ^ 2 + sum[3] ^ 2) + 1e-3
			-- Wood keeps some of its old direction, so limbs curve.
			local keep = if kin[n] == 1 then 0.35 else 0.75
			local x = sum[1] / long + was[1] * keep + (random() - 0.5) * 0.5
			local y = sum[2] / long + was[2] * keep + (random() - 0.5) * 0.4 + 0.08
			local z = sum[3] / long + was[3] * keep + (random() - 0.5) * 0.5
			local size = math.sqrt(x * x + y * y + z * z) + 1e-3
			x, y, z = x / size, y / size, z / size
			local ax, ay, az = p[1] + x * STEP, p[2] + y * STEP, p[3] + z * STEP
			if nodes[n].kids < 3 and not TreePlan.taken(ax, ay, az, 2) then
				nodes[n].kids += 1
				kin[add(ax, ay, az, n, x, y, z)] = kin[n]
			end
		end
		if #nodes < before or #nodes > 2300 then
			break
		end
		look(before)
		for i = #lights, 1, -1 do
			if far[i] < REACHED * REACHED then
				local last = #lights
				lights[i], near[i], far[i] = lights[last], near[last], far[last]
				lights[last], near[last], far[last] = nil :: any, nil :: any, nil :: any
			end
		end
	end
	-- A limb is as thick as what it carries (Leonardo's rule).
	for n = #nodes, 1, -1 do
		local node = nodes[n]
		node.weight = math.max(node.weight, 1)
		if node.from > 0 then
			nodes[node.from].weight += node.weight
		end
	end
	for n, node in nodes do
		node.width = math.min(0.55 + 1.2 * (node.weight - 1) ^ 0.62, if kin[n] == 1 then 3.6 else 12)
	end
	for _, node in nodes do
		node.kids = 0
	end
	for _, node in nodes do
		if node.from > 0 then
			nodes[node.from].kids += 1
		end
	end
	return nodes
end

-- The same numbers every time, so everybody finds the same tree.
function TreePlan.dice(seed: number): () -> number
	return function()
		seed = seed * 16807 % 2147483647
		return seed / 2147483647
	end
end

return TreePlan
