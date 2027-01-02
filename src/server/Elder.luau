--!strict
-- The trees of the old forest. Seven builds that share nothing but their bark: each has its own stem, drawn as a soft curve
-- from splayed roots, its own boughs and its own crown. Each is cut once from simple pieces and then only copied, so a
-- whole forest of them costs hardly more to draw than seven trees.
local Models = game:GetService("ServerStorage"):WaitForChild("Nature")

local Elder = {}
local V = Vector3.new
local RGB = Color3.fromRGB

-- "stem" runs through these points: how far it leans, how far aside, how high, how thick. Boughs leave it between "low" and
-- "high"; "reach" and "rise" say how far out and up they go, "side" draws them all toward the lean. "tuft" is how wide a
-- cloud of leaves is, and "flat" how tall for its width.
type Build = {
	name: string, tall: number, heights: { number }, room: number, stem: { { number } }, twin: { { number } }?,
	low: number, high: number, boughs: number, reach: number, rise: number, side: number, roots: number,
	leaf: string, tuft: { number }, flat: number, tint: Color3, bark: Color3,
}
local BUILDS: { Build } = {
	{ name = "oak", tall = 31, heights = { 27, 35 }, room = 12.5, roots = 5,
		stem = { { 0, 0, -2, 3 }, { 0.2, 0, 1.5, 2.5 }, { 1, 0.3, 6, 2.1 }, { 0.8, 0.8, 11, 1.8 }, { -0.2, 0.6, 16, 1.2 }, { 0.2, 0, 23, 0.25 } },
		low = 10, high = 18, boughs = 7, reach = 9.5, rise = 4.6, side = 0, leaf = "Broadleaf", tuft = { 16, 20 }, flat = 0.6, tint = RGB(206, 232, 150), bark = RGB(196, 158, 128) },
	{ name = "gnarled", tall = 27, heights = { 23, 31 }, room = 11.5, roots = 6,
		stem = { { 0, 0, -2, 3.7 }, { 0.5, 0.4, 2, 3 }, { 1.9, 1.5, 6, 2.5 }, { 0.6, 2.7, 10, 2.1 }, { -1.5, 1.2, 14, 1.4 }, { -1.2, -0.8, 20, 0.25 } },
		low = 8.5, high = 16, boughs = 6, reach = 8.5, rise = 3.4, side = 0.25, leaf = "Maple", tuft = { 13, 19 }, flat = 0.55, tint = RGB(184, 220, 138), bark = RGB(176, 146, 124) },
	{ name = "twin", tall = 34, heights = { 30, 39 }, room = 12, roots = 5,
		stem = { { 0, 0, -2, 3 }, { 0.2, 0, 1.5, 2.6 }, { 1.5, 0.2, 6, 1.9 }, { 4.2, 0.5, 13, 1.5 }, { 5.2, 0.2, 20, 1 }, { 5, 0, 27, 0.2 } },
		twin = { { 0, 0, 1, 2.2 }, { -1.4, -0.2, 6, 1.6 }, { -3.8, -0.8, 11.5, 1.25 }, { -4.2, -0.4, 17, 0.8 }, { -5, 0, 22, 0.2 } },
		low = 12, high = 21, boughs = 6, reach = 7.5, rise = 4.6, side = 0, leaf = "Maple", tuft = { 13, 17 }, flat = 0.62, tint = RGB(214, 236, 146), bark = RGB(204, 172, 144) },
	{ name = "leaning", tall = 27, heights = { 24, 31 }, room = 11, roots = 5,
		stem = { { 0, 0, -2, 2.6 }, { 0.3, 0, 1.5, 2.1 }, { 2.4, 0.4, 6.5, 1.75 }, { 5.6, 0.6, 11.5, 1.45 }, { 8.2, 0.2, 16, 1 }, { 9.5, 0, 21, 0.2 } },
		low = 11, high = 17, boughs = 6, reach = 8, rise = 4, side = 0.55, leaf = "Broadleaf", tuft = { 13, 18 }, flat = 0.52, tint = RGB(190, 224, 156), bark = RGB(184, 158, 138) },
	{ name = "umbrella", tall = 33, heights = { 29, 38 }, room = 13, roots = 4,
		stem = { { 0, 0, -2, 2.4 }, { 0, 0.2, 1.5, 1.9 }, { -0.6, 0.6, 8, 1.55 }, { 0.3, 0.9, 15, 1.35 }, { 0.8, 0.2, 21, 1 }, { 0.8, 0, 27, 0.2 } },
		low = 16, high = 21, boughs = 7, reach = 11, rise = 7.5, side = 0, leaf = "Maple", tuft = { 14, 19 }, flat = 0.4, tint = RGB(172, 214, 142), bark = RGB(200, 160, 130) },
	{ name = "tall", tall = 42, heights = { 38, 47 }, room = 9.5, roots = 4,
		stem = { { 0, 0, -2, 2.2 }, { 0.1, 0, 1.5, 1.75 }, { 0.9, 0.3, 10, 1.45 }, { 0.3, 1, 19, 1.2 }, { -0.6, 0.5, 28, 0.85 }, { 0, 0, 37, 0.2 } },
		low = 17, high = 33, boughs = 7, reach = 5.2, rise = 3.6, side = 0, leaf = "Broadleaf", tuft = { 11, 15 }, flat = 0.78, tint = RGB(180, 222, 152), bark = RGB(190, 164, 144) },
	{ name = "young", tall = 23, heights = { 20, 26 }, room = 7.5, roots = 3,
		stem = { { 0, 0, -2, 1.5 }, { 0.1, 0, 1.5, 1.15 }, { 0.7, 0.2, 7, 0.95 }, { 0.2, 0.5, 12, 0.7 }, { 0.3, 0, 18, 0.15 } },
		low = 10, high = 14, boughs = 4, reach = 3.8, rise = 3.2, side = 0, leaf = "Maple", tuft = { 9.5, 12.5 }, flat = 0.76, tint = RGB(222, 240, 148), bark = RGB(206, 182, 156) },
}
Elder.Kinds = #BUILDS
Elder.Young = #BUILDS
-- How near another tree may stand, and how tall each grows.
function Elder.room(kind: number): number
	return BUILDS[kind].room
end
function Elder.height(kind: number, random: Random): number
	return random:NextNumber(BUILDS[kind].heights[1], BUILDS[kind].heights[2])
end
local CLEAR = 12.5 -- no leaf hangs lower than this over the ground, on the smallest of a kind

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
	m:SetAttribute("Wide", b.stem[2][4] * 2.1)

	local function out(angle: number, far: number, high: number): Vector3
		return V(math.cos(angle) * far, high, math.sin(angle) * far)
	end
	local wood: { BasePart } = {}
	local stems: { (number) -> (Vector3, number) } = {}
	for i, line in { b.stem, b.twin or {} } :: { { { number } } } do
		if #line > 0 then
			local points: { Vector3 }, thick: { number } = {}, {}
			for _, p in line do
				table.insert(points, V(p[1], p[3], p[2]))
				table.insert(thick, p[4])
			end
			table.insert(stems, stem(points, thick, wood, if i == 1 then 2 else 1))
		end
	end
	-- Roots: they leave the stem at the knee and run into the ground.
	local foot = b.stem[2][4]
	for i = 1, b.roots do
		local a = i / b.roots * math.pi * 2 + n:NextNumber(-0.35, 0.35)
		table.insert(wood, limb(out(a, foot * 0.35, n:NextNumber(2.4, 3.6)), out(a + n:NextNumber(-0.25, 0.25), foot * n:NextNumber(1.9, 2.6), -0.9), foot * 0.52, foot * 0.16, i))
	end

	-- Where, how wide, which way it reaches, and whether the crown keeps its shape without it: weak phones leave those out
	-- from a distance (Ease.luau). One cloud costs some four thousand triangles however large it is, so few and large ones.
	local clear = CLEAR * b.tall / b.heights[1]
	local tufts: { { any } } = {}
	for _, at in stems do
		local tip = at(1e3)
		table.insert(tufts, { tip + V(0, 0.5, 0), b.tuft[2] * 0.92, 0, false })
	end
	for i = 1, b.boughs do
		local on = stems[(i - 1) % #stems + 1]
		local t = (i - 1) / (b.boughs - 1)
		local from, thick = on(b.low + (b.high - b.low) * t + n:NextNumber(-0.7, 0.7))
		-- No two alike: one long and low, the next short and steep.
		local a = i * 2.4 + n:NextNumber(-0.4, 0.4)
		a = math.atan2(math.sin(a), math.cos(a)) * (1 - b.side) -- zero is the way it leans
		local reach = b.reach * n:NextNumber(0.72, 1.2) * (1 - t * 0.3)
		local rise = b.rise * n:NextNumber(0.7, 1.35)
		thick = math.min(thick * 0.68, 1.3)
		local elbow = from + out(a, reach * 0.55, rise * 0.45)
		local tip = elbow + out(a + n:NextNumber(-0.45, 0.45), reach * 0.5, rise * 0.75)
		-- Every bough runs up into its leaves, which have to stay above people's heads.
		tip = V(tip.X, math.max(tip.Y, clear + 3.5 + n:NextNumber(0, 1.5)), tip.Z)
		elbow = V(elbow.X, math.max(elbow.Y, from.Y + (tip.Y - from.Y) * 0.42), elbow.Z)
		table.insert(wood, limb(from, elbow, thick, thick * 0.68, i))
		table.insert(wood, limb(elbow, tip, thick * 0.66, 0.14, i))
		if i % 2 == 1 and kind ~= Elder.Young then
			local side = elbow + out(a + 0.9, reach * 0.42, rise * 0.7)
			table.insert(wood, limb(elbow, V(side.X, math.max(side.Y, clear + 4), side.Z), thick * 0.5, 0.12, i + 1))
		end
		table.insert(tufts, { tip + V(0, 1, 0), n:NextNumber(b.tuft[1], b.tuft[2]), a, i % 3 == 0 })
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

	local from = (Models:FindFirstChild(b.leaf) :: Model):FindFirstChild("Leaves") :: MeshPart
	for i, t in tufts do
		local p = from:Clone()
		p.Name = "Leaves"
		p.Size = from.Size * (t[2] / math.max(from.Size.X, from.Size.Z))
		p.Size = V(p.Size.X, t[2] * b.flat * n:NextNumber(0.9, 1.12), p.Size.Z)
		local at: Vector3 = t[1]
		at = V(at.X, math.max(at.Y, clear + p.Size.Y / 2 + t[2] * 0.09), at.Z)
		p.CFrame = CFrame.new(at) * CFrame.Angles(0, -t[3], 0) * CFrame.Angles(0, 0, n:NextNumber(-0.2, -0.02)) * CFrame.Angles(0, i * 2.4, 0)
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
		local skin = p:FindFirstChildOfClass("SurfaceAppearance") :: any
		skin.Color = b.tint
		p:SetAttribute("More", t[4])
		p.CastShadow = not t[4] -- the others already shade the ground
		p.Parent = m
	end
	return m
end

return Elder
