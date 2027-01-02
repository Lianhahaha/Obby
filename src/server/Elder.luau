--!strict
-- The old trees of these woods, drawn after paintings: a dark stem that bends and forks, long crooked boughs one can
-- follow with the eye, and a crown of separate clouds of leaves, deep green below and bright where the sun lies on them.
-- Each kind is cut once from simple pieces and then only copied, so a whole forest costs hardly more than one of each.
local Models = game:GetService("ServerStorage"):WaitForChild("Nature")

local Elder = {}
local V = Vector3.new
local RGB = Color3.fromRGB

-- "stems" run through points: along the lean, aside, how high, how thick. A "ring" is one storey of the crown: how high its
-- clouds float, how far from "mid", how many, how wide, and how high on the stem their boughs begin.
type Ring = { y: number, far: number, count: number, wide: number, from: number, turn: number? }
type Build = {
	name: string, tall: number, heights: { number }, room: number, share: number, stems: { { { number } } }, roots: number, props: number?,
	mid: { number }, rings: { Ring }, leaf: string, flat: number, shades: { Color3 }, bark: Color3, falls: Color3,
}
local GREEN = { RGB(112, 166, 118), RGB(178, 220, 124), RGB(244, 250, 142) } -- below, between, on top
local BUILDS: { Build } = {
	-- Two arms from one leaning stem, and a crown like a hill.
	{ name = "ancient", tall = 33, heights = { 29, 38 }, room = 14, share = 4, roots = 6,
		stems = {
			{ { 0, 0, -2, 2.9 }, { 0.3, 0, 1.5, 2.3 }, { 1.7, 0.2, 6.5, 1.85 }, { 3.9, 0.4, 11, 1.45 }, { 5.4, 0.2, 16, 1 }, { 4.6, 0, 23, 0.3 } },
			{ { 1.2, 0.1, 5.5, 1.5 }, { -0.9, -0.6, 10, 1.2 }, { -3.8, -0.9, 14, 0.9 }, { -4.6, -0.6, 19, 0.3 } },
		},
		mid = { 0.8, 0 }, rings = { { y = 17.5, far = 11.5, count = 6, wide = 11.5, from = 11 }, { y = 22.5, far = 6.5, count = 4, wide = 11.5, from = 15 }, { y = 27.5, far = 2, count = 2, wide = 10.5, from = 20 } },
		leaf = "PuffC", flat = 0.6, shades = GREEN, bark = RGB(150, 128, 116), falls = RGB(126, 140, 62) },
	-- Many stems grown into one, and roots that hang down from its boughs until they stand.
	{ name = "banyan", tall = 36, heights = { 33, 42 }, room = 16, share = 2, roots = 8, props = 6,
		stems = {
			{ { 0, 0, -2, 4.2 }, { 0, 0, 2, 3.3 }, { 0.3, 0.4, 8, 2.5 }, { 0.2, 0.6, 15, 1.9 }, { -0.6, 0, 22, 1.1 }, { -0.4, 0, 29, 0.3 } },
			{ { 2.9, 0.6, -2, 2 }, { 2.3, 0.7, 4, 1.5 }, { 2.5, 1, 10, 1.15 }, { 4.2, 1.4, 16, 0.8 }, { 5.4, 1.2, 20, 0.3 } },
			{ { -2.1, 2.3, -2, 1.8 }, { -1.7, 1.9, 4, 1.35 }, { -2.2, 2, 10, 1 }, { -3.9, 2.8, 16, 0.7 }, { -5, 3, 20, 0.3 } },
			{ { -1, -2.9, -2, 1.7 }, { -0.8, -2.3, 5, 1.25 }, { -1.2, -2.7, 11, 0.9 }, { -2, -4.2, 17, 0.3 } },
		},
		mid = { 0, 0 }, rings = { { y = 18.5, far = 13, count = 6, wide = 13, from = 13 }, { y = 24, far = 7.5, count = 4, wide = 13.5, from = 18 }, { y = 30, far = 2.5, count = 2, wide = 12.5, from = 24 } },
		leaf = "PuffA", flat = 0.56, shades = { RGB(112, 164, 128), RGB(170, 214, 126), RGB(232, 246, 140) }, bark = RGB(190, 166, 146), falls = RGB(112, 136, 62) },
	-- The crown falls down one side in steps.
	{ name = "cascade", tall = 34, heights = { 29, 38 }, room = 12.5, share = 3, roots = 5,
		stems = {
			{ { 0, 0, -2, 2.5 }, { 0, 0.1, 1.5, 2 }, { -1, 0.5, 6, 1.7 }, { -0.4, 1, 11, 1.4 }, { 1.4, 0.4, 17, 1 }, { 1.8, 0, 26, 0.3 } },
			{ { -0.8, 0.5, 6.5, 1.3 }, { 2.2, -0.4, 10, 1 }, { 4.6, -1, 14, 0.7 }, { 6, -1, 18, 0.25 } },
		},
		mid = { 1.2, 0 }, rings = { { y = 17, far = 10, count = 4, wide = 11, from = 10.5, turn = 2.4 }, { y = 21.5, far = 7.5, count = 4, wide = 11.5, from = 13 }, { y = 26, far = 4, count = 2, wide = 11.5, from = 18 }, { y = 30, far = 0.6, count = 1, wide = 10, from = 23 } },
		leaf = "PuffA", flat = 0.6, shades = { RGB(92, 152, 122), RGB(150, 210, 112), RGB(206, 240, 124) }, bark = RGB(170, 140, 118), falls = RGB(110, 142, 60) },
	-- Storeys of flat clouds, far apart, on a stem that winds.
	{ name = "storeys", tall = 42, heights = { 37, 47 }, room = 11, share = 3, roots = 4,
		stems = { { { 0, 0, -2, 2.2 }, { 0, 0, 1.5, 1.75 }, { 1.7, 0.4, 9, 1.45 }, { 0.3, 1.5, 17, 1.2 }, { -1.5, 0.3, 25, 0.9 }, { 0.2, -0.3, 32, 0.6 }, { 0.6, 0, 38, 0.2 } } },
		mid = { 0, 0 }, rings = { { y = 18.5, far = 9, count = 3, wide = 10.5, from = 13 }, { y = 25, far = 7, count = 3, wide = 10.5, from = 19, turn = 1 }, { y = 31.5, far = 4.6, count = 3, wide = 9.5, from = 26, turn = 2 }, { y = 38, far = 0.4, count = 1, wide = 9, from = 33 } },
		leaf = "PuffC", flat = 0.48, shades = { RGB(102, 152, 116), RGB(150, 198, 118), RGB(208, 230, 136) }, bark = RGB(164, 136, 118), falls = RGB(118, 138, 66) },
	-- Bent by a wind that always came from the same side.
	{ name = "windswept", tall = 28, heights = { 25, 32 }, room = 12, share = 2, roots = 5,
		stems = {
			{ { -3, 0, -2, 2.4 }, { -2.7, 0, 1.5, 1.95 }, { -1.5, 0.5, 6, 1.65 }, { 1.6, 0.9, 10.5, 1.35 }, { 5, 0.4, 14, 1 }, { 8, 0, 17.5, 0.3 } },
			{ { -1.2, 0.5, 6.5, 1.1 }, { -2.8, -0.3, 11, 0.85 }, { -2.2, -1, 16, 0.3 } },
		},
		mid = { 3.4, 0 }, rings = { { y = 17, far = 9.5, count = 6, wide = 11, from = 10 }, { y = 21.5, far = 4.5, count = 3, wide = 11.5, from = 13 }, { y = 24.5, far = 0.5, count = 1, wide = 10, from = 14 } },
		leaf = "PuffC", flat = 0.54, shades = { RGB(112, 150, 92), RGB(174, 202, 102), RGB(236, 234, 124) }, bark = RGB(146, 126, 114), falls = RGB(140, 142, 62) },
	-- A small one with a stem like a snake under one glowing roof.
	{ name = "ember", tall = 23, heights = { 21, 26 }, room = 10, share = 1, roots = 4,
		stems = { { { -2.6, 0, -2, 1.7 }, { -2.2, 0, 1.2, 1.35 }, { 0.4, 0.4, 4.6, 1.15 }, { 0.6, 0.5, 8, 0.95 }, { -1, 0, 11.5, 0.8 }, { 0.4, 0, 16.5, 0.25 } } },
		mid = { 0, 0 }, rings = { { y = 15.5, far = 5.6, count = 4, wide = 14, from = 9.5 }, { y = 18, far = 0.5, count = 1, wide = 16, from = 12 } },
		leaf = "Cherry", flat = 0.52, shades = { RGB(236, 150, 40), RGB(255, 190, 52), RGB(255, 226, 70) }, bark = RGB(140, 112, 98), falls = RGB(226, 120, 48) },
	{ name = "young", tall = 24, heights = { 21, 27 }, room = 8, share = 2, roots = 3,
		stems = { { { 0, 0, -2, 1.3 }, { 0, 0, 1.2, 1 }, { 1.1, 0.3, 6, 0.85 }, { 0.2, 0.8, 11, 0.65 }, { -0.2, 0, 18, 0.2 } } },
		mid = { 0, 0 }, rings = { { y = 16, far = 4.6, count = 4, wide = 9.5, from = 9 }, { y = 20.5, far = 0.5, count = 1, wide = 9, from = 13 } },
		leaf = "PuffA", flat = 0.62, shades = { RGB(140, 196, 110), RGB(190, 228, 118), RGB(224, 246, 132) }, bark = RGB(178, 150, 130), falls = RGB(130, 150, 66) },
	-- In blossom. Only a few stand in all the land.
	{ name = "blossom", tall = 32, heights = { 29, 35 }, room = 15, share = 0, roots = 6,
		stems = {
			{ { -2, 0, -2, 2.6 }, { -1.7, 0, 1.5, 2.1 }, { -1.5, 0.4, 6, 1.7 }, { 0.6, 0.6, 10.5, 1.4 }, { 3.6, 0.2, 14.5, 1 }, { 5, 0, 21, 0.3 } },
			{ { -1.3, 0.4, 7, 1.2 }, { -4, -0.2, 11, 0.95 }, { -4.6, -0.6, 15, 0.7 }, { -3.8, 0, 20, 0.25 } },
		},
		mid = { 0.5, 0 }, rings = { { y = 18.5, far = 9.5, count = 5, wide = 14.5, from = 11 }, { y = 24, far = 3.6, count = 3, wide = 16, from = 15 } },
		leaf = "Cherry", flat = 0.62, shades = { RGB(236, 226, 226), RGB(246, 246, 240), RGB(255, 255, 250) }, bark = RGB(122, 104, 102), falls = RGB(244, 176, 196) },
}
Elder.Kinds = #BUILDS
Elder.Young, Elder.Blossom = 7, 8
-- How near another tree may stand, and how tall each grows.
function Elder.room(kind: number): number
	return BUILDS[kind].room
end
function Elder.height(kind: number, random: Random): number
	return random:NextNumber(BUILDS[kind].heights[1], BUILDS[kind].heights[2])
end
-- Some kinds are common and some are a find.
function Elder.pick(random: Random): number
	local all = 0
	for _, b in BUILDS do
		all += b.share
	end
	local n = random:NextNumber() * all
	for i, b in BUILDS do
		n -= b.share
		if n < 0 then
			return i
		end
	end
	return 1
end
local CLEAR = 12 -- no leaf hangs lower than this over the ground, on the smallest of a kind

local function cut(first: BasePart, others: { BasePart }, cross: boolean): PartOperation
	first.Parent = workspace
	for _, p in others do
		p.Parent = workspace
	end
	local whole = (if cross then first:IntersectAsync(others :: any, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic) else first:UnionAsync(others :: any, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic)) :: PartOperation
	first:Destroy()
	for _, p in others do
		p:Destroy()
	end
	whole.Parent = nil
	return whole
end

-- A piece of wood with six flat sides, from one point to another, thinner at its end.
local function limb(a: Vector3, b: Vector3, r0: number, r1: number, turn: number): BasePart
	local axis = (b - a).Unit
	a -= axis * r0 * 0.24 -- so no gap opens where the wood bends
	b += axis * r1 * 0.24
	local long = (b - a).Magnitude
	local side = if math.abs(axis.X) > 0.9 then V(0, 0, 1) else V(1, 0, 0)
	local right = (side - axis * side:Dot(axis)).Unit
	local at = CFrame.fromMatrix((a + b) / 2, right, axis) * CFrame.Angles(0, turn, 0)
	local slabs: { BasePart } = {}
	for k = 0, 2 do
		local face = at * CFrame.Angles(0, k * math.pi / 3, 0)
		local block = Instance.new("Part")
		block.Anchored, block.Size, block.CFrame = true, V(r1 * 2, long, r0 * 3), face
		local wedges: { BasePart } = {}
		for _, s in { -1, 1 } do
			local w = Instance.new("WedgePart")
			w.Anchored, w.Size = true, V(r0 * 3, long, r0 - r1)
			w.CFrame = face * CFrame.new(s * (r1 + (r0 - r1) / 2), 0, 0) * CFrame.Angles(0, -s * math.pi / 2, 0)
			table.insert(wedges, w)
		end
		table.insert(slabs, cut(block, wedges, false))
	end
	return cut(table.remove(slabs, 1) :: BasePart, slabs, true)
end

-- A soft curve through the points of a stem, as short pieces of wood. Gives back where it is and how thick at a height.
local function stem(points: { Vector3 }, thick: { number }, wood: { BasePart }, steps: number): (number) -> (Vector3, number)
	local n = #points
	local path: { Vector3 }, wide: { number } = {}, {}
	for i = 1, n - 1 do
		local a, b, c, d = points[math.max(1, i - 1)], points[i], points[i + 1], points[math.min(n, i + 2)]
		for k = 0, steps - 1 do
			local t = k / steps
			table.insert(path, 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ^ 2 + (3 * b - a - 3 * c + d) * t ^ 3))
			table.insert(wide, thick[i] + (thick[i + 1] - thick[i]) * t)
		end
	end
	table.insert(path, points[n])
	table.insert(wide, thick[n])
	for i = 1, #path - 1 do
		table.insert(wood, limb(path[i], path[i + 1], wide[i], wide[i + 1], 0.2))
	end
	return function(y: number): (Vector3, number)
		for i = 1, #path - 1 do
			if path[i + 1].Y >= y then
				local t = math.clamp((y - path[i].Y) / (path[i + 1].Y - path[i].Y), 0, 1)
				return path[i]:Lerp(path[i + 1], t), wide[i] + (wide[i + 1] - wide[i]) * t
			end
		end
		return path[#path], wide[#wide]
	end
end

function Elder.make(kind: number): Model
	local b = BUILDS[kind]
	local n = Random.new(520 + kind * 31)
	local m = Instance.new("Model")
	m.Name = "Elder" .. kind
	m.WorldPivot = CFrame.new()
	m:SetAttribute("Kind", "tree")
	m:SetAttribute("Tall", b.tall)
	m:SetAttribute("Wide", b.stems[1][2][4] * 2.1)
	m:SetAttribute("Leaf", b.falls)

	local function out(angle: number, far: number, high: number): Vector3
		return V(math.cos(angle) * far, high, math.sin(angle) * far)
	end
	local wood: { BasePart } = {}
	local stems: { { at: (number) -> (Vector3, number), low: number, high: number } } = {}
	for i, line in b.stems do
		local points: { Vector3 }, thick: { number } = {}, {}
		for _, p in line do
			table.insert(points, V(p[1], p[3], p[2]))
			table.insert(thick, p[4])
		end
		table.insert(stems, { at = stem(points, thick, wood, if i == 1 then 2 else 1), low = points[1].Y, high = points[#points].Y })
	end
	-- Roots: they leave the stem at the knee and wind into the ground.
	local foot, heel = b.stems[1][2][4], V(b.stems[1][2][1], 0, b.stems[1][2][2])
	for i = 1, b.roots do
		local a = i / b.roots * math.pi * 2 + n:NextNumber(-0.35, 0.35)
		local knee = heel + out(a, foot * 1.15, n:NextNumber(0.9, 1.5))
		table.insert(wood, limb(heel + out(a, foot * 0.3, n:NextNumber(2.6, 4)), knee, foot * 0.5, foot * 0.34, i))
		table.insert(wood, limb(knee, heel + out(a + n:NextNumber(-0.5, 0.5), foot * n:NextNumber(2, 2.9), -0.9), foot * 0.34, foot * 0.12, i))
	end

	local clear = CLEAR * b.tall / b.heights[1]
	local from = (Models:FindFirstChild(b.leaf) :: Model):FindFirstChild("Leaves") :: MeshPart
	local mid = V(b.mid[1], 0, b.mid[2])
	local count = 0
	for level, ring in b.rings do
		for i = 1, ring.count do
			count += 1
			local a = (ring.turn or level * 1.3) + (i - 1) / ring.count * math.pi * 2 + n:NextNumber(-0.25, 0.25)
			local wide = ring.wide * n:NextNumber(0.86, 1.16)
			local high = wide * b.flat * n:NextNumber(0.92, 1.1)
			local lean = n:NextNumber(0.05, 0.2)
			local at = mid + out(a, ring.far * n:NextNumber(0.84, 1.14), ring.y + n:NextNumber(-1.3, 1.3))
			at = V(at.X, math.max(at.Y, clear + high / 2 + wide * 0.5 * lean), at.Z)

			-- Its bough: from the nearest stem, sagging a little, then up into the cloud with a twist.
			local best, root, thick = math.huge, Vector3.zero, 1
			for _, s in stems do
				local y = ring.from + n:NextNumber(-0.8, 0.8)
				if y > s.low + 1 and y < s.high - 1 then
					local p, r = s.at(y)
					local d = ((p - at) * V(1, 0, 1)).Magnitude
					if d < best then
						best, root, thick = d, p, r
					end
				end
			end
			local tip = at - V(0, high * 0.16, 0)
			local way = tip - root
			local aside = V(-way.Z, 0, way.X)
			aside = if aside.Magnitude > 0.1 then aside.Unit * n:NextNumber(0.8, 1.8) * (if i % 2 == 0 then 1 else -1) else V(0.6, 0, 0)
			local one = root + way * V(0.36, 0.2, 0.36) + aside
			local two = root + way * V(0.7, 0.62, 0.7) - aside * 0.5
			thick = math.min(thick * 0.72, 1.05)
			table.insert(wood, limb(root, one, thick, thick * 0.74, i))
			table.insert(wood, limb(one, two, thick * 0.74, thick * 0.48, i))
			table.insert(wood, limb(two, tip, thick * 0.48, 0.12, i))
			if ring.far > 5 then
				table.insert(wood, limb(two, two + out(a + (if i % 2 == 0 then 0.9 else -0.9), wide * 0.3, math.max(1.5, at.Y - two.Y)), thick * 0.36, 0.1, i))
			end

			local p = from:Clone()
			p.Name = "Leaves"
			p.Size = V(wide, high, wide * n:NextNumber(0.9, 1.08))
			p.CFrame = CFrame.new(at) * CFrame.Angles(0, -a, 0) * CFrame.Angles(0, 0, -lean) * CFrame.Angles(0, n:NextNumber(0, 6.28), 0)
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
			local skin = p:FindFirstChildOfClass("SurfaceAppearance") :: any
			skin.Color = b.shades[if level == 1 then (if i % 3 == 0 then 2 else 1) elseif level == #b.rings then 3 else (if i % 2 == 0 then 3 else 2)]
			-- Weak phones leave every fourth cloud of the lowest storey out from a distance (Ease.luau).
			local more = level == 1 and i % 4 == 2 and #b.rings > 2
			p:SetAttribute("More", more)
			p.CastShadow = not more
			p.Parent = m
		end
	end
	for i = 1, b.props or 0 do -- thin roots that came down from the boughs
		local a = i / (b.props :: number) * math.pi * 2 + n:NextNumber(-0.3, 0.3)
		local far = n:NextNumber(5.4, 7.6)
		local top, sway = out(a, far, clear + 3), out(a + 0.3, far * 0.94, 7)
		table.insert(wood, limb(top, sway, 0.3, 0.24, i))
		table.insert(wood, limb(sway, out(a, far, -1.5), 0.24, 0.46, i))
	end

	local first = table.remove(wood, 1) :: BasePart
	local trunk = cut(first, wood, false)
	trunk.Name = "Trunk"
	trunk.UsePartColor = true
	pcall(function()
		(trunk :: any).SmoothingAngle = 62 -- round to the eye, though it has six sides
	end)
	trunk.Color, trunk.Material, trunk.MaterialVariant = b.bark, Enum.Material.Wood, "Bark"
	trunk.Anchored, trunk.CanCollide, trunk.CanTouch, trunk.CanQuery = true, false, false, false
	trunk.Parent = m
	return m
end

return Elder
