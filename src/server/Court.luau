--!strict
-- The fairy court: the open house of the village, where people meet. Eight living stems close over a floor laid as a flower.
-- Under a roof of green and gold nine light chairs stand round a moonwell; the more people sit there, the more fairies come
-- (Fairies.luau). cf stands on the middle of the deck and looks at the trunk (-Z).
local CollectionService = game:GetService("CollectionService")
local Build = require(script.Parent.Build)
local Canopy = require(script.Parent.Canopy)
local Fairy = require(script.Parent.Fairy)
local Forest = require(script.Parent.Forest)
local Rooms = require(script.Parent.Rooms)

local Court = {}
local V, C = Vector3.new, Color3.fromRGB
local part, rod, ball, egg, small = Build.part, Build.rod, Build.ball, Build.egg, Fairy.small
local wood, metal, smooth, cloth = Enum.Material.Wood, Enum.Material.Metal, Enum.Material.SmoothPlastic, Enum.Material.SmoothPlastic
local HONEY, PALE, WALNUT, BRASS, BARK = C(186, 152, 112), C(150, 130, 108), C(88, 66, 54), C(196, 154, 86), C(150, 134, 122)
local TAU = math.pi * 2

-- A light walnut chair: four slim legs, a round ivory cushion, and one bent rail that carries the back. Looks along -Z.
local function chair(m: Instance, at: CFrame, pillow: Color3?)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			local top, foot = at * V(x * 0.72, 1.32, z * 0.68), at * V(x * 1.02, 0.02, z * 0.98)
			small(rod(m, "Leg", top, foot, 0.17, WALNUT, wood))
			small(rod(m, "Tip", foot:Lerp(top, 0.16), foot, 0.2, BRASS, metal))
		end
	end
	small(rod(m, "Seat", at * V(0, 1.3, 0), at * V(0, 1.46, 0), 2.5, WALNUT, wood))
	small(rod(m, "Cushion", at * V(0, 1.46, 0), at * V(0, 1.72, 0), 2.3, Fairy.Cream, cloth))
	small(egg(m, "Cushion", V(2.3, 0.36, 2.3), at * CFrame.new(0, 1.72, 0), Fairy.Cream, cloth))
	local last: Vector3? = nil
	for i = -6, 6 do
		local a = i / 6 * math.rad(108)
		local p = at * V(math.sin(a) * 1.3, 3.5 - math.abs(i / 6) ^ 1.8 * 0.85, math.cos(a) * 1.22 + 0.12)
		if last then
			small(rod(m, "Rail", last, p, 0.2, WALNUT, wood))
		end
		small(ball(m, "Rail", p, if math.abs(i) == 6 then 0.27 else 0.2, WALNUT, wood))
		if i % 2 == 0 then
			small(rod(m, "Spindle", at * V(math.sin(a) * 1.08, 1.4, math.cos(a) * 1.02), p, 0.09, WALNUT, wood))
		end
		last = p
	end
	if pillow then
		small(egg(m, "Pillow", V(1.35, 0.95, 0.42), at * CFrame.new(0, 2.25, 0.82) * CFrame.Angles(math.rad(12), 0, 0), pillow, cloth))
	end
	CollectionService:AddTag(Build.seat(m, "Sit", at * CFrame.new(0, 1.85, -0.1), V(1.8, 0.2, 1.8)), "CourtSeat")
end

-- The floor: boards in three rings with brass between them, and a flower of eight petals round the well.
local function floor(m: Instance, mid: CFrame, random: Random)
	local rings = { { 2.6, 6.2, 24 }, { 6.2, 11.6, 40 }, { 11.6, 17.4, 56 } }
	for b, r in rings do
		for i = 0, r[3] - 1 do
			local a = i / r[3] * TAU
			local tone = if b == 2 then PALE:Lerp(WALNUT, random:NextNumber(0, 0.25)) elseif b == 1 then HONEY:Lerp(WALNUT, 0.35 + random:NextNumber(0, 0.15)) else HONEY:Lerp(PALE, random:NextNumber(0, 0.5))
			small(part(m, "Inlay", V(TAU * r[2] / r[3] + 0.03, 0.06, r[2] - r[1]), mid * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.03 + (i % 2) * 0.012, -(r[1] + r[2]) / 2), tone, wood))
		end
		local count = 28 + b * 8
		for i = 0, count - 1 do
			small(part(m, "Seam", V(TAU * r[2] / count + 0.04, 0.05, 0.16), mid * CFrame.Angles(0, i / count * TAU, 0) * CFrame.new(0, 0.07, -r[2]), BRASS, metal))
		end
	end
	for i = 0, 7 do
		local turn = mid * CFrame.Angles(0, i / 8 * TAU, 0)
		small(egg(m, "Petal", V(2.9, 0.1, 7.4), turn * CFrame.new(0, 0.07, -9.6), if i % 2 == 0 then C(52, 88, 88) else C(96, 76, 58), wood))
		small(part(m, "Vein", V(0.1, 0.05, 6.4), turn * CFrame.new(0, 0.11, -9.6), BRASS, metal))
		small(egg(m, "Leaf", V(1.3, 0.1, 3.6), turn * CFrame.Angles(0, TAU / 16, 0) * CFrame.new(0, 0.07, -14), C(98, 118, 80), wood))
	end
end

-- Water that shines from below, in a bowl with a round table for its rim.
local function moonwell(m: Instance, mid: CFrame, random: Random)
	rod(m, "Bowl", mid * V(0, 0, 0), mid * V(0, 1.05, 0), 3.6, WALNUT, wood)
	small(egg(m, "Bowl", V(4.9, 1.3, 4.9), mid * CFrame.new(0, 0.66, 0), C(110, 86, 68), wood))
	for i = 0, 15 do
		local turn = mid * CFrame.Angles(0, i / 16 * TAU, 0)
		local p = part(m, "Rim", V(1.34, 0.2, 1.3), turn * CFrame.new(0, 1.62 + (i % 2) * 0.008, -2.72), HONEY:Lerp(PALE, (i % 3) / 3), wood)
		p.CastShadow = false
		small(part(m, "Edge", V(1.36, 0.1, 0.1), turn * CFrame.new(0, 1.7, -3.38), BRASS, metal))
	end
	small(rod(m, "Glow", mid * V(0, 1.2, 0), mid * V(0, 1.44, 0), 4.1, C(16, 62, 74), Enum.Material.Neon))
	local water = small(rod(m, "Water", mid * V(0, 1.45, 0), mid * V(0, 1.53, 0), 4.2, C(150, 214, 220), Enum.Material.Glass))
	water.Transparency, water.Reflectance = 0.45, 0.2
	Build.glow(water, 13, 0.22, C(130, 214, 226))
	Fairy.home(water)
	for i = 0, 2 do -- lotus lights that float on it
		local at = mid * CFrame.Angles(0, i * 2.2, 0) * CFrame.new(0, 1.58, -1.05)
		for k = 0, 5 do
			small(egg(m, "Lotus", V(0.3, 0.1, 0.62), at * CFrame.Angles(0, k / 6 * TAU, 0) * CFrame.new(0, 0.06, -0.3) * CFrame.Angles(math.rad(28), 0, 0), if k % 2 == 0 then C(236, 204, 140) else Fairy.Cream, smooth))
		end
		small(egg(m, "Wick", V(0.14, 0.3, 0.14), at * CFrame.new(0, 0.2, 0), Build.Flame, Enum.Material.Neon))
	end
	-- Tea for whoever comes.
	Rooms.kettle(m, (mid * CFrame.Angles(0, 0.35, 0)) * V(0, 1.74, -2.75), C(140, 150, 176))
	for i = 1, 6 do
		Rooms.mug(m, (mid * CFrame.Angles(0, 0.35 + i * 0.86, 0)) * V(0, 1.72, -2.8), ({ Fairy.Teal, Fairy.Honey, Fairy.Cream, Fairy.Sage })[i % 4 + 1])
	end
	local motes = Instance.new("ParticleEmitter")
	motes.Name = "Motes"
	motes.Rate, motes.Lifetime, motes.Speed, motes.SpreadAngle = 5, NumberRange.new(3, 5), NumberRange.new(1.2, 2.2), Vector2.new(16, 16)
	motes.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.3, 0.17), NumberSequenceKeypoint.new(1, 0) })
	motes.Color, motes.LightEmission, motes.LightInfluence, motes.Brightness = ColorSequence.new(C(170, 236, 230), C(255, 214, 170)), 1, 0, 2
	motes.Shape, motes.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
	local above = small(part(m, "Air", V(3.4, 0.2, 3.4), mid * CFrame.new(0, 1.7, 0), C(255, 255, 255), smooth))
	above.Transparency = 1
	motes.Parent = above
	CollectionService:AddTag(motes, "CourtMotes")
end

-- A crescent moon to sit in, for two and a photo.
local function moon(m: Instance, at: CFrame)
	local last: Vector3?, was = nil, 0
	for i = 0, 18 do
		local t = i / 18
		local a = math.rad(-196 + 212 * t)
		local p = at * V(math.cos(a) * 3.5, 4.3 + math.sin(a) * 3.5, 0)
		local thick = 0.22 + 1.25 * math.sin(t * math.pi) ^ 1.4
		if last then
			small(rod(m, "Moon", last, p, (thick + was) / 2, C(232, 200, 150), smooth))
			small(ball(m, "Moon", p, thick, C(232, 200, 150), smooth))
		end
		last, was = p, thick
	end
	for _, x in { -1.1, 1.1 } do
		small(egg(m, "Cushion", V(2, 0.6, 1.9), at * CFrame.new(x, 1.62, -0.1) * CFrame.Angles(0, 0, x * 0.12), if x < 0 then Fairy.Teal else Fairy.Honey, cloth))
		Build.seat(m, "Sit", at * CFrame.new(x, 1.98, -0.2), V(1.8, 0.2, 1.6))
	end
	part(m, "Foot", V(3, 0.7, 1.7), at * CFrame.new(0, 0.35, 0), WALNUT, wood)
	for i = 0, 2 do
		local hang = at * V(-1.3 + i * 1.1, 7.2 - (i % 2) * 0.4, 0)
		small(rod(m, "Thread", hang + V(0, 2, 0), hang, 0.04, BRASS, metal))
		small(part(m, "Star", V(0.42, 0.42, 0.1), CFrame.new(hang) * at.Rotation * CFrame.Angles(0, 0, math.rad(45)), C(226, 170, 90), Enum.Material.Neon))
	end
end

function Court.build(parent: Instance, cf: CFrame, random: Random)
	local m = Build.group(parent, "Court")
	local mid = cf * CFrame.new(0, 0, 13)
	floor(m, mid, random)
	moonwell(m, mid, random)
	for i = 1, 9 do
		chair(m, mid * CFrame.Angles(0, i / 10 * TAU, 0) * CFrame.new(0, 0.08, -9.6) * CFrame.Angles(0, math.pi, 0), if i % 2 == 0 then Fairy.Teal else nil)
	end

	-- Eight stems, each a pair of twisted ones, and a crown where they meet.
	local crown = mid * V(0, 24, 0)
	local function bark(p: Instance, a: Vector3, b: Vector3, wide: number, solid: boolean): Part
		local limb = small(rod(p, "Stem", a, b, wide, BARK:Lerp(WALNUT, random:NextNumber(0, 0.3)), wood))
		limb.MaterialVariant, limb.CanCollide = "Bark", solid
		local knot = small(ball(p, "Stem", b, wide * 0.96, limb.Color, wood))
		knot.MaterialVariant = "Bark"
		return limb
	end
	local function rib(i: number, r: number, y: number): Vector3
		return (mid * CFrame.Angles(0, (i + 0.5) / 8 * TAU, 0)) * V(0, y, -r)
	end
	for i = 0, 7 do
		local line = Canopy.curve({ rib(i, 16.9, -0.4), rib(i, 17.7, 7), rib(i, 17.2, 13.4), rib(i, 12, 19.8), rib(i, 2.4, 23.4) }, 1.5, 0.6, 4)
		for k = 2, #line do
			bark(m, line[k - 1].at, line[k].at, line[k].wide, k < 6)
		end
		local last: Vector3? = nil
		for k, spot in line do
			local a = k * 0.8 + i
			local p = spot.at + V(math.cos(a), math.sin(a) * 0.4, math.sin(a)) * (spot.wide * 0.62)
			if last then
				small(rod(m, "Creeper", last, p, 0.34, C(104, 112, 76), wood))
			end
			last = p
		end
		-- Roof of leaves, thick at the shoulders, with an eye of sky left in the middle.
		local group = Instance.new("Model")
		group.Name = "Bough"
		group.WorldPivot = CFrame.new(rib(i, 17, 13))
		group:SetAttribute("Kind", "crown")
		group:SetAttribute("Tall", 22)
		group:SetAttribute("Leaf", C(150, 170, 84))
		CollectionService:AddTag(group, "Sway")
		group.Parent = m
		-- Young green, and every other bough turned to gold.
		local gold = C(255, 222, 122):Lerp(C(255, 240, 160), random:NextNumber())
		local fresh = C(176, 240, 120):Lerp(C(224, 255, 156), random:NextNumber())
		Forest.spray(group, rib(i, 18, 17.6), random:NextNumber(12, 14), random, "BeechSlim", if i % 2 == 0 then gold else fresh)
		Forest.spray(group, rib(i, 11.6, 22.6), random:NextNumber(12, 14), random, "Beech", fresh)
		Forest.spray(group, rib(i + 0.5, 16.2, 20), random:NextNumber(12, 14), random, "BeechSlim", fresh)
		Forest.spray(group, rib(i + 0.5, 19, 16.4), random:NextNumber(7, 9), random, "BeechSlim", if i % 2 == 0 then fresh else gold)
		-- Garlands from stem to stem, with wisteria and lights in them. The way in (7 to 0) and the bridges stay clear.
		local a, b = rib(i, 17.4, 12.6), rib(i + 1, 17.4, 12.6)
		Rooms.bulbs(m, a, b, if i == 7 then 0.2 else 1.1, 16)
		for k = 2, if i % 2 == 0 then 3 else 0 do
			local t = k / 5
			local at = a:Lerp(b, t) + V(0, 0.8 - 4.4 * t * (1 - t), 0)
			Forest.wisteria(m, at, random:NextNumber(1.8, 2.8), random)
		end
		-- A bellflower at every stem, and a small garden at its foot.
		Fairy.bell(m, rib(i, 16, 14.6), 2.6, 1.6, if i % 2 == 0 then Fairy.Cream else Fairy.Honey, if i % 2 == 0 then 0.14 else nil)
		local foot = mid * CFrame.Angles(0, (i + 0.5) / 8 * TAU, 0) * CFrame.new(0, 0, -17)
		small(egg(m, "Moss", V(3.8, 0.9, 3), foot * CFrame.new(0, 0.1, 0), C(84, 106, 58), Enum.Material.LeafyGrass))
		-- A white rose climbs the stem out of moss and ferns, and a glass lantern stands beside it.
		Forest.put(m, "Fern", foot * CFrame.new(1.5, 0.1, 0.5) * CFrame.Angles(0, i * 2, 0), 2.2)
		Forest.put(m, "Rose", foot * CFrame.new(-0.7, 0.2, 0.7) * CFrame.Angles(0, i, 0), 2.6)
		for k, y in { 4.4, 7.4, 10.2 } do
			local p = rib(i, 17.5 + math.sin(k) * 0.3, y)
			Forest.put(m, "Rose", CFrame.lookAt(p, V(mid.X, p.Y, mid.Z)) * CFrame.new(0, -0.7, -0.6) * CFrame.Angles(math.rad(-14), 0, k * 1.1), 2.1 - k * 0.2)
		end
		local lamp = foot * CFrame.new(-2.2, 0, 1.6)
		small(rod(m, "Foot", lamp * V(0, 0, 0), lamp * V(0, 0.14, 0), 0.9, BRASS, metal))
		small(rod(m, "Candle", lamp * V(0, 0.14, 0), lamp * V(0, 0.75, 0), 0.36, Fairy.Cream, smooth))
		local flame = small(egg(m, "Flame", V(0.16, 0.36, 0.16), lamp * CFrame.new(0, 0.95, 0), Build.Flame, Enum.Material.Neon))
		small(egg(m, "Glass", V(0.95, 1.7, 0.95), lamp * CFrame.new(0, 0.85, 0), C(230, 226, 210), Enum.Material.Glass)).Transparency = 0.72
		if i % 2 == 1 then
			Build.glow(flame, 12, 0.1, C(255, 206, 150))
		end
	end
	-- The great flower over the well: a hoop of brass with seven bells.
	local last = crown + V(1.7, 0, 0)
	for i = 1, 14 do
		local a = i / 14 * TAU
		local p = crown + V(math.cos(a) * 1.7, 0, math.sin(a) * 1.7)
		small(rod(m, "Crown", last, p, 0.5, WALNUT, wood))
		last = p
	end
	Fairy.bell(m, crown, 6.2, 2.8, Fairy.Cream, 0.2)
	local hoop = crown - V(0, 6, 0)
	last = hoop + V(2.6, 0, 0)
	for i = 1, 18 do
		local a = i / 18 * TAU
		local p = hoop + V(math.cos(a) * 2.6, 0, math.sin(a) * 2.6)
		small(rod(m, "Hoop", last, p, 0.13, BRASS, metal))
		last = p
		if i % 3 == 0 then
			small(rod(m, "Chain", crown + V(math.cos(a), 0, math.sin(a)) * 1.5, p, 0.05, BRASS, metal))
			Fairy.bell(m, p, 0.5 + (i % 2) * 0.7, 0.9, if i % 2 == 0 then Fairy.Honey else Fairy.Cream)
		end
	end
	-- Light falls through the eye of the roof onto the water.
	local shaft = small(part(m, "Moonbeam", V(0.2, 0.2, 0.2), mid * CFrame.new(0, 1.5, 0), C(255, 230, 200), smooth))
	shaft.Transparency = 1
	local low, high = Instance.new("Attachment"), Instance.new("Attachment")
	low.Parent, high.Parent = shaft, shaft
	high.WorldPosition = crown + V(0, 1, 0)
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = high, low
	beam.Width0, beam.Width1, beam.FaceCamera, beam.Segments = 2, 4.4, true, 1
	beam.Color, beam.LightEmission, beam.LightInfluence = ColorSequence.new(C(255, 220, 190), C(160, 226, 230)), 0.7, 0
	beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.86), NumberSequenceKeypoint.new(0.85, 0.9), NumberSequenceKeypoint.new(1, 1) })
	beam.Parent = shaft

	-- Two urns beside the way in, and two that look out over the land.
	for k, p in { { -4.6, -3.4, 2.8 }, { 4.6, -3.4, 2.8 }, { -7, 31.6, 2.4 }, { 7, 31.6, 2.4 } } do
		Fairy.urn(m, cf * CFrame.new(p[1], 0, p[2]) * CFrame.Angles(0, k, 0), p[3], if k <= 2 then 1 else 3, 2.3)
	end

	-- The corners: a moon to sit in, a glass that looks over the land, and two cottages.
	moon(m, cf * CFrame.new(16, 0, 29.4) * CFrame.Angles(0, math.rad(48), 0))
	local eye = cf * CFrame.new(-16.2, 0, 30) * CFrame.Angles(0, math.rad(-30), 0)
	for i = 0, 2 do
		local a = i / 3 * TAU
		small(rod(m, "Tripod", eye * V(math.cos(a) * 0.95, 0, math.sin(a) * 0.95), eye * V(0, 2.9, 0), 0.16, WALNUT, wood))
	end
	small(rod(m, "Telescope", eye * V(0, 2.7, -1.1), eye * V(0, 3.6, 1.5), 0.42, BRASS, metal)).Reflectance = 0.15
	small(rod(m, "Telescope", eye * V(0, 3.5, 1.2), eye * V(0, 3.75, 1.95), 0.58, BRASS, metal)).Reflectance = 0.15
	small(rod(m, "Telescope", eye * V(0, 2.55, -1.5), eye * V(0, 2.72, -1.05), 0.26, Build.Iron, metal))
	Fairy.cottage(m, rib(2, 19, 14.6) + V(0, 1, 0), 4, mid.Position, C(112, 82, 50))
	Fairy.cottage(m, rib(5, 19, 14.6) + V(0, 1, 0), 5, mid.Position, C(70, 92, 88))
	Build.sign(m, CFrame.lookAt(rib(7, 18.4, 11.2):Lerp(rib(0, 18.4, 11.2), 0.5), cf * V(0, 11.2, -40)), V(8.2, 1.9, 0.3), "The fairy court", "Sit together and they come")
end

return Court
