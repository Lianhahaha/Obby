--!strict
-- Evening fog with depth. Soft banks lie on the land itself, each where the ground is low or between the trees, and drift
-- with the wind; one walks through them and sees hills and stems fade behind one another. Only round the camera, and on
-- phones there are fewer of them, each a little larger.
local RunService = game:GetService("RunService")
local Land = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Land)
local Ease = require(script.Parent.Ease)

local Fog = {}
local NEAR, FAR = 26, 210
local LIFE = 17

-- How gladly fog lies here, from 0 to 1.
local function lies(x: number, z: number, h: number): number
	if Land.wood(x, z) > -0.1 then
		return 0.95
	end
	local round = (Land.height(x + 42, z) + Land.height(x - 42, z) + Land.height(x, z + 42) + Land.height(x, z - 42)) / 4
	return math.clamp(0.3 + (round - h) * 0.09, 0.06, 1)
end

function Fog.run()
	local holder = Instance.new("Part")
	holder.Name = "Fog"
	holder.Anchored, holder.CanCollide, holder.CanQuery, holder.CanTouch = true, false, false, false
	holder.Transparency, holder.Size = 1, Vector3.one
	holder.Parent = workspace
	local from = Instance.new("Attachment")
	from.Parent = holder
	local bank = Instance.new("ParticleEmitter")
	bank.Name = "Bank"
	bank.Texture = "rbxasset://textures/particles/smoke_main.dds"
	bank.Enabled, bank.Rate = false, 0
	bank.Lifetime = NumberRange.new(LIFE - 4, LIFE + 4)
	bank.Speed, bank.SpreadAngle = NumberRange.new(0.1, 0.5), Vector2.new(180, 180)
	bank.Acceleration = Vector3.new(-0.11, 0.005, 0.06)
	bank.Rotation, bank.RotSpeed = NumberRange.new(-9, 9), NumberRange.new(-0.5, 0.5) -- they lie flat
	bank.Color = ColorSequence.new(Color3.fromRGB(255, 226, 190))
	bank.LightInfluence, bank.LightEmission = 0.5, 0.2
	bank.Parent = from

	local function suit()
		local few = Ease.Level < 3
		bank.Size = if few then NumberSequence.new(34, 52) else NumberSequence.new(26, 42)
		bank.Squash = NumberSequence.new(-0.8)
		local thick = if few then 0.72 else 0.76
		bank.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.28, thick), NumberSequenceKeypoint.new(0.7, thick), NumberSequenceKeypoint.new(1, 1) })
	end
	suit()
	Ease.Changed.Event:Connect(suit)

	local function one(eye: Vector3, look: Vector3, nearest: number)
		for _ = 1, 4 do
			-- Mostly where one looks.
			local a = math.atan2(look.Z, look.X) + (math.random() + math.random() - 1) * 2.6
			local d = nearest + (FAR - nearest) * math.sqrt(math.random())
			local x, z = eye.X + math.cos(a) * d, eye.Z + math.sin(a) * d
			local h = math.max(Land.height(x, z), -1)
			if math.random() < lies(x, z, h) then
				from.WorldPosition = Vector3.new(x, h + 3 + math.random() * 5, z)
				bank:Emit(1)
				return
			end
		end
	end

	local due, last = 0, Vector3.new(1e6, 0, 0)
	RunService.Heartbeat:Connect(function(delta)
		local camera = workspace.CurrentCamera :: Camera
		local eye = camera.CFrame.Position
		if Ease.Level == 0 or Ease.Indoors or math.abs(eye.X) > 1800 or eye.Y > 260 then
			return
		end
		if (eye - last).Magnitude > 120 then
			due = 36 -- somewhere else all at once: the fog there is already old
		end
		last = eye
		due = math.min(due + delta * 9 * Ease.Now.air, 36)
		if due >= 1 then -- one in a frame: each needs its own place
			due -= 1
			one(eye, camera.CFrame.LookVector, NEAR)
		end
	end)
end

return Fog
