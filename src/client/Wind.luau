--!strict
-- Gusts of wind. Every twenty seconds or so one comes up in the east and rolls over the land like a wave: grass and trees bow
-- as it passes, leaves fly along with it, a few pale streaks show its way, and it can be heard coming. It follows from the
-- time alone, so the same gust reaches every player and nothing has to be sent.
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local Land = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Land)
local Ease = require(script.Parent.Ease)

local Wind = {}
Wind.Way = Vector3.new(-0.874, 0, 0.486) -- the same way as workspace.GlobalWind
Wind.Here = 0 -- how hard it blows round the camera just now, from nothing to one
local WAY = Wind.Way
local EVERY, SPEED = 21, 85 -- seconds between two of them, studs a second
local CALM, FULL = Vector3.new(-9, 0, 5), Vector3.new(-34, 0, 19) -- what bends the grass

local function soft(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
function Wind.now(): number
	return workspace:GetServerTimeNow() % 7200
end
-- How hard a gust blows on a spot, from nothing to one. It comes up fast and dies away slowly.
function Wind.blow(x: number, z: number, now: number): number
	local late = (x * WAY.X + z * WAY.Z + 420) / SPEED
	local most = 0
	for k = now // EVERY - 1, now // EVERY do
		local luck = math.noise(k * 0.731 + 0.37, 5.2, 1.9) + 0.5
		local t = now - (k * EVERY + luck * 7 + late)
		if t > 0 and t < 7 then
			most = math.max(most, (0.62 + 0.38 * math.clamp(luck, 0, 1)) * soft(t / 1.5) * (1 - soft((t - 2.4) / 4.4)))
		end
	end
	return most
end

-- A streak: a thread of pale air that runs along with the gust and curls over once.
type Streak = { part: Part, trail: Trail, born: number, from: Vector3, curl: number, high: number }
local function streaks(): { Streak }
	local all: { Streak } = {}
	for i = 1, 4 do
		local p = Instance.new("Part")
		p.Name, p.Size, p.Transparency = "Streak", Vector3.one * 0.1, 1
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position = Vector3.new(0, 0.07, 0), Vector3.new(0, -0.07, 0)
		a.Parent, b.Parent = p, p
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = a, b
		trail.Lifetime, trail.MinLength, trail.FaceCamera = 0.75, 0.2, true
		trail.Color = ColorSequence.new(Color3.fromRGB(255, 244, 228))
		trail.LightInfluence, trail.LightEmission = 0.4, 0.3
		trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.72), NumberSequenceKeypoint.new(1, 1) })
		trail.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(1, 0) })
		trail.Enabled = false
		trail.Parent = p
		p.Parent = workspace
		all[i] = { part = p, trail = trail, born = -1, from = Vector3.zero, curl = 0, high = 0 }
	end
	return all
end

function Wind.run()
	local all = streaks()
	local due, set = 0, 0
	RunService.Heartbeat:Connect(function()
		local camera = workspace.CurrentCamera.CFrame
		local eye, clock = camera.Position, os.clock()
		local away = math.abs(eye.X) > 1800 -- beyond the gate, or up with the sleigh
		Wind.Here = if Ease.Indoors or away then 0 else Wind.blow(eye.X, eye.Z, Wind.now())
		if math.abs(Wind.Here - set) > 0.03 or Wind.Here == 0 and set ~= 0 then
			set = Wind.Here
			workspace.GlobalWind = CALM:Lerp(FULL, if GuiService.ReducedMotionEnabled then 0 else set)
		end

		if Wind.Here > 0.45 and clock > due and Ease.Level > 0 and not GuiService.ReducedMotionEnabled then
			due = clock + 0.45 + math.random() * 0.7
			for _, s in all do
				if s.born < 0 then
					local ahead = eye + camera.LookVector * Vector3.new(1, 0, 1) * (16 + math.random() * 26)
					local from = ahead - WAY * 34 + Vector3.new(-WAY.Z, 0, WAY.X) * (math.random() - 0.5) * 30
					s.born, s.from, s.curl, s.high = clock, from, 0.75 + math.random() * 0.5, math.max(Land.height(ahead.X, ahead.Z) + 5, eye.Y - 3) + math.random() * 8
					s.part.Position = Vector3.new(from.X, s.high, from.Z)
					s.trail:Clear()
					s.trail.Enabled = true
					break
				end
			end
		end
		for _, s in all do
			if s.born >= 0 then
				local t = clock - s.born
				local round = soft((t - s.curl) / 0.6) * math.pi * 2 -- one loop on its way
				local along = t * 40 + math.sin(round) * 2.6
				local up = math.sin(t * 2.3 + s.curl * 9) * 1.1 + (1 - math.cos(round)) * 2.2
				s.part.Position = Vector3.new(s.from.X + WAY.X * along, s.high + up, s.from.Z + WAY.Z * along)
				if t > 1.8 then
					s.trail.Enabled = false
				end
				if t > 2.7 then
					s.born = -1
				end
			end
		end
	end)
end

return Wind
