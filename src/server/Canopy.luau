--!strict
-- What grew after the houses were built: boughs that rise from their limbs and close over the roofs, ivy and moss along the
-- wood, a second crown round the trunk over the square, and the doors and cottages of the fairies.
local CollectionService = game:GetService("CollectionService")
local Build = require(script.Parent.Build)
local Fairy = require(script.Parent.Fairy)
local Forest = require(script.Parent.Forest)
local Plan = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").TreePlan)

local Canopy = {}
local V, C = Vector3.new, Color3.fromRGB
local small = Fairy.small
local TAU = math.pi * 2
type Bark = (parent: Instance, a: Vector3, b: Vector3, width: number, solid: boolean, name: string?, flat: boolean?) -> Part
type Spot = { at: Vector3, wide: number }

-- Points on a smooth curve through the given ones (Catmull-Rom), and how thick the wood is there.
local function curve(points: { Vector3 }, thick: number, thin: number, steps: number): { Spot }
	local out: { Spot } = {}
	local count = (#points - 1) * steps
	for n = 0, count do
		local i = math.min(n // steps, #points - 2) + 1
		local t = n / steps - (i - 1)
		local b, c = points[i], points[i + 1]
		local a, d = points[i - 1] or b * 2 - c, points[i + 2] or c * 2 - b
		local at = (b * 2 + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t * t + (b * 3 - a - c * 3 + d) * t * t * t) * 0.5
		table.insert(out, { at = at, wide = thick + (thin - thick) * (n / count) ^ 0.8 })
	end
	return out
end
Canopy.curve = curve

local function draw(m: Instance, bark: Bark, line: { Spot })
	for i = 2, #line do
		bark(m, line[i - 1].at, line[i].at, line[i].wide, false).CanQuery = false
	end
end
Canopy.draw = draw

-- A few leaves that move together. from is the wood they hang on.
local function cluster(parent: Instance, from: Vector3, tall: number): Model
	local m = Instance.new("Model")
	m.Name = "Bough"
	m.WorldPivot = CFrame.new(from)
	m:SetAttribute("Kind", "crown")
	m:SetAttribute("Tall", tall)
	m:SetAttribute("Leaf", C(104, 122, 58))
	CollectionService:AddTag(m, "Plant")
	m.Parent = parent
	return m
end

local function nearest(spots: { Spot }, p: Vector3): Spot
	local best, far = spots[1], math.huge
	for _, s in spots do
		local d = (s.at - p).Magnitude + math.max(0, s.at.Y - p.Y) * 0.8 -- twigs rather rise than fall
		if d < far then
			best, far = s, d
		end
	end
	return best
end

local LEAVES = { "BeechSlim", "Broadleaf", "BeechSlim" }

function Canopy.build(tree: Instance, base: Vector3, bark: Bark)
	local random = Random.new(41)
	local function n(a: number, b: number): number
		return random:NextNumber(a, b)
	end
	local function free(p: Vector3, room: number): boolean
		return not Plan.taken(p.X - base.X, p.Y - base.Y, p.Z - base.Z, room, true)
	end
	local function leaf(m: Instance, at: Vector3, across: number, room: number?, out: Vector3?): boolean
		if not free(at, room or across * 0.22) then
			return false
		end
		if not out and not free(at - V(0, across * 0.42, 0), 0) then
			return false -- its underside would hang into a room
		end
		local shade = C(168, 236, 118):Lerp(C(226, 255, 158), n(0, 1))
		if n(0, 1) < 0.07 then
			shade = C(255, 226, 130) -- a bough that has turned to gold
		end
		-- Leaves over leaves would shade each other black, so only every sixth casts a shadow.
		local p = Forest.spray(m, at, across, random, if across < 19 then LEAVES[random:NextInteger(1, #LEAVES)] else nil, shade)
		p.CastShadow = n(0, 1) < 0.16
		if out then
			-- Flat on a roof or a wall, and far enough off that no leaf comes through when the wind moves it.
			p.Size *= V(1, 0.6, 1)
			p.CFrame = CFrame.lookAlong(at + out * (p.Size.Y / 2 + 1.1), out) * CFrame.Angles(math.rad(-90), n(0, TAU), 0)
		end
		return true
	end

	-- ── Over the houses ─────────────────────────────────────────────────────
	for index, h in Plan.Houses do
		local m = Build.group(tree, "Arbor")
		local court = h.name == "Lookout"
		local function at(x: number, y: number, z: number): Vector3
			local p = Plan.beside(h, x, y, if court then z + 14 else z) -- its deck is longer
			return base + V(p[1], p[2], p[3])
		end
		-- Stems leave the limb behind the porch, bow out round the corners and meet over the ridge.
		local stems: { Spot } = {}
		local up = if court then 5 else 0
		for i, points in {
			{ at(0, -5, 23), at(12, 0, 28), at(22, 10, 24), at(21, 22, 13), at(13, 31 + up, 5), at(4, 34 + up, -3) },
			{ at(0, -5, 25), at(-13, 1, 29), at(-22.5, 11, 23), at(-20.5, 23, 11), at(-12, 32 + up, 3), at(-3, 34 + up, -5) },
			{ at(0, -4, 29), at(3, 9, 30), at(1, 22, 27), at(-3, 33 + up, 18), at(1, 37 + up, 6) },
			{ at(4, -3, 33), at(21, 4, 34), at(31, 13, 24), at(33, 21, 10) },
			{ at(-4, -3, 35), at(-22, 5, 35), at(-32, 14, 23), at(-33, 22, 9) },
		} do
			local line = curve(points, if i <= 3 then 3.6 else 2.9, 0.8, 4)
			draw(m, bark, line)
			table.move(line, 1, #line, #stems + 1, stems)
			-- Leaves at its end and wherever it is high enough.
			for k = 5, #line, 2 do
				local group = cluster(m, line[k].at, 16)
				leaf(group, line[k].at + V(n(-2, 2), n(1, 4), n(-2, 2)), if k < 9 then n(9, 13) else n(16, 23))
			end
		end
		-- Leaves lie on the house itself: over both slopes, down the back, along the eaves.
		local lay: { { number } } = {} -- x, y, z, and the way out of the wall
		if not court then
			for _, side in { -1, 1 } do
				for _, u in { 1, 6, 11, 16 } do
					for _, z in { -2.5, 4.5, 11.5, 18 } do
						if n(0, 1) < 0.95 and not (h.name == "Hearth" and u < 6 and z > 11) then
							local x = side * (u + n(-1.2, 1.2))
							table.insert(lay, { x, 26.4 - math.abs(x) * 1.035, z + n(-1.5, 1.5), side * 0.72, 0.69, 0 })
						end
					end
				end
				table.insert(lay, { side * 12, n(5, 8), 18.6, side * 0.4, 0, 0.9 })
				table.insert(lay, { side * 9, n(12, 15), 18.6, 0, 0, 1 })
			end
			table.insert(lay, { n(-2, 2), 20, 18.6, 0, 0, 1 })
		end
		for _, l in lay do
			local across = n(13, 18)
			local p = at(l[1], l[2], l[3])
			local out = (at(l[1] + l[4], l[2] + l[5], l[3] + l[6]) - p).Unit
			p += out * 0.5
			local from = nearest(stems, p)
			local group = cluster(m, from.at, 14)
			if leaf(group, p, across, 0, out) and (from.at - p).Magnitude < 19 then
				local twig = bark(group, from.at, p + out * 2.6, math.min(from.wide * 0.5, 0.8), false, "Twig")
				twig.CanTouch, twig.CanQuery, twig.CastShadow = false, false, false
			end
		end
		if not court then
			-- Wisteria falls over the eaves, not in front of the windows.
			for _, side in { -1, 1 } do
				for i = 0, 8 do
					local z = -5.5 + i * 3 + n(-0.6, 0.6)
					Forest.wisteria(m, at(side * (17.9 + n(-0.2, 0.2)), 10.2, z), if i % 3 == 0 then n(2.8, 3.5) else n(1.6, 2.6), random)
				end
			end
			-- Somebody small lives beside every house.
			local s = if index % 2 == 0 then 1 else -1
			local hook = nearest(stems, at(s * 23, 22, 15)).at
			Fairy.cottage(m, hook, 8, at(0, 0, -30), ({ C(120, 78, 50), C(104, 96, 62), C(116, 66, 60), C(96, 82, 112) })[index])
		end

		-- ── Along the limb ──────────────────────────────────────────────────
		local limb: { Vector3 } = {}
		for i, p in Plan.limb(h) do
			if i >= 4 then
				table.insert(limb, base + V(p[1], p[2], p[3]))
			end
		end
		local line = curve(limb, 9.4, 4.6, 5)
		local ahead = (limb[#limb] - limb[1]).Unit
		local side = ahead:Cross(Vector3.yAxis).Unit
		-- Two old creepers wind round it.
		for s = 0, 1 do
			local last: Vector3? = nil
			for i, spot in line do
				local turn = i * 0.62 + s * math.pi + index
				local p = spot.at + side * math.cos(turn) * spot.wide * 0.52 + Vector3.yAxis * math.sin(turn) * spot.wide * 0.52
				if last then
					bark(m, last, p, 1.25 - i * 0.02, false, nil, true).CanQuery = false
				end
				last = p
			end
		end
		for i, spot in line do
			local w = spot.wide
			-- Moss on its back, ivy down its flanks.
			for _ = 1, 2 do
				local p = spot.at + side * n(-0.3, 0.3) * w + ahead * n(-3, 3) + Vector3.yAxis * w * 0.45
				small(Build.egg(m, "Moss", V(n(2, 4.4), n(0.5, 1), n(2, 5)), CFrame.lookAt(p, p + ahead), C(72, 94, 48):Lerp(C(108, 122, 60), n(0, 1)), Enum.Material.LeafyGrass))
			end
			local s = if i % 2 == 0 then 1 else -1
			local flank = spot.at + side * s * w * 0.62 - V(0, w * 0.15, 0)
			if i % 3 ~= 0 then
				local group = cluster(m, spot.at, 12)
				leaf(group, flank + V(0, n(-1.5, 0.5), 0), n(7.5, 11), 1)
			end
			-- Long vines hang under it.
			if i % 3 == 1 then
				Fairy.vine(m, spot.at + side * s * w * 0.3 - V(0, w * 0.4, 0), n(6, 13), random, i % 2 == 0)
			end
			if i % 5 == 3 then
				for k = 0, 2 do
					Fairy.toadstool(m, CFrame.new(spot.at - side * s * w * (0.42 - k * 0.12) + ahead * (k * 1.1) + V(0, w * 0.36 + k * 0.4, 0)), n(0.8, 1.5), C(46, 90, 84), true)
				end
			end
		end
		-- Side branches past the house, each with a head of leaves, so the limb never ends bare.
		for i = 1, 7 do
			local spot = line[math.min(#line, #line - 16 + i * 2)]
			local s = if i % 2 == 0 then 1 else -1
			local far = n(17, 27)
			local a = spot.at
			local tip = a + side * s * far + ahead * n(3, 11) + V(0, n(5, 15), 0)
			local arm = curve({ a, a + side * s * far * 0.45 + V(0, n(0, 2), 0) + ahead * 2, tip }, math.min(2.6, spot.wide * 0.6), 0.7, 4)
			draw(m, bark, arm)
			local group = cluster(m, arm[4].at, 18)
			leaf(group, tip, n(20, 28))
			leaf(group, arm[6].at + V(n(-3, 3), n(3, 6), n(-3, 3)), n(15, 21))
			leaf(group, arm[7].at - V(0, n(2, 5), 0) + ahead * n(-6, 6), n(12, 17))
		end
	end

	-- ── Round the trunk ─────────────────────────────────────────────────────
	-- A second, lower crown: branches all the way up the bare wood between the square and the great limbs.
	local heart = Build.group(tree, "Heartwood")
	local function on(a: number, r: number, y: number): Vector3
		return base + V(math.cos(a) * r, y, math.sin(a) * r)
	end
	local tips: { Vector3 } = {}
	for i = 0, 19 do
		local a, y = i * 2.39996 + 0.4, 91 + (i * 5 % 20) * 2
		local r = Plan.girth(y)
		local reach = n(34, 52) * (1 - (y - 91) / 140)
		local bend = n(-0.3, 0.3)
		local line = curve({ on(a, r - 5, y - 3), on(a + bend * 0.2, r + reach * 0.3, y + 3), on(a + bend * 0.6, r + reach * 0.66, y + 8), on(a + bend, r + reach, y + 10 + n(0, 5)) }, 4.4 - i * 0.06, 1, 4)
		draw(heart, bark, line)
		for k = 4, #line, 3 do
			local p = line[k].at
			local group = cluster(heart, p, 18)
			local outward = (p - on(a, 0, p.Y - base.Y)).Unit
			local across = Vector3.yAxis:Cross(V(outward.X, 0, outward.Z).Unit)
			for s = -1, 1 do
				local tip = p + across * s * n(6, 11) + V(0, n(3, 7) - math.abs(s) * 1.5, 0)
				if (s ~= 0 or k > 6) and leaf(group, tip, n(18, 27), 1) then
					local twig = bark(group, p, tip, 0.7, false, "Twig")
					twig.CanTouch, twig.CanQuery, twig.CastShadow = false, false, false
				end
			end
		end
		if i % 4 ~= 3 then
			table.insert(tips, line[7].at)
		end
		table.insert(tips, line[11].at)
	end
	-- Leaves in the fork where the trunk parts, and clouds between the great limbs.
	for i = 0, 15 do
		local a = i * 2.39996
		local p = on(a, 15 + (i % 4) * 6, 126 + (i % 5) * 7)
		local group = cluster(heart, on(a, 9, 122), 20)
		leaf(group, p, n(22, 32))
	end
	for i = 0, 13 do
		local a = i * 2.39996 + 1
		local p = on(a, 34 + i * 5.2, 142 + (i * 7 % 13) * 3.4)
		if free(p, 12) then
			Forest.cloud(heart, p, n(46, 62), random)
		end
	end
	-- Vines and lights hang from them over the square, high above every head.
	for i, from in tips do
		local clear = from.Y - base.Y - (Plan.Ring.y + 17)
		if clear > 5 then
			if i % 5 == 2 then
				Fairy.cottage(heart, from, math.min(n(6, 11), clear), from + (from - base) * V(1, 0, 1), ({ C(120, 78, 50), C(104, 96, 62), C(116, 66, 60) })[i % 3 + 1])
			else
				Fairy.vine(heart, from, math.min(n(7, 16), clear), random, i % 2 == 0)
			end
		end
	end
	-- Creepers climb the bark, with flowers in them.
	for s = 0, 5 do
		local start = s / 6 * TAU + 0.5
		local last: Vector3? = nil
		for i = 0, 14 do
			local y = 88 + i * 2.9
			local p = on(start + math.sin(i * 0.5 + s) * 0.22, Plan.girth(y) - 0.6, y)
			if last then
				bark(heart, last, p, 0.8, false, nil, true).CanQuery = false
			end
			if i % 3 == 1 then
				Forest.wisteria(heart, p + (p - base) * V(1, 0, 1) * 0.02, n(1.8, 3), random)
			end
			last = p
		end
	end
	-- Round doors in the trunk, found by feeling for the bark from outside.
	local feel = RaycastParams.new()
	feel.FilterType = Enum.RaycastFilterType.Include
	feel.FilterDescendantsInstances = { tree }
	local colors = { C(110, 52, 48), C(58, 88, 82), C(120, 92, 50), C(88, 70, 112), C(74, 92, 58) }
	-- The world is still being made outside the workspace, and there is nothing to feel there.
	local before = tree.Parent
	tree.Parent = workspace
	for i = 0, 8 do
		local a = i / 9 * TAU + 0.35
		local y = Plan.Ring.y + 12.5 + (i * 4 % 9) * 1.5
		if math.abs((a - Plan.Heart.angle + math.pi) % TAU - math.pi) < 0.5 then
			continue -- the library's own door is there
		end
		local from = on(a, 40, y)
		local hit = workspace:Raycast(from, (on(a, 0, y) - from) * 0.8, feel)
		if hit then
			local p = V(hit.Position.X, from.Y, hit.Position.Z)
			Fairy.door(heart, CFrame.lookAt(p, V(from.X, p.Y, from.Z)), colors[i % #colors + 1])
		end
	end
	-- Ivy over the bare bark behind the stalls, up to the first branches.
	for i = 0, 41 do
		local a, y = i * 2.39996, Plan.Ring.y + 13 + (i * 11 % 42) * 0.42
		local off = math.abs((a - Plan.Heart.angle + math.pi) % TAU - math.pi)
		local from = on(a, 40, y)
		local hit = workspace:Raycast(from, (on(a, 0, y) - from) * 0.8, feel)
		if hit and off > 0.36 and hit.Instance.Name == "Wood" then
			local group = cluster(heart, hit.Position, 12)
			Forest.spray(group, hit.Position + hit.Normal * 0.5, n(5, 8.5), random, LEAVES[i % 3 + 1], C(150, 220, 108):Lerp(C(210, 255, 150), n(0, 1))).CastShadow = false
			if i % 4 == 0 then
				Forest.wisteria(group, hit.Position + hit.Normal * 0.9, n(1.8, 3), random)
			end
		end
	end
	tree.Parent = before
end

return Canopy
