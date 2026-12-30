--!strict
-- Turns the shared sun level into light, haze, colour and sound.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Config)

local Sky = {}

type Look = { clock: number, haze: number, density: number, air: Color3, decay: Color3, tint: Color3, ambient: Color3, shift: Color3, exposure: number, cloud: Color3 }

-- "air" colours the haze near the sun, "decay" the side of the sky facing away from it.
local HIGH: Look = {
	clock = Config.SunHighClock, haze = 2.1, density = 0.31, exposure = -0.22,
	air = Color3.fromRGB(236, 200, 158), decay = Color3.fromRGB(128, 126, 142), tint = Color3.fromRGB(255, 241, 222),
	ambient = Color3.fromRGB(108, 100, 98), shift = Color3.fromRGB(44, 28, 4), cloud = Color3.fromRGB(255, 226, 190),
}
local LOW: Look = {
	clock = Config.SunLowClock, haze = 2.5, density = 0.34, exposure = -0.05,
	air = Color3.fromRGB(238, 160, 108), decay = Color3.fromRGB(122, 98, 118), tint = Color3.fromRGB(255, 230, 212),
	ambient = Color3.fromRGB(106, 88, 94), shift = Color3.fromRGB(64, 30, 4), cloud = Color3.fromRGB(255, 176, 132),
}
local BLUE: Look = {
	clock = Config.BlueClock, haze = 1.6, density = 0.36, exposure = 0.55,
	air = Color3.fromRGB(112, 126, 178), decay = Color3.fromRGB(92, 76, 122), tint = Color3.fromRGB(222, 230, 255),
	ambient = Color3.fromRGB(84, 94, 134), shift = Color3.fromRGB(0, 0, 0), cloud = Color3.fromRGB(128, 134, 176),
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
	local rays = Lighting:WaitForChild("SunRays") :: SunRaysEffect
	local clouds = workspace.Terrain:WaitForChild("Clouds") :: Clouds

	loop("Wind", 0.35)
	loop("Music", 0.28)
	local birds, crickets = loop("Birds", 0.2), loop("Crickets", 0)

	-- Pollen in the light, fireflies in the blue hour. Both drift around the camera.
	local cloud = Instance.new("Part")
	cloud.Name = "Air"
	cloud.Anchored = true
	cloud.CanCollide, cloud.CanQuery, cloud.CanTouch = false, false, false
	cloud.Transparency = 1
	cloud.Size = Vector3.new(90, 16, 90)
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
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.2), NumberSequenceKeypoint.new(0.5, 0.7), NumberSequenceKeypoint.new(0.7, 0.2), NumberSequenceKeypoint.new(1, 1) })
		e.Parent = cloud
		return e
	end
	local pollen = specks(Color3.fromRGB(255, 220, 160), 14, 0.09)
	pollen.Acceleration = workspace.GlobalWind * 0.12
	local fireflies = specks(Color3.fromRGB(214, 255, 120), 26, 0.24)
	fireflies.Enabled = false

	local level = (workspace:GetAttribute("SunLevel") or 1) :: number
	local blue = if workspace:GetAttribute("BlueHour") then 1 else 0
	RunService.RenderStepped:Connect(function(delta)
		local target = (workspace:GetAttribute("SunLevel") or 1) :: number
		local isBlue = workspace:GetAttribute("BlueHour") == true
		level += (target - level) * math.min(1, delta * 0.7)
		blue += ((if isBlue then 1 else 0) - blue) * math.min(1, delta * 0.45)

		local function number(key: string): number
			local day = (LOW :: any)[key] + ((HIGH :: any)[key] - (LOW :: any)[key]) * level
			return day + ((BLUE :: any)[key] - day) * blue
		end
		local function color(key: string): Color3
			return (LOW :: any)[key]:Lerp((HIGH :: any)[key], level):Lerp((BLUE :: any)[key], blue)
		end
		Lighting.ClockTime = number("clock")
		Lighting.ExposureCompensation = number("exposure")
		Lighting.OutdoorAmbient = color("ambient")
		Lighting.ColorShift_Top = color("shift")
		air.Haze, air.Density = number("haze"), number("density")
		air.Color, air.Decay = color("air"), color("decay")
		grade.TintColor = color("tint")
		clouds.Color = color("cloud")
		rays.Intensity = 0.12 * (1 - blue)
		birds.Volume = 0.2 * (1 - blue)
		crickets.Volume = 0.3 * blue
		pollen.Enabled = not isBlue
		fireflies.Enabled = isBlue
		cloud.CFrame = CFrame.new(workspace.CurrentCamera.Focus.Position + Vector3.new(0, 4, 0))
	end)
end

return Sky
