--!strict
-- Golden hour: a low sun in the west, its glow over half the sky, and every blade of grass lit from behind.
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Land = require(Shared.Land)
local TreePlan = require(Shared.TreePlan)
local Sleigh = require(script.Parent.Sleigh)

local Ease = require(script.Parent.Ease)
local Sky = {}

type Mood = { clock: number, sun: number, stars: number, haze: number, density: number, exposure: number, air: Color3, decay: Color3, tint: Color3, ambient: Color3, snow: number }

-- The last sun comes in flat from the west (-X), where the sky is brightest.
local FIELD: Mood = {
	clock = 17.45, sun = 3.1, stars = 0, haze = 1.7, density = 0.3, exposure = 0.18, snow = 7,
	air = Color3.fromRGB(255, 190, 106), decay = Color3.fromRGB(222, 156, 116), tint = Color3.fromRGB(255, 242, 224), ambient = Color3.fromRGB(172, 140, 120),
}
local STOP: Mood = {
	clock = 17.45, sun = 2.4, stars = 0, haze = 1.5, density = 0.3, exposure = 0.25, snow = 16,
	air = Color3.fromRGB(236, 170, 124), decay = Color3.fromRGB(170, 108, 98), tint = Color3.fromRGB(255, 246, 242), ambient = Color3.fromRGB(136, 114, 130),
}
-- Beyond the gate it is still yesterday evening, and the air is violet.
local REALM: Mood = {
	clock = 18.3, sun = 2, stars = 2500, haze = 2.2, density = 0.42, exposure = 0.55, snow = 8,
	air = Color3.fromRGB(138, 108, 190), decay = Color3.fromRGB(84, 48, 140), tint = Color3.fromRGB(240, 220, 255), ambient = Color3.fromRGB(122, 98, 178),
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
	local heaven = Lighting:WaitForChild("Sky") :: Sky
	local grade = Lighting:WaitForChild("Grade") :: ColorCorrectionEffect
	local bloom = Lighting:WaitForChild("Bloom") :: BloomEffect
	local clouds = workspace.Terrain:WaitForChild("Clouds") :: Clouds
	-- The burning sky is a photograph all the way round. Beyond the gate the plain Roblox sky takes over.
	local GLOW, AMBIENT = Lighting.ColorShift_Top, Lighting.Ambient
	local LEAFY = Color3.fromRGB(238, 214, 146)
	local UNDER = Color3.fromRGB(236, 232, 204) -- light that has come through leaves
	local fire: { [string]: string }, NIGHT: { [string]: string } = {}, {}
	for _, side in { "Bk", "Dn", "Ft", "Lf", "Rt", "Up" } do
		fire["Skybox" .. side] = (heaven :: any)["Skybox" .. side]
		NIGHT["Skybox" .. side] = "rbxasset://textures/sky/sky512_" .. string.lower(side) .. ".tex"
	end
	local sleigh = workspace:WaitForChild("Sleigh")

	local wind, music, birds, crickets, bells = loop("Wind", 0.24), loop("Music", 0.28), loop("Birds", 0.3), loop("Crickets", 0.05), loop("Bells", 0)
	for name, id in { Turn = Config.Sounds.Lantern, Splash = Config.Sounds.Splash } :: { [string]: string } do
		local once = Instance.new("Sound")
		once.SoundId, once.Volume = id, 0.55
		once.Parent = SoundService
		sleigh:GetAttributeChangedSignal("Sound" .. name):Connect(function()
			if Players.LocalPlayer:GetAttribute("Riding") then
				once:Play()
			end
		end)
	end

	-- A few last fireflies, a few flakes, and mist on the grass. All of it stays around the camera.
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
	local fireflies = specks(Color3.fromRGB(226, 255, 140), 5, 0.17)
	fireflies.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.15), NumberSequenceKeypoint.new(0.5, 0.8), NumberSequenceKeypoint.new(0.7, 0.15), NumberSequenceKeypoint.new(1, 1) })
	local snow = specks(Color3.fromRGB(236, 242, 255), 16, 0.13)
	snow.LightEmission = 0.25
	snow.Acceleration = Vector3.new(-1.6, -1.5, 0.8)
	snow.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.1), NumberSequenceKeypoint.new(0.85, 0.1), NumberSequenceKeypoint.new(1, 1) })

	-- Seeds and dust float in the low sun: specks near by, and now and then one so close that it is only a soft disc of light.
	local dust = specks(Color3.fromRGB(255, 206, 120), 16, 0.09)
	dust.Acceleration = Vector3.new(-0.5, 0.05, 0.3)
	dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.25), NumberSequenceKeypoint.new(0.7, 0.35), NumberSequenceKeypoint.new(1, 1) })
	local disc = specks(Color3.fromRGB(255, 184, 88), 2.5, 1)
	disc.Texture = "rbxasset://textures/particles/smoke_main.dds"
	disc.Size = NumberSequence.new(0.9, 1.5)
	disc.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 0.8), NumberSequenceKeypoint.new(0.6, 0.8), NumberSequenceKeypoint.new(1, 1) })
	local function thin() -- fewer on weak devices
		dust.Rate, disc.Rate = 16 * Ease.Now.air, 2.5 * Ease.Now.air
	end
	thin()
	Ease.Changed.Event:Connect(thin)

	local ground = cloud:Clone()
	ground:ClearAllChildren()
	ground.Name = "Mist"
	ground.Size = Vector3.new(210, 1, 210)
	ground.Parent = workspace
	local mist = Instance.new("ParticleEmitter")
	mist.Texture = "rbxasset://textures/particles/smoke_main.dds"
	mist.Shape, mist.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
	mist.Rate, mist.Lifetime = 5, NumberRange.new(11, 16)
	mist.Speed, mist.SpreadAngle = NumberRange.new(0.2, 0.8), Vector2.new(180, 180)
	mist.Acceleration = Vector3.new(-0.1, 0, 0.06)
	mist.Rotation, mist.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-3, 3)
	mist.Size = NumberSequence.new(16, 30)
	mist.Squash = NumberSequence.new(-1.1)
	mist.Color = ColorSequence.new(Color3.fromRGB(226, 186, 178))
	mist.LightInfluence, mist.LightEmission = 0.7, 0.1
	mist.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.92), NumberSequenceKeypoint.new(0.7, 0.92), NumberSequenceKeypoint.new(1, 1) })
	mist.Parent = ground

	-- Gifts light the world tree, for everybody.
	local GLASS = Color3.fromRGB(70, 78, 104)
	local function tree(only: BasePart?)
		local count = Config.TreeLightsAtStart + ((workspace:GetAttribute("TreeLights") or 0) :: number)
		for _, item in if only then { only } else CollectionService:GetTagged("TreeLight") :: { any } do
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
	workspace:GetAttributeChangedSignal("TreeLights"):Connect(function()
		tree()
	end)
	Ease.each("TreeLight", function(bulb: BasePart)
		bulb.Color = GLASS
		tree(bulb)
	end)

	-- Christmas bulbs breathe, a seventh of them at a time.
	local lights: { [Instance]: { part: BasePart, color: Color3, beat: number, group: number } } = {}
	local strung = 0
	local function twinkle(item: Instance)
		if item:IsA("BasePart") then
			strung += 1
			lights[item] = { part = item, color = item.Color, beat = (item:GetAttribute("Beat") or 0) :: number, group = strung % 30 }
		end
	end
	Ease.each("Twinkle", twinkle, function(item)
		lights[item] = nil
	end)
	local turn = 0

	local away, beyond, shade = 0, 0, 0
	local trunk, indoors = Vector3.new(Land.Tree.x, Land.height(Land.Tree.x, Land.Tree.z), Land.Tree.z), false
	RunService.RenderStepped:Connect(function(delta)
		local camera = workspace.CurrentCamera
		local gone = camera.CFrame.Position.X > 1800
		-- The change happens inside the cloud, so it can be quick. The gate changes everything at once.
		away += ((if gone then 1 else 0) - away) * math.min(1, delta * 4)
		beyond = if camera.CFrame.Position.X < -1800 then 1 else 0
		local base: Mood = if beyond == 1 then REALM else FIELD
		local function number(key: string): number
			return (base :: any)[key] + ((STOP :: any)[key] - (base :: any)[key]) * away
		end
		local function color(key: string): Color3
			return (base :: any)[key]:Lerp((STOP :: any)[key], away)
		end
		Lighting.Brightness = base.sun
		if heaven.StarCount ~= base.stars then
			heaven.StarCount = base.stars
						clouds.Enabled = base.stars > 0
			for face, image in fire do
				(heaven :: any)[face] = if base.stars > 0 then NIGHT[face] else image
			end
			Lighting.ColorShift_Top = if base.stars > 0 then Color3.new() else GLOW
			grade.Saturation = if base.stars > 0 then -0.07 else 0.12
		end
		Lighting.ClockTime = base.clock
		-- Eyes get used to the dim light under the trees, a little slower going in than coming out.
		local at = camera.CFrame.Position
		local under = if gone or beyond == 1 or at.Y > 45 then 0 else math.clamp(Land.wood(at.X, at.Z) * 7 + 0.3, 0, 1)
		if not gone and beyond < 1 and at.Y < 250 then
			-- The same up in the tree village.
			under = math.max(under, 0.17 * math.clamp((205 - math.sqrt((at.X - Land.Tree.x) ^ 2 + (at.Z - Land.Tree.z) ^ 2)) / 50, 0, 1))
		end
		shade += (under - shade) * math.min(1, delta * (if under > shade then 0.9 else 1.6))
		if math.abs(under - shade) < 0.004 then
			shade = under -- once settled, the light stops changing, and the engine need not work it out anew
		end
		-- A golden haze between the stems: it lights the wood from behind and takes the wall of dark trunks away.
		local mist = math.clamp((shade - 0.2) / 0.8, 0, 1)
		bloom.Intensity, bloom.Threshold = 0.55 - mist * 0.35, 1.5 + mist -- or a white shirt glows in the lifted light
		air.Density = number("density") + mist * 0.05
		air.Haze = number("haze") + mist * 0.25
		air.Color = color("air"):Lerp(LEAFY, mist * 0.8)
		air.Decay = color("decay"):Lerp(LEAFY, mist * 0.6)
		Lighting.ExposureCompensation = number("exposure") + math.min(shade, 0.17) * 1.2 + mist * (if Lighting.GlobalShadows then 0.32 else 0) -- without shadows the sun shines through the leaves
		Lighting.OutdoorAmbient = color("ambient"):Lerp(UNDER, shade * 0.95)
		Lighting.Ambient = AMBIENT:Lerp(UNDER, shade * 0.7)
		grade.TintColor = color("tint")
		fireflies.Enabled = not gone
		-- No flakes inside the library.
		local d = at - trunk
		local inside = d.X * d.X + d.Z * d.Z < 400 and d.Y > TreePlan.Heart.low - 2 and d.Y < TreePlan.Heart.high + 2
		snow.Rate = if inside then 0 else number("snow")
		if inside ~= indoors then
			indoors = inside
			dust.Enabled, disc.Enabled = not inside, not inside
			if inside then
				snow:Clear()
			end
		end
		local focus = camera.Focus.Position
		cloud.CFrame = CFrame.new(focus + Vector3.new(0, 6, 0))
		ground.CFrame = CFrame.new(focus.X, if gone then 421 else Land.height(focus.X, focus.Z) + 1.5, focus.Z)

		birds.Volume = 0.3 * (1 - away * 0.4) * (1 - beyond)
		crickets.Volume = 0.05 * (1 - away) + 0.12 * beyond
		music.Volume = 0.28 * (1 - away * 0.75)
		wind.Volume = 0.24 + away * 0.2 + beyond * 0.15
		local near = math.clamp(1 - ((sleigh:FindFirstChild("Car4") :: Model):GetPivot().Position - camera.CFrame.Position).Magnitude / 260, 0, 1)
		local ring = math.max((sleigh:GetAttribute("SoundBells") or 0) :: number, math.clamp(Sleigh.Speed / 60, 0, 0.5) * near)
		bells.Volume += (ring - bells.Volume) * math.min(1, delta * 9)

		-- A new colour makes the engine batch that part again, so only bulbs that are near breathe, slower on phones.
		local eye = camera.CFrame.Position
		local now = os.clock()
		for _ = 1, Ease.Level do
			turn = (turn + 1) % 30
			for _, l in lights do
				if l.group == turn and l.part.LocalTransparencyModifier < 1 and (l.part.Position - eye).Magnitude < 130 and (l.part.Position - eye):Dot(camera.CFrame.LookVector) > 0 then
					local s = 0.5 + 0.5 * math.sin(now * 1.5 + l.beat * 0.9)
					l.part.Color = l.color:Lerp(Color3.new(), 0.62 * s * s * s)
				end
			end
		end

		local flicker = 0.16 + math.noise(os.clock() * 3.1) * 0.1
		for _, light in CollectionService:GetTagged("FireLight") do
			(light :: PointLight).Brightness = flicker
		end
	end)
end

return Sky
