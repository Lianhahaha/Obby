--!strict
-- Where everything in the great tree goes: branches, houses, bridges and stairs. Numbers only, so the tests can run it.
-- Points are { x, y, z } measured from the foot of the tree.
--
-- The branches grow by space colonization (Runions, Lane and Prusinkiewicz, 2007): points of light are scattered where
-- the crown should be, and wood grows toward the light nearest to it. dsforza96/tree-gen (MIT) helped to understand it.
local TreePlan = {}

export type P = { number }
export type Node = { at: P, from: number, width: number, kids: number, weight: number }
export type House = { name: string, angle: number, far: number, y: number }

TreePlan.Height, TreePlan.Radius, TreePlan.Strands = 185, 15, 7
TreePlan.Split = 0.42 * 185 -- where the trunks part
TreePlan.Ring = { y = 50, inner = 12.6, outer = 24, narrow = 19.6, pieces = 24 }
TreePlan.Deck = { side = 11, front = -9, back = 11 } -- of a house: x from -side to side, the front looks at the trunk
TreePlan.Walk = -5.6 -- how far out on the porch the bridges between houses begin

local TAU = math.pi * 2
-- The first flight climbs between two roots, on the side people come from. The second winds up from there to the ring.
TreePlan.Foot = math.rad(25.7)
TreePlan.Landing = 14
local OPEN = TreePlan.Foot - math.rad(112) -- the stairs end here; the houses follow from it, so no limb crosses them
TreePlan.Open = OPEN
local FIFTH = TAU / 5
TreePlan.Houses = {
	{ name = "Hearth", angle = OPEN - math.rad(10), far = 47, y = 54 },
	{ name = "Tea", angle = OPEN - math.rad(10) + FIFTH, far = 46, y = 60 },
	{ name = "Books", angle = OPEN - math.rad(10) + FIFTH * 2, far = 48, y = 66 },
	{ name = "Dream", angle = OPEN - math.rad(10) + FIFTH * 3, far = 46, y = 62 },
	{ name = "Lookout", angle = OPEN - math.rad(10) + FIFTH * 4, far = 46, y = 57 },
} :: { House }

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
function TreePlan.limb(house: House): { P }
	local out: { P } = {}
	for _, p in {
		{ 7, math.min(house.y - 22, 34) }, { 16, math.min(house.y - 16, 41) }, { 27, math.min(house.y - 9.5, 45) }, { house.far - 6, house.y - 4.4 },
		{ house.far + 12, house.y - 3.2 }, { house.far + 23, house.y + 0.5 }, { house.far + 32, house.y + 5 },
	} do
		table.insert(out, { math.cos(house.angle) * p[1], p[2], math.sin(house.angle) * p[1] })
	end
	return out
end

-- No wood and no leaves here: houses with their roofs, porches, bridges and the way round the trunk.
function TreePlan.taken(x: number, y: number, z: number, room: number): boolean
	local flat = math.sqrt(x * x + z * z)
	if flat < 27 + room and y < TreePlan.Ring.y + 12 + room then
		return true
	end
	for i, h in TreePlan.Houses do
		local c, s = math.cos(h.angle), math.sin(h.angle)
		local out, across = x * c + z * s - h.far, x * s - z * c
		if math.abs(across) < 11 + room and out > -10 - room and out < 12 + room and y > h.y - 2 - room and y < h.y + 19 + room then
			return true
		end
		local n = TreePlan.Houses[i % #TreePlan.Houses + 1]
		local a, b = TreePlan.beside(h, -11, 0, TreePlan.Walk), TreePlan.beside(n, 11, 0, TreePlan.Walk)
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
	local STEP, SEE, REACHED = 5.2, 46, 9.5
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
	while #lights < 620 do
		local x, y, z = random() * 2 - 1, random() * 2 - 1, random() * 2 - 1
		local d = math.sqrt(x * x + y * y + z * z)
		if d < 1 and d > 0.4 and y > -0.62 and random() < 0.35 + d * 0.65 then
			local bump = 0.86 + 0.14 * math.sin(math.atan2(z, x) * 5 + y * 3)
			light(x * 92 * bump, 124 + y * 66 * bump, z * 92 * bump, 0)
		end
	end
	-- And a skirt of leaves hangs round the houses, so they sit inside the tree and not under it.
	while #lights < 840 do
		local a, r = random() * TAU, 64 + random() * 34
		light(math.cos(a) * r, 56 + random() * 26, math.sin(a) * r, 1)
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
		if #nodes < before or #nodes > 1000 then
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
		node.width = math.min(0.42 + 0.95 * (node.weight - 1) ^ 0.62, if kin[n] == 1 then 2.8 else 7.6)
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
