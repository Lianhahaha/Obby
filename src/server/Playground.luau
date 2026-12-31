--!strict
-- The playground before the great tree, and the small football pitch beside it. build() makes them, run() makes them move.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Land = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Land)
local Build = require(script.Parent.Build)
local Forest = require(script.Parent.Forest)
local part, rod, ball, ground, group = Build.part, Build.rod, Build.ball, Build.ground, Build.group

local Playground = {}
local V, C = Vector3.new, Color3.fromRGB
local wood, planks, metal, smooth, cloth = Enum.Material.Wood, Enum.Material.WoodPlanks, Enum.Material.Metal, Enum.Material.SmoothPlastic, Enum.Material.Fabric
local OAK, DARK, STEEL = C(152, 114, 80), C(94, 68, 50), C(58, 62, 68)
local TEAL, RUST, OCHRE = C(38, 98, 104), C(158, 70, 42), C(190, 140, 58)
local ROPE = C(164, 138, 100)
local P, Q = Land.Play, Land.Pitch

local function small(p: BasePart): any
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	return p
end

-- What people climb: a truss nobody sees, inside something that looks like a ladder.
local function climb(m: Instance, cf: CFrame, tall: number)
	local t = Instance.new("TrussPart")
	t.Name = "Climb"
	t.Anchored, t.Transparency = true, 1
	t.Size = V(2, math.max(2, math.ceil(tall / 2) * 2), 2)
	t.CFrame = cf * CFrame.new(0, t.Size.Y / 2, 0)
	t.Parent = m
end
local function ladder(m: Instance, cf: CFrame, tall: number)
	for _, x in { -1.1, 1.1 } do
		small(rod(m, "Rail", cf * V(x, 0, 0), cf * V(x, tall + 2.6, 0), 0.26, STEEL, metal))
	end
	for y = 1, tall, 1.15 do
		small(rod(m, "Rung", cf * V(-1.1, y, 0), cf * V(1.1, y, 0), 0.2, OCHRE, metal))
	end
	climb(m, cf * CFrame.new(0, 0, 0.6), tall)
end

-- One tower: four posts, a deck, rails on the closed sides and a pitched roof.
local function tower(m: Instance, cf: CFrame, deck: number, open: { [string]: boolean }, roof: Color3)
	local half, top = 4.2, deck + 9.5
	for _, x in { -half, half } do
		for _, z in { -half, half } do
			part(m, "Post", V(0.8, top + 1.5, 0.8), cf * CFrame.new(x, (top - 1.5) / 2, z), OAK, wood)
			small(part(m, "Shoe", V(1.1, 0.9, 1.1), cf * CFrame.new(x, 0.35, z), STEEL, metal))
		end
	end
	for i = 0, 6 do
		part(m, "Deck", V(9.2, 0.4, 1.28), cf * CFrame.new(0, deck - 0.2, -3.96 + i * 1.32), OAK:Lerp(DARK, (i % 3) * 0.12), planks)
	end
	for _, s in { -1, 1 } do
		small(part(m, "Beam", V(8.4, 0.7, 0.4), cf * CFrame.new(0, deck - 0.75, s * half), DARK, wood))
		small(part(m, "Beam", V(0.4, 0.7, 8.4), cf * CFrame.new(s * half, deck - 0.75, 0), DARK, wood))
		small(part(m, "Beam", V(8.8, 0.5, 0.5), cf * CFrame.new(0, top, s * half), DARK, wood))
		small(part(m, "Beam", V(0.5, 0.5, 8.8), cf * CFrame.new(s * half, top, 0), DARK, wood))
	end
	for name, turn in { front = 0, right = -90, back = 180, left = 90 } :: { [string]: number } do
		local side = cf * CFrame.Angles(0, math.rad(turn), 0) * CFrame.new(0, deck, -half)
		if not open[name] then
			part(m, "Rail", V(7.6, 0.4, 0.4), side * CFrame.new(0, 3.4, 0), DARK, wood)
			part(m, "Rail", V(7.6, 0.3, 0.3), side * CFrame.new(0, 0.7, 0), DARK, wood)
			for i = -4, 4 do
				small(rod(m, "Bar", side * V(i * 0.84, 0.8, 0), side * V(i * 0.84, 3.3, 0), 0.18, STEEL, metal))
			end
		end
	end
	-- Two slopes of boards over a ridge, with the gable ends closed.
	for _, s in { -1, 1 } do
		for i = 0, 5 do
			local t = (i + 0.5) / 6
			small(part(m, "Roof", V(11.4, 0.26, 1.24), cf * CFrame.new(0, top + 0.1 + t * 4.1, s * (5.6 - t * 5.6)) * CFrame.Angles(s * math.rad(36), 0, 0), roof:Lerp(C(20, 24, 26), (i % 2) * 0.1), planks)).CastShadow = true
		end
		for i = -3, 3 do
			local high = 3.4 * (1 - math.abs(i) / 3.8)
			small(part(m, "Gable", V(0.24, high, 1.14), cf * CFrame.new(s * 4.4, top + 0.2 + high / 2, i * 1.16), OAK, planks))
		end
	end
	small(rod(m, "Ridge", cf * V(-5.8, top + 4.3, 0), cf * V(5.8, top + 4.3, 0), 0.5, DARK, wood))
end

-- A chute from the edge of a deck. Whoever steps on its top sits down and goes.
local function slide(m: Instance, cf: CFrame, deck: number, color: Color3)
	local long = deck * 1.75
	local a, b = cf * V(0, deck, 0), cf * V(0, 1.1, -long)
	local down = CFrame.lookAt(a, b)
	local slope = (b - a).Magnitude
	local slick = PhysicalProperties.new(0.7, 0, 0, 100, 0)
	local function bed(at: CFrame, length: number)
		local p = part(m, "Slide", V(3.2, 0.3, length), at, color, smooth)
		p.CustomPhysicalProperties = slick
		p.Reflectance = 0.06
		for _, s in { -1, 1 } do
			local lip = part(m, "Lip", V(0.3, 1.3, length), at * CFrame.new(s * 1.7, 0.5, 0), color, smooth)
			lip.CustomPhysicalProperties = slick
			small(rod(m, "Edge", at * V(s * 1.7, 1.2, length / 2), at * V(s * 1.7, 1.2, -length / 2), 0.42, STEEL, metal))
		end
	end
	bed(down * CFrame.new(0, -0.1, -slope / 2), slope + 0.3)
	bed(cf * CFrame.new(0, 0.95, -long - 2.2), 4.7)
	for _, s in { -1.4, 1.4 } do
		small(rod(m, "Leg", cf * V(s, -1, -long * 0.55), cf * V(s, deck * 0.44, -long * 0.55), 0.3, STEEL, metal))
		small(rod(m, "Leg", cf * V(s, -1, -long - 3.6), cf * V(s, 0.9, -long - 3.6), 0.3, STEEL, metal))
		small(rod(m, "Hoop", cf * V(s, deck, 0), cf * V(s, deck + 4.6, 0), 0.26, STEEL, metal))
	end
	small(rod(m, "Hoop", cf * V(-1.4, deck + 4.6, 0), cf * V(1.4, deck + 4.6, 0), 0.26, STEEL, metal))
	local start = part(m, "SlideTop", V(2.8, 3, 1), down * CFrame.new(0, 1.6, -1.6), color, smooth)
	start.Transparency, start.CanCollide, start.CanQuery = 1, false, false
	CollectionService:AddTag(start, "SlideTop")
end

local function weld(a: BasePart, b: BasePart)
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = a, b
	w.Parent = b
end
local function loose(p: BasePart, base: BasePart?)
	p.Anchored = false
	if base then
		p.Massless = true
		weld(base, p)
	end
end
local function sit(m: Instance, cf: CFrame, base: BasePart): Seat
	local s = Build.seat(m, "Sit", cf, V(1.8, 0.2, 1.5))
	loose(s, base)
	return s
end

local function seesaw(parent: Instance, cf: CFrame, color: Color3)
	local m = group(parent, "Seesaw")
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local base = part(m, "Block", V(1.6, 2.4, 1.1), cf * CFrame.new(0, 0.7, 0), STEEL, metal)
	base.CanCollide = false
	local plank = part(m, "Plank", V(1.3, 0.4, 17), cf * CFrame.new(0, 2.3, 0), color, planks)
	for _, s in { -1, 1 } do
		loose(part(m, "Saddle", V(2, 0.3, 1.8), cf * CFrame.new(0, 2.6, s * 7.4), DARK, smooth), plank)
		loose(small(rod(m, "Handle", cf * V(-0.9, 4, s * 5.9), cf * V(0.9, 4, s * 5.9), 0.2, STEEL, metal)), plank)
		loose(small(rod(m, "Handle", cf * V(0, 2.4, s * 5.9), cf * V(0, 4, s * 5.9), 0.2, STEEL, metal)), plank)
		loose(small(rod(m, "Tyre", cf * V(-0.6, 1.95, s * 7.6), cf * V(0.6, 1.95, s * 7.6), 0.8, C(34, 34, 36), smooth)), plank)
		sit(m, cf * CFrame.new(0, 2.85, s * 7.4) * CFrame.Angles(0, if s > 0 then 0 else math.pi, 0), plank)
	end
	loose(plank)
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent, b.Parent = base, plank
	a.WorldPosition, b.WorldPosition = cf * V(0, 2.3, 0), cf * V(0, 2.3, 0)
	local hinge = Instance.new("HingeConstraint")
	hinge.Attachment0, hinge.Attachment1 = a, b
	hinge.LimitsEnabled, hinge.LowerAngle, hinge.UpperAngle, hinge.Restitution = true, -11, 11, 0.2
	hinge.Parent = base
end

-- It starts to turn when somebody sits on it.
local function roundabout(parent: Instance, cf: CFrame)
	local m = group(parent, "Roundabout")
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local post = small(rod(m, "Post", cf * V(0, -1, 0), cf * V(0, 3.4, 0), 0.7, STEEL, metal))
	local disc = rod(m, "Disc", cf * V(0, 0.55, 0), cf * V(0, 0.95, 0), 11, TEAL, metal)
	loose(small(rod(m, "Rim", cf * V(0, 0.5, 0), cf * V(0, 0.9, 0), 11.5, STEEL, metal)), disc)
	loose(small(ball(m, "Cap", cf * V(0, 3.6, 0), 1, OCHRE, metal)), disc)
	for i = 0, 5 do
		local arm = cf * CFrame.Angles(0, i / 6 * math.pi * 2, 0)
		loose(small(rod(m, "Arm", arm * V(0, 3.3, 0), arm * V(0, 3.3, -4.6), 0.22, OCHRE, metal)), disc)
		loose(small(rod(m, "Arm", arm * V(0, 3.3, -4.6), arm * V(0, 0.8, -5), 0.22, OCHRE, metal)), disc)
		local seat = arm * CFrame.Angles(0, math.pi / 6, 0) * CFrame.new(0, 1.35, -3.7)
		loose(part(m, "Stool", V(1.9, 0.8, 1.5), seat, OAK, wood), disc)
		sit(m, seat * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, math.pi, 0), disc)
	end
	loose(disc)
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent, b.Parent = post, disc
	local axis = CFrame.fromMatrix(cf * V(0, 0.75, 0), Vector3.yAxis, Vector3.xAxis)
	a.WorldCFrame, b.WorldCFrame = axis, axis
	local hinge = Instance.new("HingeConstraint")
	hinge.Attachment0, hinge.Attachment1 = a, b
	hinge.ActuatorType, hinge.AngularVelocity, hinge.MotorMaxTorque, hinge.MotorMaxAcceleration = Enum.ActuatorType.Motor, 0, 4e6, 0.7
	hinge.Parent = post
	CollectionService:AddTag(m, "Roundabout")
end

-- A rope bridge between the towers.
local function bridge(m: Instance, a: Vector3, b: Vector3)
	local look = CFrame.lookAt(a, b)
	local long = (b - a).Magnitude
	local n = math.floor(long / 1.1)
	local function at(t: number): Vector3
		return a:Lerp(b, t) - V(0, 4 * 0.7 * t * (1 - t), 0)
	end
	for i = 1, n do
		part(m, "Board", V(3.8, 0.3, 0.95), CFrame.new(at((i - 0.5) / n)) * look.Rotation * CFrame.new(0, -0.15, 0), OAK:Lerp(DARK, (i % 3) * 0.14), planks)
	end
	for _, s in { -2, 2 } do
		for i = 0, 5 do
			local p, q = CFrame.new(at(i / 6)) * look.Rotation, CFrame.new(at((i + 1) / 6)) * look.Rotation
			small(rod(m, "Rope", p * V(s, 3.2, 0), q * V(s, 3.2, 0), 0.24, ROPE, cloth))
			small(rod(m, "Rope", p * V(s, 0, 0), q * V(s, 3.2, 0), 0.12, ROPE, cloth))
			small(rod(m, "Rope", p * V(s, 3.2, 0), q * V(s, 0, 0), 0.12, ROPE, cloth))
		end
		local wall = part(m, "Side", V(0.2, 4, long), CFrame.lookAt(a:Lerp(b, 0.5) + V(0, 1.6, 0), b + V(0, 1.6, 0)) * CFrame.new(s, 0, 0), ROPE, cloth)
		wall.Transparency, wall.CanQuery, wall.CastShadow = 1, false, false
	end
end

-- A wall of rock to go up, with holds in it.
local function boulder(m: Instance, cf: CFrame, random: Random)
	Forest.rock(m, "BoulderWide", cf.Position, 9, random)
	Forest.rock(m, "Boulder", cf * V(5, 0, 3), 6, random)
	for k, x in { -2, 0, 2 } do
		climb(m, cf * CFrame.new(x, 0, -4.6), 8)
		for i = 1, 6 do
			local from = cf * V(x + random:NextNumber(-0.7, 0.7), i * 1.25, -11)
			local see = RaycastParams.new()
			see.FilterDescendantsInstances = { m }
			see.FilterType = Enum.RaycastFilterType.Include
			local hit = workspace:Raycast(from, cf.LookVector * -14, see)
			local at = if hit then hit.Position else cf * V(x, i * 1.25, -4.8 + i * 0.25)
			small(Build.egg(m, "Hold", V(0.75, 0.5, 0.6), CFrame.new(at) * CFrame.Angles(0, i, k), ({ TEAL, RUST, OCHRE })[(i + k) % 3 + 1], smooth))
		end
	end
end

local function goal(parent: Instance, cf: CFrame, side: number) -- looks into the pitch
	local m = group(parent, "Goal")
	local w, h, d = 6, 6.4, 3.4
	local WHITE = C(206, 204, 198)
	for _, x in { -w, w } do
		rod(m, "Bar", cf * V(x, -1, 0), cf * V(x, h, 0), 0.42, WHITE, metal)
		small(rod(m, "Bar", cf * V(x, h, 0), cf * V(x, 0, d), 0.24, WHITE, metal))
		small(rod(m, "Bar", cf * V(x, 0.1, 0), cf * V(x, 0.1, d), 0.24, WHITE, metal))
	end
	rod(m, "Bar", cf * V(-w, h, 0), cf * V(w, h, 0), 0.42, WHITE, metal)
	small(rod(m, "Bar", cf * V(-w, 0.1, d), cf * V(w, 0.1, d), 0.24, WHITE, metal))
	for i = 0, 12 do
		small(rod(m, "Net", cf * V(-w + i, h, 0), cf * V(-w + i, 0.1, d), 0.05, WHITE, cloth)).CastShadow = false
	end
	for i = 0, 6 do
		small(rod(m, "Net", cf * V(-w, h * (1 - i / 6), d * i / 6), cf * V(w, h * (1 - i / 6), d * i / 6), 0.05, WHITE, cloth)).CastShadow = false
	end
	local back = part(m, "Back", V(w * 2, 0.2, math.sqrt(h * h + d * d)), CFrame.lookAt(cf * V(0, h / 2, d / 2), cf * V(0, 0, d)), WHITE, cloth)
	back.Transparency, back.CanQuery, back.CastShadow = 1, false, false
	local mouth = part(m, "Mouth", V(w * 2 - 0.6, h, 2), cf * CFrame.new(0, h / 2, 2), WHITE, smooth)
	mouth.Transparency, mouth.CanCollide, mouth.CanQuery, mouth.CastShadow = 1, false, false, false
	mouth:SetAttribute("Side", side)
	CollectionService:AddTag(mouth, "GoalMouth")
end

local function pitch(parent: Instance)
	local m = group(parent, "Pitch")
	local y = P.y + 0.02
	local WHITE = C(188, 190, 182)
	local function line(x: number, z: number, wx: number, wz: number)
		local p = small(part(m, "Line", V(wx, 0.12, wz), CFrame.new(Q.x + x, y, Q.z + z), WHITE, smooth))
		p.CastShadow = false
	end
	for _, s in { -1, 1 } do
		line(0, s * Q.deep, Q.wide * 2, 0.4)
		line(s * Q.wide, 0, 0.4, Q.deep * 2)
		line(s * (Q.wide - 7), 0, 0.4, 18)
		line(s * (Q.wide - 3.5), 9, 7, 0.4)
		line(s * (Q.wide - 3.5), -9, 7, 0.4)
	end
	line(0, 0, 0.4, Q.deep * 2)
	for i = 0, 23 do
		local a = i / 24 * math.pi * 2
		local p = small(part(m, "Line", V(1.5, 0.12, 0.4), CFrame.new(Q.x + math.cos(a) * 5.5, y, Q.z + math.sin(a) * 5.5) * CFrame.Angles(0, -a + math.pi / 2, 0), WHITE, smooth))
		p.CastShadow = false
	end
	goal(m, CFrame.new(Q.x - Q.wide, P.y, Q.z) * CFrame.Angles(0, math.rad(-90), 0), 1)
	goal(m, CFrame.new(Q.x + Q.wide, P.y, Q.z) * CFrame.Angles(0, math.rad(90), 0), 2)
	local football = ball(m, "Football", V(Q.x, P.y + 1.6, Q.z), 2.2, C(204, 200, 190), smooth)
	football.CustomPhysicalProperties = PhysicalProperties.new(0.12, 0.5, 0.62, 1, 1)
	football.Anchored = false
	for i = 0, 11 do -- the dark patches
		local a, up = i * 2.4, 1 - (i + 0.5) / 6
		local out = V(math.cos(a) * math.sqrt(1 - up * up), up, math.sin(a) * math.sqrt(1 - up * up))
		loose(small(rod(m, "Patch", football.Position + out * 0.95, football.Position + out * 1.115, 0.62, C(40, 42, 46), smooth)), football)
	end
	CollectionService:AddTag(football, "Football")
	-- The score, and two benches for those who wait.
	local board = CFrame.lookAt(V(Q.x, P.y, Q.z - Q.deep - 5), V(Q.x, P.y, Q.z))
	for _, x in { -3.4, 3.4 } do
		rod(m, "Post", board * V(x, -1, 0), board * V(x, 7.6, 0), 0.5, DARK, wood)
	end
	Build.sign(m, board * CFrame.new(0, 6, 0), V(7.6, 3.4, 0.4), "0 : 0", "Kick off")
	CollectionService:AddTag(m:FindFirstChild("Board") :: Instance, "Score")
	for _, x in { -13, 13 } do
		Build.bench(m, board * CFrame.new(x, 0, 0))
	end
end

function Playground.build(parent: Instance, swing: (Instance, CFrame) -> ())
	local m = group(parent, "Playground")
	local random = Random.new(99)
	local mid = CFrame.new(P.x, P.y, P.z)
	local function at(x: number, z: number, turn: number?): CFrame
		return mid * CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(turn or 0), 0)
	end

	local a, b = at(-10, 2), at(11, 2)
	tower(m, a, 9, { right = true, back = true, left = true }, TEAL)
	tower(m, b, 7, { left = true, front = true, right = true }, RUST)
	bridge(m, a * V(4.6, 9, 0), b * V(-4.6, 7, 0))
	ladder(m, a * CFrame.new(-5.2, 0, 0) * CFrame.Angles(0, math.rad(-90), 0), 9)
	slide(m, a * CFrame.new(0, 0, 4.4) * CFrame.Angles(0, math.pi, 0), 9, OCHRE)
	slide(m, b * CFrame.new(4.4, 0, 0) * CFrame.Angles(0, math.rad(-90), 0), 7, TEAL)
	-- Steps up to the lower tower, from the side where people come in.
	for i = 1, 7 do
		part(m, "Stair", V(4, 0.4, 1.5), b * CFrame.new(0, i - 0.2, -4.6 - (7 - i) * 1.35 - 0.6), OAK, planks)
	end
	for _, x in { -2.1, 2.1 } do
		local low, high = b * V(x, 0.4, -13.6), b * V(x, 6.9, -4.6)
		part(m, "String", V(0.3, 0.9, (high - low).Magnitude), CFrame.lookAt(low:Lerp(high, 0.5), high), DARK, wood)
		small(rod(m, "Hand", low + V(0, 3.2, 0), high + V(0, 3.2, 0), 0.3, DARK, wood))
		small(rod(m, "Hand", low, low + V(0, 3.2, 0), 0.3, DARK, wood))
	end

	swing(m, at(-29, 2, 90))
	swing(m, at(30, -9, 90))
	seesaw(m, at(-25, 19, 60), RUST) -- not where the slides end
	seesaw(m, at(-16, -26.5, 90), TEAL)
	roundabout(m, at(12, 26))
	boulder(m, at(29, 17, 60), random)
	-- Stepping posts, from low to high and back.
	for i = 0, 8 do
		local h = 1.2 + math.sin(i / 8 * math.pi) * 2.4
		local foot = at(-22 + i * 2.9, -17 + math.sin(i * 1.3) * 1.6)
		local p = rod(m, "Step", foot * V(0, -1.5, 0), foot * V(0, h, 0), 1.9, OAK:Lerp(DARK, (i % 3) * 0.2), wood)
		p.MaterialVariant = "RedBark"
		small(rod(m, "Top", foot * V(0, h, 0), foot * V(0, h + 0.06, 0), 1.7, C(178, 144, 104), wood))
	end

	-- Round logs keep the bark in; the ways in stay open.
	for i = 0, 43 do
		local a0, a1 = i / 44 * math.pi * 2, (i + 0.94) / 44 * math.pi * 2
		local p, q = mid * V(math.cos(a0) * 37, 0.1, math.sin(a0) * 37), mid * V(math.cos(a1) * 37, 0.1, math.sin(a1) * 37)
		local c = p:Lerp(q, 0.5)
		if Land.pathDistance(c.X, c.Z) > 6.5 and (c - V(P.x, c.Y, P.z - 37)).Magnitude > 7 and (c - V(P.x - 37, c.Y, P.z)).Magnitude > 6 then
			rod(m, "Kerb", p, q, 0.95, C(188, 168, 150), wood).MaterialVariant = "RedBark"
		end
	end
	for _, s in { { 33, -26, -130 }, { -31, -25, 130 }, { 0, 41, 0 }, { 24, 40, 25 } } do
		local seat = at(s[1], s[2])
		Build.bench(m, CFrame.lookAt(ground(seat.X, seat.Z), V(P.x, ground(seat.X, seat.Z).Y, P.z)))
	end
	for _, l in { { -17, -38 }, { 18, -38 }, { 40, 4 }, { 14, 42 }, { -28, 30 } } do
		local foot = at(l[1], l[2])
		local lamp = Build.lamp(m, CFrame.new(ground(foot.X, foot.Z)), 8, Build.Warm, 40)
		local shine = lamp:FindFirstChildWhichIsA("PointLight", true) :: PointLight
		shine.Brightness = 0.16 -- white shirts glow in more
	end
	-- A few trees for shade, behind and beside, so the great tree stays in sight.
	for i, t in { { 54, 24 }, { 56, -10 }, { -46, -30 } } do
		local foot = at(t[1], t[2])
		Forest.tree(m, if i % 2 == 0 then "Maple" else "Broadleaf", ground(foot.X, foot.Z), 27 + i * 2, random, 16)
	end
	local sign = at(5, -52)
	local face = CFrame.lookAt(ground(sign.X, sign.Z), ground(sign.X, sign.Z) - V(0, 0, 1))
	for _, x in { -2.9, 2.9 } do
		rod(m, "Post", face * V(x, -1.5, 0), face * V(x, 6.4, 0), 0.5, DARK, wood)
	end
	Build.sign(m, face * CFrame.new(0, 4.8, 0), V(7.4, 3, 0.4), "The playground", "Climb, swing, kick a ball")
	pitch(parent)
end

function Playground.run()
	for _, top in CollectionService:GetTagged("SlideTop") :: { any } do
		top.Touched:Connect(function(hit: BasePart)
			local human = (hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")) :: Humanoid?
			if human and not human.Sit and human.Health > 0 then
				human.Sit = true
			end
		end)
	end
	for _, m in CollectionService:GetTagged("Roundabout") do
		local hinge = m:FindFirstChildWhichIsA("HingeConstraint", true) :: HingeConstraint
		for _, seat in m:GetDescendants() do
			if seat:IsA("Seat") then
				seat:GetPropertyChangedSignal("Occupant"):Connect(function()
					local any = false
					for _, s in m:GetDescendants() do
						any = any or s:IsA("Seat") and s.Occupant ~= nil
					end
					hinge.AngularVelocity = if any then 1.5 else 0
				end)
			end
		end
	end

	local football = CollectionService:GetTagged("Football")[1] :: BasePart?
	local board = CollectionService:GetTagged("Score")[1]
	if not football or not board then
		return
	end
	local score, held = { 0, 0 }, 0
	local function put()
		football.CFrame = CFrame.new(Q.x, P.y + 4, Q.z)
		football.AssemblyLinearVelocity, football.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
	end
	local function show(words: string)
		for _, l in board:GetDescendants() do
			if l:IsA("TextLabel") then
				l.Text = if l.TextSize > 30 then string.format("%d : %d", score[1], score[2]) else words
			end
		end
	end
	local since = 0
	RunService.Heartbeat:Connect(function(dt)
		since += dt
		if since < 0.1 then
			return
		end
		since = 0
		local now = os.clock()
		if now < held then
			return
		end
		local at = football.Position
		for _, mouth in CollectionService:GetTagged("GoalMouth") :: { any } do
			local p = mouth.CFrame:PointToObjectSpace(at)
			if math.abs(p.X) < mouth.Size.X / 2 and math.abs(p.Y) < mouth.Size.Y / 2 and math.abs(p.Z) < 1.6 then
				local side = mouth:GetAttribute("Side") :: number
				score[3 - side] += 1
				held = now + 2
				show("Goal!")
				task.delay(1.6, function()
					if math.max(score[1], score[2]) >= 10 then
						score = { 0, 0 }
						show("A new game")
					end
					put()
				end)
				return
			end
		end
		if math.abs(at.X - Q.x) > Q.wide + 13 or math.abs(at.Z - Q.z) > Q.deep + 13 or at.Y < P.y - 12 then
			put()
		end
	end)
	-- The one who is nearest moves the ball without delay.
	task.spawn(function()
		while football.Parent do
			local best: Player?, near = nil, 24
			for _, player in Players:GetPlayers() do
				local body = player.Character and player.Character.PrimaryPart
				local d = body and (body.Position - football.Position).Magnitude or math.huge
				if d < near then
					best, near = player, d
				end
			end
			if football:CanSetNetworkOwnership() and football:GetNetworkOwner() ~= best then
				football:SetNetworkOwner(best)
			end
			task.wait(0.4)
		end
	end)
end

return Playground
