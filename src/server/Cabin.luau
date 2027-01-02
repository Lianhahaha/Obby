--!strict
-- A log cabin people can walk into: round logs that cross at the corners, planks inside, real window holes, shingles laid
-- in courses, a stone chimney. cf stands on top of the floor in the middle, the door looks along -Z.
local Build = require(script.Parent.Build)

local Cabin = {}
local V = Vector3.new
local part, rod = Build.part, Build.rod

export type Hole = { wall: string, at: number, wide: number, low: number, high: number } -- wall: front, back, left (-X), right (+X)
export type Plan = {
	wide: number, deep: number, tall: number, -- inside the logs
	door: number, -- width of the way in
	holes: { Hole }, -- windows
	roof: Color3, log: Color3?, pitch: number?, chimney: number?, -- chimney: where along Z on the left wall
	seed: number, name: string?, dark: boolean?, -- dark: the panes are left for the caller to light
}

local LOG = Color3.fromRGB(126, 88, 58)
local TRIM = Color3.fromRGB(88, 60, 42)
local PLANK = Color3.fromRGB(172, 154, 134)
Cabin.Trim, Cabin.Plank = TRIM, PLANK

local function plain(p: BasePart): BasePart
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	return p
end

-- One wall. "at" stands in the middle of its foot and looks outward; what is solid is the plank lining.
local function wall(m: Instance, at: CFrame, long: number, tall: number, holes: { Hole }, step: number, log: Color3, random: Random, past: number)
	local thick = 1.02
	local rows = math.ceil(tall / 0.9)
	local cuts = table.clone(holes)
	table.sort(cuts, function(a: Hole, b: Hole)
		return a.at < b.at
	end)
	for row = 0, rows - 1 do
		local y = 0.45 + row * 0.9 + step
		local from = -long / 2 - past
		local shade = log:Lerp(Color3.fromRGB(92, 64, 44), random:NextNumber(0, 0.55))
		local function run(a: number, b: number)
			if b - a > 0.3 then
				local bent = random:NextNumber(-0.05, 0.05)
				local width = thick * random:NextNumber(0.93, 1.05)
				local p = rod(m, "Log", at * V(a, y + bent, -0.5), at * V(b, y - bent, -0.5), width, shade, Enum.Material.Wood)
				plain(p)
				-- Cut ends show paler wood.
				for _, e in { a, b } do
					if math.abs(math.abs(e) - long / 2 - past) > 0.01 then
						continue -- the window frame hides it
					end
					local cap = rod(m, "End", at * V(e - 0.03, y + (if e == a then bent else -bent), -0.5), at * V(e + 0.03, y + (if e == a then bent else -bent), -0.5), width * 0.86, Color3.fromRGB(186, 146, 102), Enum.Material.Wood)
					plain(cap)
					cap.CastShadow = false
				end
			end
		end
		for _, h in cuts do
			if y + 0.35 > h.low and y - 0.35 < h.high then
				run(from, h.at - h.wide / 2 - 0.1)
				from = h.at + h.wide / 2 + 0.1
			end
		end
		run(from, long / 2 + past)
	end
	-- The lining: boards between the holes, below them and above them.
	local from = -long / 2
	local function board(a: number, b: number, low: number, high: number)
		if b - a > 0.05 and high - low > 0.05 then
			part(m, "Lining", V(b - a, high - low, 0.35), at * CFrame.new((a + b) / 2, (low + high) / 2, 0.12), PLANK, Enum.Material.WoodPlanks)
		end
	end
	for _, h in cuts do
		board(from, h.at - h.wide / 2, 0, tall)
		board(h.at - h.wide / 2, h.at + h.wide / 2, 0, h.low)
		board(h.at - h.wide / 2, h.at + h.wide / 2, h.high, tall)
		from = h.at + h.wide / 2
	end
	board(from, long / 2, 0, tall)
end

local function window(m: Instance, at: CFrame, h: Hole, dark: boolean?)
	local w, t = h.wide, h.high - h.low
	local mid = at * CFrame.new(h.at, (h.low + h.high) / 2, -0.45)
	local wood = Enum.Material.Wood
	for _, side in { -1, 1 } do
		plain(part(m, "Frame", V(0.36, t + 0.7, 1.5), mid * CFrame.new(side * (w / 2 + 0.05), 0, 0), TRIM, wood))
		plain(part(m, "Frame", V(w + 0.9, 0.36, if side < 0 then 1.9 else 1.5), mid * CFrame.new(0, side * (t / 2 + 0.1), 0), TRIM, wood))
		-- Shutters stand open, two boards and two bars each.
		local leaf = mid * CFrame.new(side * (w / 2 + 0.3), 0, -0.72) * CFrame.Angles(0, math.rad(side * 14), 0) * CFrame.new(side * w * 0.27, 0, 0)
		plain(part(m, "Shutter", V(w * 0.52, t, 0.16), leaf, Color3.fromRGB(62, 84, 70), Enum.Material.WoodPlanks))
		for _, y in { -0.3, 0.3 } do
			plain(part(m, "Bar", V(w * 0.46, 0.26, 0.1), leaf * CFrame.new(0, y * t, -0.12), Color3.fromRGB(48, 66, 55), wood))
		end
	end
	plain(part(m, "Mullion", V(0.16, t, 0.2), mid, TRIM, wood))
	plain(part(m, "Mullion", V(w, 0.16, 0.2), mid, TRIM, wood))
	local pane = part(m, "Window", V(w, t, 0.1), mid, if dark then Color3.fromRGB(52, 62, 86) else Color3.fromRGB(255, 214, 160), Enum.Material.Glass)
	pane.CastShadow = false
	if not dark then
		pane.Transparency = 0.62
		pane.Reflectance = 0.06
	end
end

local function roof(m: Instance, cf: CFrame, plan: Plan, random: Random)
	local over = 1.7
	local half = plan.wide / 2 + 1 -- to the outside of the logs
	local pitch = math.rad(plan.pitch or 40)
	local long = (half + over) / math.cos(pitch)
	local top = plan.tall + half * math.tan(pitch)
	local deep = plan.deep + 2 + over * 2
	for _, side in { -1, 1 } do
		-- u runs down the slope from the ridge, out of the paper is the normal.
		local slope = cf * CFrame.new(0, top, 0) * CFrame.Angles(0, if side > 0 then 0 else math.pi, 0) * CFrame.Angles(0, 0, -pitch)
		part(m, "Roof", V(long, 0.35, deep), slope * CFrame.new(long / 2, 0, 0), TRIM, Enum.Material.WoodPlanks)
		local courses = math.floor(long / 1.15)
		for c = 0, courses - 1 do
			local u = long - 0.45 - c * (long - 0.6) / (courses - 1)
			local z = -deep / 2
			while z < deep / 2 - 0.1 do
				local w = math.min(random:NextNumber(2.8, 5.2), deep / 2 - z)
				if deep / 2 - z - w < 0.8 then
					w = deep / 2 - z
				end
				local shade = plan.roof:Lerp(if random:NextNumber() < 0.16 then Color3.fromRGB(84, 98, 62) else Color3.fromRGB(64, 52, 46), random:NextNumber(0, 0.6))
				local s = part(m, "Shingle", V(1.75, 0.16, w - 0.02), slope * CFrame.new(u + random:NextNumber(-0.07, 0.07), 0.3, z + w / 2) * CFrame.Angles(0, random:NextNumber(-0.012, 0.012), math.rad(4 + random:NextNumber(-1, 1.4))), shade, Enum.Material.Wood)
				plain(s)
				z += w
			end
		end
		for _, z in { -deep / 2, deep / 2 } do
			plain(part(m, "Fascia", V(long, 0.7, 0.26), slope * CFrame.new(long / 2, -0.12, z), TRIM, Enum.Material.Wood))
		end
		for i = 0, 5 do
			local z = -deep / 2 + 0.7 + i * (deep - 1.4) / 5
			plain(part(m, "Rafter", V(long - 0.3, 0.5, 0.4), slope * CFrame.new(long / 2, -0.4, z), TRIM, Enum.Material.Wood))
		end
	end
	plain(rod(m, "Ridge", cf * V(0, top + 0.42, -deep / 2 - 0.2), cf * V(0, top + 0.42, deep / 2 + 0.2), 0.62, TRIM, Enum.Material.Wood))
	plain(rod(m, "Beam", cf * V(0, plan.tall + 0.1, -plan.deep / 2), cf * V(0, plan.tall + 0.1, plan.deep / 2), 0.7, TRIM, Enum.Material.Wood))
	-- Upright boards close both ends under the roof.
	for _, z in { -plan.deep / 2 - 0.35, plan.deep / 2 + 0.35 } do
		local count = math.floor(half * 2 / 1.1)
		for i = 0, count - 1 do
			local x = -half + (i + 0.5) * half * 2 / count
			local high = top - plan.tall - math.abs(x) * math.tan(pitch) - 0.15
			if high > 0.2 then
				part(m, "Gable", V(half * 2 / count - 0.05, high, 0.4), cf * CFrame.new(x, plan.tall + high / 2, z), PLANK:Lerp(TRIM, random:NextNumber(0, 0.5)), Enum.Material.Wood)
			end
		end
	end
	return top
end

local function chimney(m: Instance, cf: CFrame, x: number, z: number, top: number, random: Random)
	local function grey(): Color3
		return Color3.fromRGB(126, 120, 114):Lerp(Color3.fromRGB(78, 74, 74), random:NextNumber())
	end
	for row = 0, math.ceil((top + 3) / 1.1) - 1 do
		local wide = if row < 5 then 3.6 else 2.5
		local y = row * 1.1 + 0.5
		part(m, "Stone", V(wide * 0.9, 1.12, wide * 0.94), cf * CFrame.new(x, y, z), Color3.fromRGB(92, 88, 86), Enum.Material.Cobblestone)
		for _, side in { -1, 1 } do
			for k = 0, 1 do
				local s = V(random:NextNumber(0.9, 1.3), random:NextNumber(0.8, 1.05), random:NextNumber(0.9, 1.4))
				plain(part(m, "Stone", s, cf * CFrame.new(x + side * (wide * 0.5 - 0.4) + random:NextNumber(-0.1, 0.12), y, z + (k - 0.5) * wide * 0.52) * CFrame.Angles(random:NextNumber(-0.1, 0.1), random:NextNumber(-0.25, 0.25), random:NextNumber(-0.1, 0.1)), grey(), Enum.Material.Slate))
			end
		end
	end
	local cap = cf * CFrame.new(x, math.ceil((top + 3) / 1.1) * 1.1 + 0.1, z)
	part(m, "Cap", V(3, 0.35, 3), cap, Color3.fromRGB(88, 84, 84), Enum.Material.Slate)
	local spot = Instance.new("Attachment")
	local pot = part(m, "Pot", V(1.3, 0.7, 1.3), cap * CFrame.new(0, 0.5, 0), Color3.fromRGB(40, 36, 36), Enum.Material.Slate)
	spot.Parent = pot
	local smoke = Instance.new("ParticleEmitter")
	smoke.Name = "Smoke"
	smoke.Rate, smoke.Lifetime = 3, NumberRange.new(5, 8)
	smoke.Speed, smoke.SpreadAngle = NumberRange.new(1.6, 2.6), Vector2.new(9, 9)
	smoke.Acceleration = V(-0.7, 0.2, 0.35)
	smoke.Size = NumberSequence.new(1, 5.5)
	smoke.RotSpeed = NumberRange.new(-14, 14)
	smoke.Rotation = NumberRange.new(0, 360)
	smoke.Color = ColorSequence.new(Color3.fromRGB(206, 178, 164))
	smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.8), NumberSequenceKeypoint.new(1, 1) })
	smoke.Parent = spot
end

function Cabin.build(m: Instance, cf: CFrame, plan: Plan): number
	local random = Random.new(plan.seed)
	local log = plan.log or LOG
	local w, d = plan.wide / 2, plan.deep / 2
	local doorTop = math.min(plan.tall - 0.9, 10) -- tall enough for the biggest avatars
	local sides: { [string]: { at: CFrame, long: number, flip: number } } = {
		front = { at = cf * CFrame.new(0, 0, -d), long = plan.wide, flip = 1 },
		back = { at = cf * CFrame.new(0, 0, d) * CFrame.Angles(0, math.pi, 0), long = plan.wide, flip = -1 },
		left = { at = cf * CFrame.new(-w, 0, 0) * CFrame.Angles(0, math.rad(90), 0), long = plan.deep, flip = -1 },
		right = { at = cf * CFrame.new(w, 0, 0) * CFrame.Angles(0, math.rad(-90), 0), long = plan.deep, flip = 1 },
	}
	for name, side in sides do
		local holes: { Hole } = {}
		for _, h in plan.holes do
			if h.wall == name then
				local here = table.clone(h)
				here.at *= side.flip
				table.insert(holes, here)
				window(m, side.at, here, plan.dark)
			end
		end
		if name == "front" then
			table.insert(holes, { wall = name, at = 0, wide = plan.door, low = 0, high = doorTop })
		end
		-- The logs of the side walls lie half a log higher, so they cross at the corners.
		wall(m, side.at, side.long, plan.tall, holes, if name == "left" or name == "right" then 0.45 else 0, log, random, 1.55)
	end
	-- The way in.
	local front = sides.front.at
	for _, side in { -1, 1 } do
		part(m, "DoorPost", V(0.5, doorTop, 1.6), front * CFrame.new(side * (plan.door / 2 + 0.1), doorTop / 2, -0.4), TRIM, Enum.Material.Wood).CanCollide = false
	end
	part(m, "DoorHead", V(plan.door + 1.6, 0.6, 1.7), front * CFrame.new(0, doorTop + 0.2, -0.4), TRIM, Enum.Material.Wood).CanCollide = false
	local top = roof(m, cf, plan, random)
	if plan.chimney then
		chimney(m, cf, -w - 2.2, plan.chimney, top, random)
	end
	return top
end

return Cabin
