--!strict
-- Blue hour. Everything far is cool; only lamps, fire and windows are warm.
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Land = require(Shared.Land)
local Sleigh = require(script.Parent.Sleigh)

local Sky = {}

type Mood = { haze: number, density: number, exposure: number, air: Color3, decay: Color3, tint: Color3, ambient: Color3 }

local FIELD: Mood = {
	haze = 1.3, density = 0.34, exposure = 0.45,
	air = Color3.fromRGB(122, 140, 184), decay = Color3.fromRGB(58, 74, 122), tint = Color3.fromRGB(226, 238, 255), ambient = Color3.fromRGB(104, 124, 176),
}
-- The stops are closer, paler and quieter.
local STOP: Mood = {
	haze = 2.4, density = 0.47, exposure = 0.35,
	air = Color3.fromRGB(112, 126, 158), decay = Color3.fromRGB(72, 84, 116), tint = Color3.fromRGB(226, 236, 255), ambient = Color3.fromRGB(100, 114, 154),
}

local function loop(name: string, volume: number): Sound
	local s = Instance.new("Sound")
	s.Name = name
	s.SoundId = (Config.Sounds :: any)[name]
	s.Looped = true
	s.Volume = volume
	s.Parent = SoundService
	s:Play()
	return s
end

function Sky.run()
	local air = Lighting:WaitForChild("Atmosphere") :: Atmosphere
	local grade = Lighting:WaitForChild("Grade") :: ColorCorrectionEffect
	local sleigh = workspace:WaitForChild("Sleigh")

	local wind, music, crickets, bells = loop("Wind", 0.3), loop("Music", 0.3), loop("Crickets", 0.22), loop("Bells", 0)
	local ice = Instance.new("Sound")
	ice.SoundId = Config.Sounds.Ice
	ice.Parent = SoundService
	sleigh:GetAttributeChangedSignal("SoundIce"):Connect(function()
		local volume = (sleigh:GetAttribute("SoundIce") or 0) :: number
		if volume > 0 then
			ice.Volume = volume
			ice:Play()
		end
	end)

	-- Fireflies over the field, snow at the stops. Both stay around the camera.
	local cloud = Instance.new("Part")
	cloud.Name = "Air"
	cloud.Anchored = true
	cloud.CanCollide, cloud.CanQuery, cloud.CanTouch = false, false, false
	cloud.Transparency = 1
	cloud.Size = Vector3.new(90, 22, 90)
	cloud.Parent = workspace
	local function specks(color: Color3, rate: number, size: number): ParticleEmitter
		local e = Instance.new("ParticleEmitter")
		e.Shape = Enum.ParticleEmitterShape.Box
		e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		e.Rate = rate
		e.Lifetime = NumberRange.new(5, 9)
		e.Speed = NumberRange.new(0.3, 1.4)
		e.SpreadAngle = Vector2.new(180, 180)
		e.Size = NumberSequence.new(size)
		e.Color = ColorSequence.new(color)
		e.LightEmission = 1
		e.Parent = cloud
		return e
	end
	local fireflies = specks(Color3.fromRGB(226, 255, 140), 20, 0.2)
	fireflies.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.15), NumberSequenceKeypoint.new(0.5, 0.8), NumberSequenceKeypoint.new(0.7, 0.15), NumberSequenceKeypoint.new(1, 1) })
	local snow = specks(Color3.fromRGB(224, 234, 255), 130, 0.17)
	snow.LightEmission = 0.4
	snow.Acceleration = Vector3.new(-1.6, -1.5, 0.8)
	snow.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.1), NumberSequenceKeypoint.new(0.85, 0.1), NumberSequenceKeypoint.new(1, 1) })

	-- Gifts light the world tree, for everybody.
	local GLASS = Color3.fromRGB(70, 78, 104)
	local function tree()
		local count = Config.TreeLightsAtStart + ((workspace:GetAttribute("TreeLights") or 0) :: number)
		for _, item in CollectionService:GetTagged("TreeLight") do
			local bulb = item :: BasePart
			local on = (bulb:GetAttribute("Order") :: number) <= count
			if on ~= (bulb.Material == Enum.Material.Neon) then
				bulb.Material = if on then Enum.Material.Neon else Enum.Material.Glass
				bulb.Color = if on then Color3.new(1, 1, 1) else GLASS
				TweenService:Create(bulb, TweenInfo.new(2), { Color = if on then Color3.fromRGB(255, 146, 66) else GLASS }):Play()
				local light = bulb:FindFirstChildOfClass("PointLight")
				if light then
					light.Enabled = on
				end
			end
		end
	end
	for _, item in CollectionService:GetTagged("TreeLight") do
		(item :: BasePart).Color = GLASS
	end
	workspace:GetAttributeChangedSignal("TreeLights"):Connect(tree)
	tree()

	-- Christmas bulbs breathe, a seventh of them at a time.
	local lights: { { part: BasePart, color: Color3, beat: number, group: number } } = {}
	local function twinkle(item: Instance)
		if item:IsA("BasePart") then
			table.insert(lights, { part = item, color = item.Color, beat = (item:GetAttribute("Beat") or 0) :: number, group = #lights % 10 })
		end
	end
	for _, item in CollectionService:GetTagged("Twinkle") do
		twinkle(item)
	end
	local here = Vector3.new(Land.Station.x, Land.Station.y, Land.Station.z)
	local turn = 0

	local away = 0
	RunService.RenderStepped:Connect(function(delta)
		local camera = workspace.CurrentCamera
		local gone = camera.CFrame.Position.X > 1800
		-- The change happens inside the cloud, so it can be quick.
		away += ((if gone then 1 else 0) - away) * math.min(1, delta * 4)
		local function number(key: string): number
			return (FIELD :: any)[key] + ((STOP :: any)[key] - (FIELD :: any)[key]) * away
		end
		local function color(key: string): Color3
			return (FIELD :: any)[key]:Lerp((STOP :: any)[key], away)
		end
		air.Haze, air.Density = number("haze"), number("density")
		air.Color, air.Decay = color("air"), color("decay")
		Lighting.ExposureCompensation = number("exposure")
		Lighting.OutdoorAmbient = color("ambient")
		grade.TintColor = color("tint")
		fireflies.Enabled = not gone
		snow.Enabled = gone
		cloud.CFrame = CFrame.new(camera.Focus.Position + Vector3.new(0, 6, 0))

		crickets.Volume = 0.22 * (1 - away)
		music.Volume = 0.3 * (1 - away * 0.75)
		wind.Volume = 0.3 + away * 0.25
		local near = math.clamp(1 - ((sleigh:FindFirstChild("Car4") :: Model):GetPivot().Position - camera.CFrame.Position).Magnitude / 260, 0, 1)
		local ring = math.max((sleigh:GetAttribute("SoundBells") or 0) :: number, math.clamp(Sleigh.Speed / 60, 0, 0.5) * near)
		bells.Volume += (ring - bells.Volume) * math.min(1, delta * 9)

		if (camera.CFrame.Position - here).Magnitude < 260 then
			turn = (turn + 1) % 10
			local now = os.clock()
			for _, l in lights do
				if l.group == turn then
					local s = 0.5 + 0.5 * math.sin(now * 1.5 + l.beat * 0.9)
					l.part.Color = l.color:Lerp(Color3.new(), 0.62 * s * s * s)
				end
			end
		end

		local flicker = 1.5 + math.noise(os.clock() * 3.1) * 0.7
		for _, light in CollectionService:GetTagged("FireLight") do
			(light :: PointLight).Brightness = flicker
		end
	end)
end

return Sky
