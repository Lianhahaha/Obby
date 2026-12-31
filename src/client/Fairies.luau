--!strict
-- The fairies of the great tree. They live where the server put a "FairyHome", fly from one to the next near the player,
-- and look closer at whoever stands still. Where people sit together in the fairy court they come down and dance.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Ease = require(script.Parent.Ease)
local Settings = require(script.Parent.Settings)

local Fairies = {}
local COUNT, NEAR = { [0] = 1, 3, 6, 11 }, 95 -- how many on each level of detail
local V, C = Vector3.new, Color3.fromRGB
local DRESS = { C(214, 128, 156), C(152, 128, 206), C(136, 186, 128), C(226, 178, 104), C(118, 178, 206) }
local HAIR = { C(120, 72, 44), C(196, 150, 88), C(76, 54, 48), C(176, 96, 62) }
type Fairy = {
	parts: { BasePart }, at: Vector3, v: Vector3, goal: Vector3, face: number, wait: number, seed: number, dance: number,
}
local folder: Folder

local function piece(name: string, size: Vector3, color: Color3, material: Enum.Material, clear: number): BasePart
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color, p.Material, p.Transparency = name, size, color, material, clear
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.CFrame = CFrame.new(0, -500, 0)
	local round = Instance.new("SpecialMesh")
	round.MeshType = Enum.MeshType.Sphere
	round.Parent = p
	p.Parent = folder
	return p
end

-- As long as a hand: head, hair, dress, two legs and four wings. The first part carries the light and the dust.
local function born(i: number): Fairy
	local dress = DRESS[i % #DRESS + 1]
	local smooth = Enum.Material.SmoothPlastic
	local wing = dress:Lerp(Color3.new(1, 1, 1), 0.3)
	local parts = {
		piece("Dress", V(0.44, 0.6, 0.44), dress, smooth, 0),
		piece("Head", V(0.3, 0.32, 0.3), C(240, 204, 178), smooth, 0),
		piece("Hair", V(0.36, 0.34, 0.36), HAIR[i % #HAIR + 1], smooth, 0),
		piece("Leg", V(0.09, 0.42, 0.09), C(240, 204, 178), smooth, 0),
		piece("Leg", V(0.09, 0.42, 0.09), C(240, 204, 178), smooth, 0),
		piece("Wing", V(0.66, 0.95, 0.04), wing, smooth, 0.38), piece("Wing", V(0.46, 0.62, 0.04), wing, smooth, 0.45),
		piece("Wing", V(0.66, 0.95, 0.04), wing, smooth, 0.38), piece("Wing", V(0.46, 0.62, 0.04), wing, smooth, 0.45),
	}
	local dust = Instance.new("ParticleEmitter")
	dust.Rate, dust.Lifetime, dust.Speed, dust.SpreadAngle = 5 * Ease.Now.air, NumberRange.new(0.8, 1.6), NumberRange.new(0.1, 0.5), Vector2.new(180, 180)
	dust.Acceleration = V(0, -0.8, 0)
	dust.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.09), NumberSequenceKeypoint.new(1, 0) })
	dust.Color = ColorSequence.new(C(255, 222, 150), dress)
	dust.LightEmission, dust.LightInfluence, dust.Brightness = 1, 0, 1.2
	dust.Parent = parts[1]
	if i <= 3 and Ease.Level == 3 then
		local light = Instance.new("PointLight")
		light.Range, light.Brightness, light.Color = 6, 0.12, dress:Lerp(C(255, 220, 170), 0.5)
		light.Parent = parts[1]
	end
	return { parts = parts, at = V(0, -500, 0), v = Vector3.zero, goal = V(0, -500, 0), face = 0, wait = 0, seed = i * 7.31, dance = 0 }
end

function Fairies.run()
	folder = Instance.new("Folder")
	folder.Name = "Fairies"
	folder.Parent = workspace
	local homes: { [BasePart]: boolean } = {}
	Ease.each("FairyHome", function(p: BasePart)
		homes[p] = true
	end, function(p)
		homes[p] = nil
	end)
	local seats: { [Seat]: boolean } = {}
	Ease.each("CourtSeat", function(s: Seat)
		seats[s] = true
	end, function(s)
		seats[s] = nil
	end)
	local motes: ParticleEmitter? = nil
	Ease.each("CourtMotes", function(e: ParticleEmitter)
		motes = e
	end, function()
		motes = nil
	end)

	local all: { Fairy } = {}
	local function count()
		local most = if Settings.get("wings") == "off" then 0 else COUNT[Ease.Level]
		while #all > most do
			for _, p in (table.remove(all) :: Fairy).parts do
				p:Destroy()
			end
		end
		while #all < most do
			table.insert(all, born(#all + 1))
		end
	end
	Settings.watch("wings", count)
	Ease.Changed.Event:Connect(count)

	-- Twice a second: which homes are near, and how many sit round the well.
	local near: { Vector3 }, sitting, well = {}, 0, Vector3.zero
	task.spawn(function()
		while true do
			local eye = (workspace.CurrentCamera :: Camera).CFrame.Position
			local list = {}
			for p in homes do
				if (p.Position - eye).Magnitude < NEAR then
					table.insert(list, p.Position)
				end
			end
			near = list
			local n, sum = 0, Vector3.zero
			sitting = 0
			for s in seats do
				n += 1
				sum += s.Position
				if s.Occupant then
					sitting += 1
				end
			end
			if n > 0 then
				well = sum / n
			end
			local air = motes
			if air then
				air.Rate = (5 + sitting * 5) * Ease.Now.air
			end
			workspace:SetAttribute("Court", sitting)
			task.wait(0.5)
		end
	end)

	local random = Random.new()
	local moved: { BasePart }, frames: { CFrame } = {}, {}
	RunService.RenderStepped:Connect(function(dt)
		if Ease.Indoors then
			return
		end
		dt = math.min(dt, 0.05)
		local now = os.clock()
		local eye = (workspace.CurrentCamera :: Camera).CFrame.Position
		local character = Players.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		table.clear(moved)
		table.clear(frames)
		-- One comes for the first friend, two more for each other.
		local called = if sitting > 0 and (well - eye).Magnitude < NEAR then math.min(#all, sitting * 2) else 0
		for i, f in all do
			local lost = (f.at - eye).Magnitude > NEAR + 30
			if i <= called then
				-- A ring that rises and falls over the water.
				local a = now * 0.8 + i / called * math.pi * 2
				local r = 3.4 + math.sin(now * 0.5 + i) * 0.7
				f.goal = well + V(math.cos(a) * r, 3.6 + math.sin(now * 1.3 + i * 1.7) * 1.3, math.sin(a) * r)
				f.wait = now
				if lost then
					f.at = well + V(math.cos(a) * 9, 11, math.sin(a) * 9)
				end
			elseif #near == 0 then
				if lost and f.at.Y > -400 then
					f.at = V(0, -500, 0)
				elseif lost then
					continue
				end
			elseif lost or now > f.wait then
				local spot = near[random:NextInteger(1, #near)]
				f.goal = spot + V(random:NextNumber(-3, 3), random:NextNumber(0.6, 3), random:NextNumber(-3, 3))
				f.wait = now + random:NextNumber(4, 9)
				-- Now and then one comes to look at you.
				if root and not lost and random:NextNumber() < 0.3 and (root.Position - f.at).Magnitude < 55 and root.AssemblyLinearVelocity.Magnitude < 2 then
					f.goal = root.Position + root.CFrame.LookVector * 5 + V(random:NextNumber(-2, 2), 2.4, 0)
				end
				if lost then
					f.at = f.goal
				end
			end
			-- They steer toward their goal and never fly quite straight.
			local d = f.goal - f.at
			local want = d.Unit * math.min(13, d.Magnitude * 1.8)
			if d.Magnitude < 0.05 then
				want = Vector3.zero
			end
			want += V(math.noise(now * 0.7, f.seed), math.noise(now * 0.9, f.seed, 4), math.noise(now * 0.7, f.seed, 8)) * 5
			f.v += (want - f.v) * math.min(1, dt * 2.6)
			f.at += f.v * dt
			local toward = if i <= called then well - f.at else f.v
			if math.abs(toward.X) + math.abs(toward.Z) > 0.3 then
				local turn = (math.atan2(-toward.X, -toward.Z) - f.face + math.pi) % (math.pi * 2) - math.pi
				f.face += turn * math.min(1, dt * 5)
			end
			local fast = math.min(1, V(f.v.X, 0, f.v.Z).Magnitude / 13)
			local body = CFrame.new(f.at + V(0, math.sin(now * 2.4 + f.seed) * 0.12, 0)) * CFrame.Angles(0, f.face, 0) * CFrame.Angles(-fast * 0.9, 0, 0)
			local beat = math.sin(now * 34 + f.seed) * 0.5
			local p = f.parts
			local function put(k: number, at: CFrame)
				moved[#moved + 1], frames[#frames + 1] = p[k], body * at
			end
			put(1, CFrame.identity)
			put(2, CFrame.new(0, 0.42, 0))
			put(3, CFrame.new(0, 0.48, 0.05))
			put(4, CFrame.new(-0.09, -0.4, 0.04) * CFrame.Angles(0.25 + math.sin(now * 3 + f.seed) * 0.15, 0, 0))
			put(5, CFrame.new(0.09, -0.4, 0.04) * CFrame.Angles(0.25 - math.sin(now * 3 + f.seed) * 0.15, 0, 0))
			for s = 0, 1 do
				local way = if s == 0 then 1 else -1
				local hinge = CFrame.new(0, 0.12, 0.2) * CFrame.Angles(0, way * (-0.45 + beat), 0)
				put(6 + s * 2, hinge * CFrame.new(way * 0.36, 0.3, 0) * CFrame.Angles(0, 0, way * -0.75))
				put(7 + s * 2, hinge * CFrame.new(way * 0.27, -0.24, 0) * CFrame.Angles(0, 0, way * -2.1))
			end
		end
		workspace:BulkMoveTo(moved, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

return Fairies
