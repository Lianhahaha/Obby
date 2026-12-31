--!strict
-- The great tree: seven trunks twisted into one, limbs that grew toward the light (TreePlan.luau), and a small village in it.
local CollectionService = game:GetService("CollectionService")
local Build = require(script.Parent.Build)
local Cabin = require(script.Parent.Cabin)
local Forest = require(script.Parent.Forest)
local Heart = require(script.Parent.Heart)
local Rooms = require(script.Parent.Rooms)
local Dress = require(script.Parent.Dress)
local Square = require(script.Parent.Square)
local Plan = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").TreePlan)

local WorldTree = {}
local V = Vector3.new
local part, rod, ball, egg = Build.part, Build.rod, Build.ball, Build.egg
local TIMBER, PALE, ROPE = Color3.fromRGB(90, 74, 62), Color3.fromRGB(130, 112, 94), Color3.fromRGB(158, 130, 92)
local HONEY = Color3.fromRGB(176, 146, 112)
local wood, planks = Enum.Material.Wood, Enum.Material.WoodPlanks

local function still(p: BasePart): any
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	return p
end

-- ── Wood and leaves ─────────────────────────────────────────────────────────
local function timber(tree: Instance, base: Vector3, random: Random)
	local R, H = Plan.Radius, Plan.Split
	local function bark(parent: Instance, a: Vector3, b: Vector3, width: number, solid: boolean, name: string?, flat: boolean?): Part
		local shade = Color3.fromRGB(186, 172, 160):Lerp(Color3.fromRGB(140, 130, 128), random:NextNumber())
		local limb = rod(parent, name or "Wood", a, b, width, shade, wood)
		limb.MaterialVariant = "Bark"
		limb.CanCollide = solid
		if width > 1.3 and not flat then
			local knot = ball(parent, name or "Wood", b, width * 0.95, shade, wood)
			knot.MaterialVariant = "Bark"
			knot.CanCollide, knot.CastShadow = solid, false
		end
		return limb
	end

	-- The trunks, each running on into a root.
	for s = 1, Plan.Strands do
		local start = s / Plan.Strands * math.pi * 2
		local function twist(t: number): Vector3
			local angle = start + t * 2.3
			local r = R * (1 - 0.62 * t ^ 0.6)
			return base + V(math.cos(angle) * r, t * H, math.sin(angle) * r)
		end
		for i = 1, 10 do
			-- The library stands where the seventh and eighth pieces would be (Heart.luau builds a wall round it).
			if i <= 4 or i > 7 then
				bark(tree, twist((i - 1) / 10), twist(i / 10), R * (0.98 - 0.42 * i / 10), true, nil, i == 4)
				if i == 4 then
					-- A smaller joint here: a full one would come up through the floor of the library.
					local knot = ball(tree, "Wood", twist(0.4), R * 0.715, Color3.fromRGB(160, 148, 142), wood)
					knot.MaterialVariant, knot.CastShadow = "Bark", false
				end
			elseif i == 5 then
				bark(tree, twist(0.4), twist((Plan.Heart.low - 6.4) / H), R * 0.77, true, nil, true)
			end
			-- Thinner stems run up between the trunks, so the outline is never smooth.
			local a, b = (i - 1) / 10, i / 10
			local turn = 0.42
			local function vine(t: number): Vector3
				local angle = start + turn + t * 2.6 + math.sin(t * 9 + s) * 0.08
				local r = R * (1 - 0.62 * t ^ 0.6) + R * (0.98 - 0.42 * t) * 0.36
				return base + V(math.cos(angle) * r, t * H, math.sin(angle) * r)
			end
			if i >= 5 and i <= 6 and math.abs((start + turn + (a + b) / 2 * 2.6 - Plan.Heart.angle + math.pi) % (math.pi * 2) - math.pi) < 0.42 then
				continue -- not across the door
			end
			bark(tree, vine(a), vine(b), 3.3 - i * 0.14 + random:NextNumber(-0.2, 0.2), false)
		end
		-- The stairs stand between the last root and the first, so those two keep to their own side.
		local bend = if s == Plan.Strands then -0.05 elseif s == 1 then 0.05 else random:NextNumber(-0.16, 0.16)
		local last = twist(0)
		for j = 1, 13 do
			local angle = start + bend * j * 0.62
			local r = R * (1 + j * 0.21)
			local x, z = base.X + math.cos(angle) * r, base.Z + math.sin(angle) * r
			local here = Build.ground(x, z) + V(0, R * 0.72 * (1 - j / 13) ^ 1.7 - (if j == 13 then 1.2 else 0), 0)
			bark(tree, last, here, R * (0.8 - 0.055 * j), true)
			if j == 6 or j == 9 then
				-- Side roots.
				local out = angle + (if j == 6 then 0.5 else -0.55)
				local far = V(here.X + math.cos(out) * 19, 0, here.Z + math.sin(out) * 19)
				if math.abs(math.atan2(far.Z - base.Z, far.X - base.X) - Plan.Foot) > 0.24 then
					bark(tree, here, Build.ground(far.X, far.Z) - V(0, 1, 0), R * 0.2, true)
				end
			end
			-- Moss lies along the back of the root, in many small pads.
			local width = R * (0.8 - 0.055 * j)
			local along = CFrame.lookAt(here, last)
			for _ = 1, if j > 1 and j < 11 then 5 else 0 do
				local turn = random:NextNumber(-0.7, 0.7)
				local pad = along * CFrame.new(0, 0, -random:NextNumber(0, 4.6)) * CFrame.Angles(0, 0, turn) * CFrame.new(0, width * 0.5 - 0.12, 0)
				still(egg(tree, "Moss", V(random:NextNumber(1.4, 4), random:NextNumber(0.4, 0.9), random:NextNumber(1.8, 4.8)), pad, Color3.fromRGB(70, 90, 46):Lerp(Color3.fromRGB(104, 116, 58), random:NextNumber()), Enum.Material.LeafyGrass)).CastShadow = false
			end
			last = here
		end
	end

	-- Great buttresses lean on the trunk under the square, wherever nobody climbs.
	local free = Plan.Foot + 0.42
	for i = 0, 6 do
		local a = free + (math.pi * 2 - (Plan.Foot - Plan.Open) - 0.62) * i / 6
		local before: Vector3? = nil
		for j, p in { { 17, 47, 9 }, { 25, 33, 10 }, { 34, 21, 9.4 }, { 45, 11.5, 8 }, { 58, 5, 6.4 }, { 74, 0.6, 4.6 }, { 90, -2.4, 3 } } do
			local turn = a + math.sin(j * 1.3 + i * 2) * 0.035 * j
			local x, z = base.X + math.cos(turn) * p[1], base.Z + math.sin(turn) * p[1]
			local here = V(x, if j > 4 then Build.ground(x, z).Y + p[2] else base.Y + p[2], z)
			if before then
				bark(tree, before, here, p[3], true)
			end
			before = here
		end
	end

	Heart.build(tree, base, bark)

	-- Limbs under the houses.
	for _, h in Plan.Houses do
		local limb = Plan.limb(h)
		for i = 2, #limb do
			local a, b = limb[i - 1], limb[i]
			bark(tree, base + V(a[1], a[2], a[3]), base + V(b[1], b[2], b[3]), ({ 0, 12, 11, 10, 9, 7.8, 6.6, 5.4, 4.4 })[i], true)
		end
	end

	-- The crown. Its outer twigs hang together in boughs, and every bough swings by itself.
	local nodes = Plan.grow(Plan.dice(5))
	local function at(n: number): Vector3
		local p = nodes[n].at
		return base + V(p[1], p[2], p[3])
	end
	local size: { number }, bough: { [number]: Model } = {}, {}
	for n in nodes do
		size[n] = 1
	end
	for n = #nodes, 1, -1 do
		if nodes[n].from > 0 then
			size[nodes[n].from] += size[n]
		end
	end
	local ends: { Vector3 } = {}
	for n, node in nodes do
		if node.from == 0 then
			continue
		end
		local from = node.from
		local group = bough[from]
		if not group and size[n] <= 9 and node.weight <= 3 then
			group = Instance.new("Model")
			group.Name = "Bough"
			group.WorldPivot = CFrame.new(at(from))
			group:SetAttribute("Kind", "crown")
			group:SetAttribute("Tall", 12 + size[n] * 1.6)
			group:SetAttribute("Leaf", Color3.fromRGB(104, 122, 58))
			CollectionService:AddTag(group, "Sway")
			group.Parent = tree
		end
		bough[n] = group
		local p = at(n)
		if group then
			local twig = bark(group, at(from), p, math.min(node.width, 1.7), false, "Twig")
			twig.CanTouch, twig.CanQuery, twig.CastShadow = false, false, false
		else
			bark(tree, at(from), p, node.width, node.width > 1.6)
		end
		-- Leaves sit on young wood only, bigger where a twig ends.
		local across = if node.kids == 0 then random:NextNumber(30, 43) elseif group and random:NextNumber() < 0.6 then random:NextNumber(20, 30) else 0
		if across > 0 and not Plan.taken(node.at[1], node.at[2], node.at[3], across * 0.2) then
			Forest.spray(group or tree, p, across, random)
		end
		if node.kids == 0 then
			table.insert(ends, p)
		end
	end

	-- Behind them stand clouds of leaves: one shell under the skin of the crown, and a few in its heart.
	local crown = Plan.Crown
	for i = 1, 146 do
		local heart = i > 118
		local y = 1 - (i - 0.5) / 118 * 1.46
		if heart then
			y = random:NextNumber(-0.1, 0.8)
		end
		local flat, turn = Plan.dome(math.clamp(y, -1, 1)), i * 2.39996
		local far = if heart then random:NextNumber(0.25, 0.5) else random:NextNumber(0.76, 0.87)
		local bump = 0.93 + 0.07 * math.sin(turn * 5 + y * 3)
		local x, z = math.cos(turn) * flat * crown.r * far * bump, math.sin(turn) * flat * crown.r * far * bump
		local up = crown.y + y * crown.tall * far * 1.02
		local across = random:NextNumber(66, 92)
		-- It must not hang into the village.
		if not Plan.taken(x, up - across * 0.36, z, 6) and up - across * 0.4 > 112 then
			Forest.cloud(tree, base + V(x, up, z), across, random)
		end
	end

	-- Lamps that people light by bringing gifts (Progress.luau, Sky.luau). They hang on cords and swing.
	random:Shuffle(ends)
	local hung = 0
	for _, from in ends do
		local long = random:NextNumber(5, 22)
		local p = from - base
		if hung < 120 and not Plan.taken(p.X, p.Y - long, p.Z, 3) then
			hung += 1
			local m = Instance.new("Model")
			m.Name = "Hanging"
			still(rod(m, "Cord", from, from - V(0, long, 0), 0.08, Build.Iron, Enum.Material.Fabric)).CastShadow = false
			local bulb = still(ball(m, "TreeLight", from - V(0, long + 0.7, 0), 1.5, Build.Flame, Enum.Material.Glass))
			bulb.CastShadow = false
			bulb:SetAttribute("Order", hung)
			if hung % 4 == 0 then
				Build.glow(bulb, 34, 1.1, Build.Warm).Enabled = false
			end
			CollectionService:AddTag(bulb, "TreeLight")
			m.WorldPivot = CFrame.new(from)
			m:SetAttribute("Kind", "hang")
			m:SetAttribute("Tall", long + 1)
			CollectionService:AddTag(m, "Sway")
			m.Parent = tree
		end
	end

	-- Ferns and small things that like the shade between the roots.
	for i = 1, 74 do
		local a, r = random:NextNumber(0, 6.283), random:NextNumber(38, 100)
		if math.abs((a - Plan.Foot + math.pi) % (2 * math.pi) - math.pi) > 0.2 then
			Forest.put(tree, ({ "Fern", "FernTall", "Fern", "Clover", "Laurel" })[i % 5 + 1], CFrame.new(Build.ground(base.X + math.cos(a) * r, base.Z + math.sin(a) * r) - V(0, 0.2, 0)) * CFrame.Angles(0, a * 7, 0), random:NextNumber(1.8, 3.6))
		end
	end
end

-- ── Decks, rails, stairs ────────────────────────────────────────────────────
-- Posts with two ropes that sag between them. Nobody walks through, but anybody can jump over.
local function rail(m: Instance, points: { Vector3 }, lamp: boolean?)
	for i, p in points do
		still(rod(m, "Post", p - V(0, 0.8, 0), p + V(0, 3.5, 0), 0.42, TIMBER, wood))
		still(rod(m, "Knob", p + V(0, 3.45, 0), p + V(0, 3.62, 0), 0.6, PALE, wood))
		local q = points[i + 1]
		if q then
			for _, y in { 3.2, 1.8 } do
				local last = p + V(0, y, 0)
				for k = 1, 4 do
					local t = k / 4
					local here = p:Lerp(q, t) + V(0, y - 0.3 * 4 * t * (1 - t), 0)
					still(rod(m, "Rope", last, here, 0.17, ROPE, Enum.Material.Fabric)).CastShadow = false
					last = here
				end
			end
			-- Taller than the rail: a character steps over whatever is lower than its legs, and some have very long legs.
			local wall = part(m, "Guard", V(0.3, 6.6, (q - p).Magnitude), CFrame.lookAt(p:Lerp(q, 0.5) + V(0, 3.2, 0), q + V(0, 3.2, 0)), PALE, wood)
			wall.Transparency, wall.CastShadow, wall.CanQuery = 1, false, false
		end
	end
end

local function boards(m: Instance, cf: CFrame, wide: number, deep: number, random: Random)
	local count = math.floor(deep / 1.15)
	for i = 0, count - 1 do
		local z = -deep / 2 + (i + 0.5) * deep / count
		part(m, "Board", V(wide + random:NextNumber(-0.25, 0.25), 0.32, deep / count - 0.06), cf * CFrame.new(0, -0.16 + random:NextNumber(-0.02, 0.02), z), PALE:Lerp(TIMBER, random:NextNumber(0, 0.7)), wood)
	end
	for _, x in { -wide * 0.4, 0, wide * 0.4 } do
		still(part(m, "Joist", V(0.6, 0.7, deep), cf * CFrame.new(x, -0.66, 0), TIMBER, wood))
	end
end

local function around(base: Vector3): (number, number, number) -> Vector3
	return function(angle: number, r: number, y: number): Vector3
		return base + V(math.cos(angle) * r, y, math.sin(angle) * r)
	end
end

-- Where the outer rail of the square is open: at every bridge, at the warm air and at the line to the fire.
local function gaps(): { { number } }
	local ring = Plan.Ring
	local list = { { Plan.Lift.angle, 5.4 / ring.outer }, { math.atan2(Plan.Lines[1].from[3], Plan.Lines[1].from[1]), 2.6 / ring.outer } }
	for _, h in Plan.Houses do
		table.insert(list, { h.angle, 2.9 / ring.outer })
	end
	local first = list[1][1]
	for _, g in list do
		g[1] = first + (g[1] - first) % (math.pi * 2)
	end
	table.sort(list, function(a: { number }, b: { number }): boolean
		return a[1] < b[1]
	end)
	return list
end

local function ringAndStairs(m: Instance, base: Vector3, random: Random)
	local ring, stair = Plan.Ring, Plan.Stair
	local on = around(base)
	local TAU = math.pi * 2
	local function inHole(angle: number): boolean
		return (angle - Plan.Open) % TAU < stair.hole
	end
	-- Boards in four bands, each laid the other way round in tone, with a curved plank where two bands meet.
	for b = 1, #ring.bands - 1 do
		local near, far = ring.bands[b], ring.bands[b + 1]
		local count = math.floor(TAU * far / 2.7)
		for i = 0, count - 1 do
			local a = Plan.Open + (i + 0.5) * TAU / count
			if b == 2 and inHole(a) then
				continue
			end
			local long = far - near + (if b == #ring.bands - 1 then random:NextNumber(-0.25, 0.3) else 0)
			local middle = on(a, near + long / 2, ring.y - 0.17)
			local tone = PALE:Lerp(TIMBER, (b % 2) * 0.35 + random:NextNumber(0, 0.4))
			if b == 3 and i % 5 < 2 or b == 5 and i % 8 == 0 then
				tone = HONEY:Lerp(tone, random:NextNumber(0, 0.3)) -- rays run out from the trunk
			elseif b == 1 or b == 4 and i % 4 == 0 then
				tone = TIMBER:Lerp(Color3.fromRGB(70, 50, 42), 0.45)
			end
			part(m, "Board", V(TAU * far / count + 0.04, 0.32 + (i % 2) * 0.02, long), CFrame.lookAt(middle, middle + V(math.cos(a), 0, math.sin(a))), tone, wood)
		end
		if b > 1 then
			for i = 0, 71 do
				local a = Plan.Open + (i + 0.5) * TAU / 72
				local p = on(a, near, ring.y - 0.1)
				still(part(m, "Seam", V(TAU * near / 72 + 0.1, 0.3, 0.7), CFrame.lookAt(p, V(base.X, p.Y, base.Z)), TIMBER, wood)).CastShadow = false
			end
		end
	end
	-- What holds it: two hoops, and struts that lean back to the trunk where nobody climbs.
	for i = 0, 35 do
		local a, b = Plan.Open + i * TAU / 36, Plan.Open + (i + 1) * TAU / 36
		still(rod(m, "Joist", on(a, ring.outer - 2.5, ring.y - 1), on(b, ring.outer - 2.5, ring.y - 1), 1.2, TIMBER, wood))
		still(rod(m, "Joist", on(a, 61, ring.y - 0.95), on(b, 61, ring.y - 0.95), 1.1, TIMBER, wood))
		if not inHole((a + b) / 2) then
			still(rod(m, "Joist", on(a, 42.5, ring.y - 0.9), on(b, 42.5, ring.y - 0.9), 1, TIMBER, wood))
		end
		if i % 2 == 0 then
			still(rod(m, "Beam", on(a, if inHole(a) then 41 else 24, ring.y - 0.8), on(a, ring.outer - 1, ring.y - 0.8), 0.9, TIMBER, wood))
			local along = ((a - Plan.Open) % TAU) / (Plan.Foot - Plan.Open)
			if along > 1.04 or along < 0.36 and along > 0.02 then
				still(rod(m, "Strut", on(a, ring.outer - 9, ring.y - 1.2), on(a, Plan.girth(ring.y - 30) - 1, ring.y - 30), 1.9, TIMBER, wood))
			end
		end
	end
	-- The outer rail, from gap to gap.
	local open = gaps()
	for i, g in open do
		local h = open[i % #open + 1]
		local from = g[1] + g[2]
		local to = (if i == #open then h[1] + TAU else h[1]) - h[2]
		local count = math.max(1, math.round((to - from) * ring.outer / 7))
		local edge: { Vector3 } = {}
		for k = 0, count do
			table.insert(edge, on(from + (to - from) * k / count, ring.outer - 0.4, ring.y))
		end
		rail(m, edge)
	end
	-- Rails round the hole people come up through. It is open at the top step.
	for _, r in { stair.r - stair.wide / 2 - 0.7, stair.r + stair.wide / 2 + 0.7 } do
		local edge: { Vector3 } = {}
		for k = 0, 3 do
			table.insert(edge, on(Plan.Open + 0.01 + stair.hole * k / 3, r, ring.y))
		end
		rail(m, edge)
	end
	rail(m, { on(Plan.Open + stair.hole + 0.01, stair.r - stair.wide / 2 - 0.7, ring.y), on(Plan.Open + stair.hole + 0.01, stair.r + stair.wide / 2 + 0.7, ring.y) })

	-- Lanterns on arms round the trunk, under the deck, and on the bark along the stairs.
	for i = 0, 9 do
		local a = Plan.Open + 0.3 + i * TAU / 10
		local tip = on(a, ring.inner + 6.5, ring.y + 11)
		still(rod(m, "Arm", on(a, Plan.girth(ring.y + 10) - 1, ring.y + 10), tip, 0.42, TIMBER, wood))
		Rooms.hanging(m, tip, 1.8, 30, 0.12)
		if i % 2 == 0 then
			Rooms.hanging(m, on(a + 0.2, 50, ring.y - 1.4), 3, 44, 0.14)
		end
	end
	for i = 0, 5 do
		local a = Plan.Open + (i + 0.8) * (Plan.Foot - Plan.Open) / 6
		local y = ring.y - (ring.y - Plan.Landing) * (i + 0.8) / 6 + 8
		local tip = on(a, stair.r - 2.6, y + 0.5)
		if y < ring.y - 3 then
			still(rod(m, "Arm", on(a, Plan.girth(y) - 1, y), tip, 0.34, TIMBER, wood))
			Rooms.hanging(m, tip, 1, 22, 0.16)
		end
	end

	-- Winding flight, from the landing up to the square.
	local r, wide = stair.r, stair.wide
	local steps = math.ceil((ring.y - Plan.Landing) / 0.88)
	local span = Plan.Foot - Plan.Open - 4.4 / r
	local sides: { { Vector3 } } = { {}, {} }
	for i = 0, steps - 1 do
		local t = (i + 0.5) / steps
		local a = Plan.Open + span * t
		local y = ring.y - (ring.y - Plan.Landing) * (i + 1) / steps
		local middle = on(a, r, y - 0.16)
		part(m, "Step", V(span * r / steps * 1.5, 0.34, wide), CFrame.lookAt(middle, on(a, r + 1, y - 0.16)), PALE:Lerp(TIMBER, random:NextNumber(0, 0.7)), wood)
		if i % 4 == 0 then
			if y < ring.y - 6 then
				table.insert(sides[1], on(a, r - wide / 2 + 0.2, y))
				table.insert(sides[2], on(a, r + wide / 2 - 0.2, y))
			end
			local reach = Plan.girth(math.max(y - 9, 6)) - 1.5
			still(rod(m, "Strut", on(a, r + 1.8, y - 0.5), on(a, math.min(reach, r - 1), y - 9), 0.75, TIMBER, wood))
		end
		if i > 0 then
			local b = Plan.Open + span * (i - 0.5) / steps
			local was = ring.y - (ring.y - Plan.Landing) * i / steps
			for _, side in { -1, 1 } do
				still(rod(m, "Stringer", on(b, r + side * (wide / 2 - 0.5), was - 0.6), on(a, r + side * (wide / 2 - 0.5), y - 0.6), 0.6, TIMBER, wood))
			end
		end
	end
	table.insert(sides[2], on(Plan.Foot - 4 / r, r + wide / 2 - 0.2, Plan.Landing))
	rail(m, sides[1])
	rail(m, sides[2])

	-- The landing, and the straight flight down between two roots.
	local out = V(math.cos(Plan.Foot), 0, math.sin(Plan.Foot))
	local land = CFrame.lookAt(on(Plan.Foot, r, Plan.Landing), on(Plan.Foot, r + 1, Plan.Landing)) -- looks away from the trunk
	boards(m, land, 9, 7.8, random)
	for _, x in { -4, 4 } do
		for _, z in { -3.4, 3.2 } do
			local top = land * V(x, -0.4, z)
			rod(m, "Leg", top, V(top.X, Build.ground(top.X, top.Z).Y - 1, top.Z), 0.8, TIMBER, wood)
		end
	end
	local foot = on(Plan.Foot, r + 3.9 + 22, 0)
	local low = Build.ground(foot.X, foot.Z).Y - base.Y
	local count = math.ceil((Plan.Landing - low) / 0.88)
	local flight: { { Vector3 } } = { {}, {} }
	for i = 0, count - 1 do
		local far = 4 + (i + 0.5) * 22 / count
		local y = Plan.Landing - (Plan.Landing - low) * (i + 1) / count
		part(m, "Step", V(7, 0.34, 22 / count * 1.35), land * CFrame.new(0, y - Plan.Landing - 0.16, -far), PALE:Lerp(TIMBER, random:NextNumber(0, 0.7)), wood)
		if i % 4 == 0 or i == count - 1 then
			for k, x in { -3.4, 3.4 } do
				table.insert(flight[k], land * V(x, y - Plan.Landing, -far))
			end
		end
	end
	for k, x in { -2.9, 2.9 } do
		still(rod(m, "Stringer", land * V(x, -0.9, -3.6), land * V(x, low - Plan.Landing - 0.6, -26), 0.7, TIMBER, wood))
		rail(m, flight[k])
	end
	rail(m, { land * V(4.2, 0, 3.2), land * V(4.2, 0, -3.6) })
	-- Two lamps show where the way up begins.
	for _, x in { -5.4, 5.4 } do
		local p = foot + out:Cross(Vector3.yAxis) * x
		local g = Build.ground(p.X, p.Z)
		Build.lamp(m, CFrame.lookAt(g, g + out), 6.4, Build.Warm, 26)
	end
	local board = CFrame.lookAt(foot, foot + out) * CFrame.new(-10, low + 4, 0)
	for _, x in { -2.5, 2.5 } do
		rod(m, "Post", board * V(x, -5, 0.3), board * V(x, 1.6, 0.3), 0.36, TIMBER, wood)
	end
	Build.sign(m, board, V(5.4, 2.1, 0.3), "Tree village", "Up the stairs")
	return on
end

-- ── Bridges ─────────────────────────────────────────────────────────────────
-- Boards on ropes. Everything that moves carries "T", its place from one end (0) to the other (1);
-- Bridges.luau on each player's side lets it sag under feet and swing in the wind.
local function bridge(m: Instance, a: Vector3, b: Vector3, random: Random)
	local g = Build.group(m, "Bridge")
	local flat = V(b.X - a.X, 0, b.Z - a.Z)
	local long = (b - a).Magnitude
	local sag = long * 0.045
	local wide = 4.6
	local across = flat.Unit:Cross(Vector3.yAxis)
	local function on(t: number): Vector3
		return a:Lerp(b, t) - V(0, 4 * sag * t * (1 - t), 0)
	end
	local function loose(p: BasePart, t: number)
		p:SetAttribute("T", t)
		p.CastShadow = p.Name == "Plank"
	end
	local count = math.floor(long / 1.12)
	for i = 0, count - 1 do
		local t = (i + 0.5) / count
		local p = on(t)
		local ahead = on(math.min(1, t + 0.01)) - on(math.max(0, t - 0.01))
		local plank = part(g, "Plank", V(wide + random:NextNumber(-0.3, 0.3), 0.26, long / count - 0.08), CFrame.lookAt(p, p + ahead) * CFrame.new(0, -0.13, 0) * CFrame.Angles(0, random:NextNumber(-0.02, 0.02), 0), PALE:Lerp(TIMBER, random:NextNumber(0, 0.8)), wood)
		loose(plank, t)
	end
	local parts = math.ceil(long / 3.9)
	for _, side in { -1, 1 } do
		local off = across * side * (wide / 2 + 0.1)
		for i = 0, parts - 1 do
			local t, u = i / parts, (i + 1) / parts
			for _, y in { 3.3, -0.24 } do
				loose(still(rod(g, "Rope", on(t) + off * (if y > 0 then 1.05 else 0.92) + V(0, y, 0), on(u) + off * (if y > 0 then 1.05 else 0.92) + V(0, y, 0), if y > 0 then 0.24 else 0.3, ROPE, Enum.Material.Fabric)), (t + u) / 2)
			end
			-- Thin lines tie the hand rope to the boards.
			loose(still(rod(g, "Tie", on(t) + off * 1.05 + V(0, 3.3, 0), on((t + u) / 2) + off * 0.95 - V(0, 0.2, 0), 0.1, ROPE, Enum.Material.Fabric)), (t + u) / 2)
			loose(still(rod(g, "Tie", on((t + u) / 2) + off * 0.95 - V(0, 0.2, 0), on(u) + off * 1.05 + V(0, 3.3, 0), 0.1, ROPE, Enum.Material.Fabric)), (t + u) / 2)
			local p, q = on(t) + off * 1.1, on(u) + off * 1.1
			local guard = part(g, "Guard", V(0.3, 7.2, (q - p).Magnitude + 0.2), CFrame.lookAt(p:Lerp(q, 0.5) + V(0, 2.9, 0), q + V(0, 2.9, 0)), PALE, wood)
			guard.Transparency, guard.CastShadow, guard.CanQuery = 1, false, false
		end
		for _, p in { a, b } do
			still(rod(g, "Post", p + off * 1.06 - V(0, 1.4, 0), p + off * 1.06 + V(0, 4.2, 0), 0.62, TIMBER, wood))
			still(rod(g, "Lash", p + off * 1.06 + V(0, 3.1, 0), p + off * 1.06 + V(0, 3.5, 0), 0.78, ROPE, Enum.Material.Fabric))
		end
	end
	g:SetAttribute("A", a)
	g:SetAttribute("B", b)
	g:SetAttribute("Sag", sag)
	CollectionService:AddTag(g, "Bridge")
end

-- ── Houses ──────────────────────────────────────────────────────────────────
local LOOKS: { [string]: { roof: Color3, log: Color3, holes: { Cabin.Hole }, chimney: number?, curtain: Color3 } } = {
	Hearth = { roof = Color3.fromRGB(112, 74, 52), log = Color3.fromRGB(128, 90, 60), chimney = nil, curtain = Color3.fromRGB(152, 74, 48), holes = {
		{ wall = "left", at = 0.3, wide = 4, low = 2.8, high = 6.9 }, { wall = "right", at = 0.3, wide = 4, low = 2.8, high = 6.9 }, { wall = "front", at = -7.5, wide = 3, low = 2.8, high = 6.7 }, { wall = "front", at = 7.5, wide = 3, low = 2.8, high = 6.7 } } },
	Tea = { roof = Color3.fromRGB(86, 92, 70), log = Color3.fromRGB(142, 104, 72), curtain = Color3.fromRGB(190, 138, 62), holes = {
		{ wall = "back", at = 0, wide = 5.75, low = 3.4, high = 7.3 }, { wall = "left", at = -2.4, wide = 3.5, low = 2.8, high = 6.9 }, { wall = "right", at = -2.4, wide = 3.5, low = 2.8, high = 6.9 } } },
	Books = { roof = Color3.fromRGB(92, 62, 58), log = Color3.fromRGB(112, 80, 56), curtain = Color3.fromRGB(74, 104, 112), holes = {
		{ wall = "right", at = -0.9, wide = 5, low = 3, high = 7.3 }, { wall = "front", at = -7.5, wide = 3, low = 2.8, high = 6.7 }, { wall = "front", at = 7.5, wide = 3, low = 2.8, high = 6.7 } } },
	Dream = { roof = Color3.fromRGB(78, 74, 92), log = Color3.fromRGB(134, 98, 70), curtain = Color3.fromRGB(98, 92, 128), holes = {
		{ wall = "right", at = -2.4, wide = 4.5, low = 2.6, high = 6.9 }, { wall = "left", at = 3, wide = 3.5, low = 2.8, high = 6.9 }, { wall = "front", at = 7.5, wide = 3, low = 2.8, high = 6.7 } } },
}

local function houseFrame(base: Vector3, h: Plan.House): CFrame
	local p = base + V(math.cos(h.angle) * h.far, h.y, math.sin(h.angle) * h.far)
	return CFrame.lookAt(p, V(base.X, p.Y, base.Z)) -- the door (-Z) looks at the trunk
end

local function house(m: Instance, base: Vector3, h: Plan.House, index: number)
	local random = Random.new(60 + index)
	local g = Build.group(m, h.name)
	local cf = houseFrame(base, h)
	local deck = Plan.Deck
	boards(g, cf * CFrame.new(0, 0, (deck.back + deck.front) / 2), deck.side * 2, deck.back - deck.front, random)
	-- Beams across the limb, and struts back down to it.
	for _, z in { -9, 1, 11 } do
		rod(g, "Beam", cf * V(-deck.side, -1.4, z), cf * V(deck.side, -1.4, z), 1.05, TIMBER, wood)
		for _, side in { -1, 1 } do
			still(rod(g, "Strut", cf * V(side * 13.4, -1.6, z), cf * V(side * 1.8, -7, z - 1.5), 1.05, TIMBER, wood))
		end
	end
	-- Ropes from the wood above hold the outer corners too.
	for _, side in { -1, 1 } do
		still(rod(g, "Stay", cf * V(side * deck.side, 0, deck.back - 0.4), cf * V(side * 10, 38, -9), 0.28, ROPE, Enum.Material.Fabric))
	end
	-- The rail is open where bridges begin.
	local walk, half = Plan.Walk, 2.9
	local s, f, b = deck.side - 0.3, deck.front + 0.3, deck.back - 0.3
	local line = index == 2 -- one line starts from this porch, so its rail has a gap for it
	for _, side in { -1, 1 } do
		if line and side < 0 then
			rail(g, { cf * V(-s, 0, walk + half), cf * V(-s, 0, 0.6), cf * V(-s, 0, 7) })
			rail(g, { cf * V(-s, 0, 13), cf * V(-s, 0, b), cf * V(-9, 0, b), cf * V(0, 0, b) })
		else
			rail(g, { cf * V(side * s, 0, walk + half), cf * V(side * s, 0, 0.6), cf * V(side * s, 0, 7), cf * V(side * s, 0, b), cf * V(side * 9, 0, b), cf * V(0, 0, b) })
		end
		-- Between the bridge to the next house and the one to the square.
		rail(g, { cf * V(side * s, 0, walk - half), cf * V(side * s, 0, f), cf * V(side * 9, 0, f), cf * V(side * 2.9, 0, f) })
	end

	local look = LOOKS[h.name]
	local w, d = 29, 22
	if look then
		local room = cf * CFrame.new(0, 0, 7)
		local tall = 11.2
		local plan: Cabin.Plan = { wide = w, deep = d, tall = tall, door = 5.2, holes = look.holes, roof = look.roof, log = look.log, pitch = 46, seed = 90 + index }
		local house = Build.group(g, "House")
		local top = Cabin.build(house, room, plan)
		local inside = Build.group(g, "Room")
		Rooms.List[h.name](inside, room, w - 0.6, d - 0.6, tall, random)
		Dress.inside(h.name, inside, room, w - 0.62, d - 0.62, tall, look.holes, random)
		Dress.outside(Build.group(g, "Porch"), room, w, d, look.holes, random)
		for _, hole in look.holes do
			local c = if hole.wall == "front" then CFrame.new(hole.at, 0, -d / 2 + 0.6) * CFrame.Angles(0, math.pi, 0)
				elseif hole.wall == "back" then CFrame.new(hole.at, 0, d / 2 - 0.6)
				elseif hole.wall == "left" then CFrame.new(-w / 2 + 0.6, 0, hole.at) * CFrame.Angles(0, math.rad(-90), 0)
				else CFrame.new(w / 2 - 0.6, 0, hole.at) * CFrame.Angles(0, math.rad(90), 0)
			Rooms.curtain(inside, room * c * CFrame.new(0, (hole.low + hole.high) / 2 + 0.1, 0), hole.wide, hole.high - hole.low, look.curtain)
		end
		for _, x in { -6, 6 } do
			Rooms.hanging(inside, room * V(x, tall - 0.2, -1), 1.9, 30, 0.36)
		end
		-- One lamp by the door, and small lights along the eaves of the porch.
		Rooms.hanging(g, room * V(4.4, tall - 0.6, -d / 2 - 2.4), 1.2, 24, 0.16)
		Rooms.bulbs(g, room * V(-w / 2 - 1.4, tall - 0.7, -d / 2 - 2.5), room * V(w / 2 + 1.4, tall - 0.7, -d / 2 - 2.5), 0.6, 26)
		if h.name == "Hearth" then
			-- The stove pipe comes out through the roof.
			local pipe = room * CFrame.new(0, top + 0.6, d / 2 - 0.9)
			still(rod(g, "Pipe", pipe * V(0, -3, 0), pipe * V(0, 2.2, 0), 0.8, Color3.fromRGB(38, 36, 40), Enum.Material.Metal))
			still(rod(g, "Pipe", pipe * V(0, 2.5, 0), pipe * V(0, 2.7, 0), 1.3, Color3.fromRGB(38, 36, 40), Enum.Material.Metal))
		end
	else
		-- The lookout is only a roof on four posts.
		local room = cf * CFrame.new(0, 0, 3.6)
		for _, x in { -11, 11 } do
			for _, z in { -7.6, 11 } do
				rod(g, "Post", room * V(x, 0, z), room * V(x, 10.4, z), 1, TIMBER, wood)
			end
			still(rod(g, "Beam", room * V(x, 10.4, -9.4), room * V(x, 10.4, 12.8), 1, TIMBER, wood))
		end
		for _, side in { -1, 1 } do
			local slope = room * CFrame.new(0, 17.7, 1.7) * CFrame.Angles(0, if side > 0 then 0 else math.pi, 0) * CFrame.Angles(0, 0, math.rad(-31))
			part(g, "Roof", V(15.2, 0.3, 24), slope * CFrame.new(7.6, 0, 0), TIMBER, planks)
			-- Thatch, laid in thick rows.
			for c = 0, 13 do
				still(part(g, "Thatch", V(2, 0.42, 24.4), slope * CFrame.new(14.9 - c * 1.12, 0.35, 0) * CFrame.Angles(0, 0, math.rad(8)), Color3.fromRGB(152, 126, 78):Lerp(Color3.fromRGB(110, 98, 62), random:NextNumber()), Enum.Material.Grass))
			end
		end
		still(rod(g, "Ridge", room * V(0, 18.1, -10.6), room * V(0, 18.1, 14), 1.1, Color3.fromRGB(120, 102, 64), Enum.Material.Grass))
		Rooms.List.Lookout(g, room, 22, 22, 10, random)
		Rooms.hanging(g, room * V(0, 16.8, 0), 5, 36, 0.2)
		Dress.lookout(g, room, random)
		for _, z in { -7.6, 11 } do
			Rooms.bulbs(g, room * V(-11, 10, z), room * V(11, 10, z), 1.2, 20)
		end
	end
	-- Pots and a bench on the porch.
	Forest.put(g, "Fern", cf * CFrame.new(-8, 0, -5.4), 2.6)
	for _, x in { -18, 18 } do
		still(part(g, "Box", V(1.2, 0.9, 4.4), cf * CFrame.new(x, 0.45, 3.4), TIMBER, planks))
		for i = -1, 1 do
			Forest.put(g, ({ "FlowerA", "FlowerC", "FlowerD" })[i + 2], cf * CFrame.new(x, 0.8, 3.4 + i * 1.3), 1.6)
		end
	end
end

function WorldTree.build(parent: Instance, x: number, z: number): Model
	local tree = Build.group(parent, "WorldTree")
	local base = Build.ground(x, z)
	timber(Build.group(tree, "Wood"), base, Random.new(5))
	local village = Build.group(tree, "Village")
	local random = Random.new(8)
	local on = ringAndStairs(Build.group(village, "Stairs"), base, random)
	local houses = Plan.Houses
	for i, h in houses do
		house(village, base, h, i)
	end
	local function side(h: Plan.House, sx: number): Vector3
		local p = Plan.beside(h, sx, 0, Plan.Walk)
		return base + V(p[1], p[2], p[3])
	end
	for i, h in houses do
		bridge(village, side(h, -Plan.Deck.side), side(houses[i % #houses + 1], Plan.Deck.side), random)
	end
	-- And every house has its own way down to the square.
	for _, h in houses do
		bridge(village, on(h.angle, Plan.Ring.outer, Plan.Ring.y), houseFrame(base, h) * V(0, 0, Plan.Deck.front), random)
	end
	Square.build(village, base)
	return tree
end

return WorldTree
