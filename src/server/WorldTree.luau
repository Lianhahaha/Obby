--!strict
-- The great tree: seven trunks twisted into one, limbs that grew toward the light (TreePlan.luau), and a small village in it.
local CollectionService = game:GetService("CollectionService")
local Build = require(script.Parent.Build)
local Cabin = require(script.Parent.Cabin)
local Forest = require(script.Parent.Forest)
local Rooms = require(script.Parent.Rooms)
local Plan = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").TreePlan)

local WorldTree = {}
local V = Vector3.new
local part, rod, ball, egg = Build.part, Build.rod, Build.ball, Build.egg
local TIMBER, PALE, ROPE = Color3.fromRGB(104, 74, 52), Color3.fromRGB(146, 110, 78), Color3.fromRGB(158, 130, 92)
local wood, planks = Enum.Material.Wood, Enum.Material.WoodPlanks

local function still(p: BasePart): any
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	return p
end

-- ── Wood and leaves ─────────────────────────────────────────────────────────
local function timber(tree: Instance, base: Vector3, random: Random)
	local R, H = Plan.Radius, Plan.Split
	local function bark(parent: Instance, a: Vector3, b: Vector3, width: number, solid: boolean, name: string?): Part
		local shade = Color3.fromRGB(186, 172, 160):Lerp(Color3.fromRGB(140, 130, 128), random:NextNumber())
		local limb = rod(parent, name or "Wood", a, b, width, shade, wood)
		limb.MaterialVariant = "Bark"
		limb.CanCollide = solid
		if width > 1.3 then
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
			bark(tree, twist((i - 1) / 10), twist(i / 10), R * (0.98 - 0.42 * i / 10), true)
			-- Thinner stems run up between the trunks, so the outline is never smooth.
			local a, b = (i - 1) / 10, i / 10
			local turn = 0.42
			local function vine(t: number): Vector3
				local angle = start + turn + t * 2.6 + math.sin(t * 9 + s) * 0.08
				local r = R * (1 - 0.62 * t ^ 0.6) + R * (0.98 - 0.42 * t) * 0.36
				return base + V(math.cos(angle) * r, t * H, math.sin(angle) * r)
			end
			bark(tree, vine(a), vine(b), 2.1 - i * 0.09 + random:NextNumber(-0.2, 0.2), false)
		end
		-- The stairs stand between the last root and the first, so those two keep to their own side.
		local bend = if s == Plan.Strands then -0.05 elseif s == 1 then 0.05 else random:NextNumber(-0.16, 0.16)
		local last = twist(0)
		for j = 1, 13 do
			local angle = start + bend * j * 0.62
			local r = R * (1 + j * 0.31)
			local x, z = base.X + math.cos(angle) * r, base.Z + math.sin(angle) * r
			local here = Build.ground(x, z) + V(0, R * 0.72 * (1 - j / 13) ^ 1.7 - (if j == 13 then 1.2 else 0), 0)
			bark(tree, last, here, R * (0.8 - 0.055 * j), true)
			if j == 6 or j == 9 then
				-- Side roots.
				local out = angle + (if j == 6 then 0.5 else -0.55)
				local far = V(here.X + math.cos(out) * 13, 0, here.Z + math.sin(out) * 13)
				if math.abs(math.atan2(far.Z - base.Z, far.X - base.X) - Plan.Foot) > 0.24 then
					bark(tree, here, Build.ground(far.X, far.Z) - V(0, 1, 0), R * 0.2, true)
				end
			end
			-- Moss lies along the back of the root, in many small pads.
			local width = R * (0.8 - 0.055 * j)
			local along = CFrame.lookAt(here, last)
			for _ = 1, if j > 1 and j < 11 then 4 else 0 do
				local turn = random:NextNumber(-0.7, 0.7)
				local pad = along * CFrame.new(0, 0, -random:NextNumber(0, 4.6)) * CFrame.Angles(0, 0, turn) * CFrame.new(0, width * 0.5 - 0.12, 0)
				still(egg(tree, "Moss", V(random:NextNumber(1, 2.8), random:NextNumber(0.35, 0.7), random:NextNumber(1.4, 3.6)), pad, Color3.fromRGB(70, 90, 46):Lerp(Color3.fromRGB(104, 116, 58), random:NextNumber()), Enum.Material.LeafyGrass)).CastShadow = false
			end
			last = here
		end
	end

	-- Limbs under the houses.
	for _, h in Plan.Houses do
		local limb = Plan.limb(h)
		for i = 2, #limb do
			local a, b = limb[i - 1], limb[i]
			bark(tree, base + V(a[1], a[2], a[3]), base + V(b[1], b[2], b[3]), ({ 0, 6.2, 5.6, 4.9, 4.2, 3.5, 3 })[i], true)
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
			local twig = bark(group, at(from), p, math.min(node.width, 1.25), false, "Twig")
			twig.CanTouch, twig.CanQuery, twig.CastShadow = false, false, false
		else
			bark(tree, at(from), p, node.width, node.width > 1.6)
		end
		-- Leaves sit on young wood only, bigger where a twig ends.
		local across = if node.kids == 0 then random:NextNumber(17, 25) elseif group and random:NextNumber() < 0.4 then random:NextNumber(12, 17) else 0
		if across > 0 and not Plan.taken(node.at[1], node.at[2], node.at[3], across * 0.2) then
			Forest.spray(group or tree, p, across, random)
		end
		if node.kids == 0 then
			table.insert(ends, p)
		end
	end

	-- Lamps that people light by bringing gifts (Progress.luau, Sky.luau). They hang on cords and swing.
	random:Shuffle(ends)
	local hung = 0
	for _, from in ends do
		local long = random:NextNumber(4, 15)
		local p = from - base
		if hung < 72 and not Plan.taken(p.X, p.Y - long, p.Z, 3) then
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
	for i = 1, 46 do
		local a, r = random:NextNumber(0, 6.283), random:NextNumber(25, 60)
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

local function ringAndStairs(m: Instance, base: Vector3, random: Random)
	local ring = Plan.Ring
	local function on(angle: number, r: number, y: number): Vector3
		return base + V(math.cos(angle) * r, y, math.sin(angle) * r)
	end
	local slice = math.pi * 2 / ring.pieces
	local edge: { Vector3 } = {}
	for i = 0, ring.pieces - 1 do
		-- Going round from the head of the stairs. The first two pieces are narrow: people come up there.
		local a = Plan.Open + (i + 0.5) * slice
		local outer = if i < 2 then ring.narrow else ring.outer
		for k = 0, 3 do
			local b = a + (k - 1.5) * slice / 4
			local long = outer - ring.inner + random:NextNumber(-0.2, 0.25)
			local middle = on(b, ring.inner + long / 2, ring.y - 0.16)
			part(m, "Board", V(outer * slice / 4 + 0.1, 0.32 + (k % 2) * 0.02, long), CFrame.lookAt(middle, middle + V(math.cos(b), 0, math.sin(b))), PALE:Lerp(TIMBER, random:NextNumber(0, 0.7)), wood)
		end
		still(rod(m, "Joist", on(a - slice / 2, outer - 1, ring.y - 0.75), on(a + slice / 2, outer - 1, ring.y - 0.75), 0.75, TIMBER, wood))
		if i % 2 == 0 then
			still(rod(m, "Strut", on(a, outer - 1.2, ring.y - 0.8), on(a, Plan.girth(ring.y - 9) - 1.5, ring.y - 9), 0.8, TIMBER, wood))
		end
	end
	-- The rail leaves a gap at the first house and at the stairs.
	local gap = Plan.Houses[1].angle
	local from = gap + math.pi * 2 - 2.9 / ring.outer
	table.insert(edge, on(Plan.Open + 2 * slice, ring.narrow, ring.y))
	for i = 0, 18 do
		table.insert(edge, on(Plan.Open + 2 * slice + (from - Plan.Open - 2 * slice) * i / 18, ring.outer - 0.35, ring.y))
	end
	rail(m, edge)
	rail(m, { on(Plan.Open + 0.02, ring.narrow, ring.y), on(Plan.Open + slice, ring.narrow - 0.1, ring.y), on(Plan.Open + 2 * slice, ring.narrow, ring.y) })
	rail(m, { on(gap + 2.9 / ring.outer, ring.outer - 0.35, ring.y), on(Plan.Open - 0.005, ring.outer - 0.35, ring.y) })

	-- Lanterns on arms all round, and a few on the bark below: the crown keeps the sun out.
	for i = 0, 7 do
		local a = Plan.Open + 2.4 * slice + i * (math.pi * 2 - 3 * slice) / 8
		local arm = on(a, Plan.girth(ring.y + 9) - 0.6, ring.y + 9)
		local tip = on(a, ring.inner + 5, ring.y + 9.6)
		still(rod(m, "Arm", arm, tip, 0.34, TIMBER, wood))
		Rooms.hanging(m, tip, 1.6, 28, 0.32)
	end
	for i = 0, 4 do
		local a = Plan.Open + (i + 0.6) * (Plan.Foot - Plan.Open) / 5
		local y = ring.y - (ring.y - Plan.Landing) * (i + 0.6) / 5 + 7.5
		local tip = on(a, 21.4, y + 0.5)
		still(rod(m, "Arm", on(a, Plan.girth(y) - 0.8, y), tip, 0.3, TIMBER, wood))
		Rooms.hanging(m, tip, 1, 20, 0.32)
	end

	-- Winding flight, from the landing up to the ring.
	local r, wide = 23.1, 5.6
	local steps = math.ceil((ring.y - Plan.Landing) / 0.88)
	local span = Plan.Foot - Plan.Open - 3.4 / r
	local outside: { Vector3 } = {}
	for i = 0, steps - 1 do
		local t = (i + 0.5) / steps
		local a = Plan.Open + span * t
		local y = ring.y - (ring.y - Plan.Landing) * (i + 1) / steps
		local middle = on(a, r, y - 0.16)
		local cf = CFrame.lookAt(middle, on(a, r + 1, y - 0.16))
		part(m, "Step", V(span * r / steps * 1.5, 0.34, wide), cf, PALE:Lerp(TIMBER, random:NextNumber(0, 0.7)), wood)
		if i % 4 == 0 then
			table.insert(outside, on(a, r + wide / 2 - 0.2, y))
			local reach = Plan.girth(math.max(y - 5, 6)) - 1.5
			still(rod(m, "Strut", on(a, r + 1.4, y - 0.5), on(a, math.min(reach, r - 1), y - 5.5), 0.55, TIMBER, wood))
		end
		if i > 0 then
			local b = Plan.Open + span * (i - 0.5) / steps
			local was = ring.y - (ring.y - Plan.Landing) * i / steps
			for _, side in { -1, 1 } do
				still(rod(m, "Stringer", on(b, r + side * (wide / 2 - 0.5), was - 0.6), on(a, r + side * (wide / 2 - 0.5), y - 0.6), 0.5, TIMBER, wood))
			end
		end
	end
	table.insert(outside, on(Plan.Foot - 3.2 / r, r + wide / 2 - 0.2, Plan.Landing))
	rail(m, outside)

	-- The landing, and the straight flight down between two roots.
	local out = V(math.cos(Plan.Foot), 0, math.sin(Plan.Foot))
	local land = CFrame.lookAt(on(Plan.Foot, r, Plan.Landing), on(Plan.Foot, r + 1, Plan.Landing)) -- looks away from the trunk
	boards(m, land, 7, 6.4, random)
	for _, x in { -3, 3 } do
		for _, z in { -2.8, 2.6 } do
			local top = land * V(x, -0.4, z)
			rod(m, "Leg", top, V(top.X, Build.ground(top.X, top.Z).Y - 1, top.Z), 0.8, TIMBER, wood)
		end
	end
	local foot = on(Plan.Foot, r + 3.2 + 20, 0)
	local low = Build.ground(foot.X, foot.Z).Y - base.Y
	local count = math.ceil((Plan.Landing - low) / 0.88)
	local sides: { { Vector3 } } = { {}, {} }
	for i = 0, count - 1 do
		local far = 3.4 + (i + 0.5) * 20 / count
		local y = Plan.Landing - (Plan.Landing - low) * (i + 1) / count
		part(m, "Step", V(5.6, 0.34, 20 / count * 1.35), land * CFrame.new(0, y - Plan.Landing - 0.16, -far), PALE:Lerp(TIMBER, random:NextNumber(0, 0.7)), wood)
		if i % 4 == 0 or i == count - 1 then
			for k, x in { -2.7, 2.7 } do
				table.insert(sides[k], land * V(x, y - Plan.Landing, -far))
			end
		end
	end
	for k, x in { -2.3, 2.3 } do
		still(rod(m, "Stringer", land * V(x, -0.9, -3), land * V(x, low - Plan.Landing - 0.6, -23), 0.7, TIMBER, wood))
		rail(m, sides[k])
	end
	rail(m, { land * V(3.2, 0, 2.6), land * V(3.2, 0, -3) })
	-- Two lamps show where the way up begins.
	for _, x in { -4.4, 4.4 } do
		local p = foot + out:Cross(Vector3.yAxis) * x
		local g = Build.ground(p.X, p.Z)
		Build.lamp(m, CFrame.lookAt(g, g + out), 6.4, Build.Warm, 26)
	end
	local board = CFrame.lookAt(foot, foot + out) * CFrame.new(-8.4, low + 4, 0)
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
	local parts = math.ceil(long / 2.6)
	for _, side in { -1, 1 } do
		local off = across * side * (wide / 2 + 0.1)
		for i = 0, parts - 1 do
			local t, u = i / parts, (i + 1) / parts
			for _, y in { 3.3, -0.24 } do
				loose(still(rod(g, "Rope", on(t) + off * (if y > 0 then 1.05 else 0.92) + V(0, y, 0), on(u) + off * (if y > 0 then 1.05 else 0.92) + V(0, y, 0), if y > 0 then 0.24 else 0.3, ROPE, Enum.Material.Fabric)), (t + u) / 2)
			end
			-- Thin lines tie the hand rope to the boards.
			if i > 0 then
				loose(still(rod(g, "Tie", on(t) + off * 1.05 + V(0, 3.3, 0), on(t) + off * 0.95 - V(0, 0.2, 0), 0.1, ROPE, Enum.Material.Fabric)), t)
			end
			loose(still(rod(g, "Tie", on(t) + off * 1.05 + V(0, 3.3, 0), on((t + u) / 2) + off * 0.95 - V(0, 0.2, 0), 0.08, ROPE, Enum.Material.Fabric)), (t + u) / 2)
			loose(still(rod(g, "Tie", on((t + u) / 2) + off * 0.95 - V(0, 0.2, 0), on(u) + off * 1.05 + V(0, 3.3, 0), 0.08, ROPE, Enum.Material.Fabric)), (t + u) / 2)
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
		{ wall = "left", at = 0.2, wide = 3.2, low = 2.8, high = 6 }, { wall = "right", at = 0.2, wide = 3.2, low = 2.8, high = 6 }, { wall = "front", at = -5, wide = 2.4, low = 2.8, high = 5.8 }, { wall = "front", at = 5, wide = 2.4, low = 2.8, high = 5.8 } } },
	Tea = { roof = Color3.fromRGB(86, 92, 70), log = Color3.fromRGB(142, 104, 72), curtain = Color3.fromRGB(190, 138, 62), holes = {
		{ wall = "back", at = 0, wide = 4.6, low = 3.4, high = 6.4 }, { wall = "left", at = -1.6, wide = 2.8, low = 2.8, high = 6 }, { wall = "right", at = -1.6, wide = 2.8, low = 2.8, high = 6 } } },
	Books = { roof = Color3.fromRGB(92, 62, 58), log = Color3.fromRGB(112, 80, 56), curtain = Color3.fromRGB(74, 104, 112), holes = {
		{ wall = "right", at = -0.6, wide = 4, low = 3, high = 6.4 }, { wall = "front", at = -5, wide = 2.4, low = 2.8, high = 5.8 }, { wall = "front", at = 5, wide = 2.4, low = 2.8, high = 5.8 } } },
	Dream = { roof = Color3.fromRGB(78, 74, 92), log = Color3.fromRGB(134, 98, 70), curtain = Color3.fromRGB(98, 92, 128), holes = {
		{ wall = "right", at = -1.6, wide = 3.6, low = 2.6, high = 6 }, { wall = "left", at = 2, wide = 2.8, low = 2.8, high = 6 }, { wall = "front", at = 5, wide = 2.4, low = 2.8, high = 5.8 } } },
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
	for _, z in { -5, 4 } do
		rod(g, "Beam", cf * V(-deck.side, -1.4, z), cf * V(deck.side, -1.4, z), 1.05, TIMBER, wood)
		for _, side in { -1, 1 } do
			still(rod(g, "Strut", cf * V(side * 8.6, -1.6, z), cf * V(side * 1.2, -6.4, z - 1.5), 0.8, TIMBER, wood))
		end
	end
	-- Ropes from the wood above hold the outer corners too.
	for _, side in { -1, 1 } do
		still(rod(g, "Stay", cf * V(side * deck.side, 0, deck.back - 0.4), cf * V(side * 7, 26, -6), 0.22, ROPE, Enum.Material.Fabric))
	end
	-- The rail is open where bridges begin.
	local walk, half = Plan.Walk, 2.9
	local s, f, b = deck.side - 0.3, deck.front + 0.3, deck.back - 0.3
	rail(g, { cf * V(s, 0, walk + half), cf * V(s, 0, 2.6), cf * V(s, 0, 6.6), cf * V(s, 0, b), cf * V(5.6, 0, b), cf * V(0, 0, b), cf * V(-5.6, 0, b), cf * V(-s, 0, b), cf * V(-s, 0, 6.6), cf * V(-s, 0, 2.6), cf * V(-s, 0, walk + half) })
	local corner = math.min(walk - half, f)
	if index == 1 then
		rail(g, { cf * V(s, 0, f), cf * V(2.9, 0, f) })
		rail(g, { cf * V(-2.9, 0, f), cf * V(-s, 0, f) })
	else
		rail(g, { cf * V(s, 0, corner), cf * V(5.4, 0, f), cf * V(0, 0, f), cf * V(-5.4, 0, f), cf * V(-s, 0, corner) })
	end

	local look = LOOKS[h.name]
	local w, d = 15, 11.4
	if look then
		local room = cf * CFrame.new(0, 0, 4)
		local tall = 8.4
		local plan: Cabin.Plan = { wide = w, deep = d, tall = tall, door = 4.4, holes = look.holes, roof = look.roof, log = look.log, pitch = 46, seed = 90 + index }
		local house = Build.group(g, "House")
		local top = Cabin.build(house, room, plan)
		local inside = Build.group(g, "Room")
		Rooms.List[h.name](inside, room, w - 0.6, d - 0.6, tall, random)
		for _, hole in look.holes do
			local c = if hole.wall == "front" then CFrame.new(hole.at, 0, -d / 2 + 0.6) * CFrame.Angles(0, math.pi, 0)
				elseif hole.wall == "back" then CFrame.new(hole.at, 0, d / 2 - 0.6)
				elseif hole.wall == "left" then CFrame.new(-w / 2 + 0.6, 0, hole.at) * CFrame.Angles(0, math.rad(-90), 0)
				else CFrame.new(w / 2 - 0.6, 0, hole.at) * CFrame.Angles(0, math.rad(90), 0)
			Rooms.curtain(inside, room * c * CFrame.new(0, (hole.low + hole.high) / 2 + 0.1, 0), hole.wide, hole.high - hole.low, look.curtain)
		end
		Rooms.hanging(inside, room * V(0, tall - 0.2, -0.6), 1.3, 26, 0.42)
		-- One lamp by the door, and small lights along the eaves of the porch.
		Rooms.hanging(g, room * V(3.6, tall - 0.6, -d / 2 - 2.4), 1, 20, 0.28)
		Rooms.bulbs(g, room * V(-w / 2 - 1.4, tall - 0.7, -d / 2 - 2.5), room * V(w / 2 + 1.4, tall - 0.7, -d / 2 - 2.5), 0.5, 18)
		if h.name == "Hearth" then
			-- The stove pipe comes out through the roof.
			local pipe = room * CFrame.new(0, top + 0.6, d / 2 - 0.9)
			still(rod(g, "Pipe", pipe * V(0, -3, 0), pipe * V(0, 2.2, 0), 0.8, Color3.fromRGB(38, 36, 40), Enum.Material.Metal))
			still(rod(g, "Pipe", pipe * V(0, 2.5, 0), pipe * V(0, 2.7, 0), 1.3, Color3.fromRGB(38, 36, 40), Enum.Material.Metal))
		end
	else
		-- The lookout is only a roof on four posts.
		local room = cf * CFrame.new(0, 0, 3)
		for _, x in { -7, 7 } do
			for _, z in { -5.4, 6.6 } do
				rod(g, "Post", room * V(x, 0, z), room * V(x, 9.4, z), 0.8, TIMBER, wood)
			end
			still(rod(g, "Beam", room * V(x, 9.4, -6.6), room * V(x, 9.4, 7.8), 0.8, TIMBER, wood))
		end
		for _, side in { -1, 1 } do
			local slope = room * CFrame.new(0, 14.2, 0.6) * CFrame.Angles(0, if side > 0 then 0 else math.pi, 0) * CFrame.Angles(0, 0, math.rad(-31))
			part(g, "Roof", V(10, 0.3, 16), slope * CFrame.new(5, 0, 0), TIMBER, planks)
			-- Thatch, laid in thick rows.
			for c = 0, 8 do
				still(part(g, "Thatch", V(2, 0.42, 16.4), slope * CFrame.new(9.7 - c * 1.12, 0.35, 0) * CFrame.Angles(0, 0, math.rad(8)), Color3.fromRGB(152, 126, 78):Lerp(Color3.fromRGB(110, 98, 62), random:NextNumber()), Enum.Material.Grass))
			end
		end
		still(rod(g, "Ridge", room * V(0, 14.6, -7.6), room * V(0, 14.6, 8.8), 1, Color3.fromRGB(120, 102, 64), Enum.Material.Grass))
		Rooms.List.Lookout(g, room, 14, 12.4, 9, random)
		Rooms.hanging(g, room * V(0, 13.4, 0), 3.4, 28, 0.4)
		for _, z in { -5.4, 6.6 } do
			Rooms.bulbs(g, room * V(-7, 9, z), room * V(7, 9, z), 0.9, 14)
		end
	end
	-- Pots and a bench on the porch.
	Forest.put(g, "Fern", cf * CFrame.new(-6.2, 0, -3), 2.2)
	for _, x in { -9.6, 9.6 } do
		still(part(g, "Box", V(1, 0.9, 3.4), cf * CFrame.new(x, 0.45, 4.6), TIMBER, planks))
		for i = -1, 1 do
			Forest.put(g, ({ "FlowerA", "FlowerC", "FlowerD" })[i + 2], cf * CFrame.new(x, 0.8, 4.6 + i), 1.4)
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
	bridge(village, on(houses[1].angle, Plan.Ring.outer, Plan.Ring.y), houseFrame(base, houses[1]) * V(0, 0, Plan.Deck.front), random)
	return tree
end

return WorldTree
