--!strict
-- Six houses that look the same. Read the signs: only one of them will light up, and the signs move.
local Build = require(script.Parent.Parent.Build)
local Cabin = require(script.Parent.Parent.Cabin)
local Rooms = require(script.Parent.Parent.Rooms)
local Kit = require(script.Parent.Kit)

local MIDDLE = -34
local RING = 50
local SIGNS = { "Star", "Pine", "Bell", "Candle", "Wreath", "Moon" }
local ROUNDS = { 13, 11, 10, 9 }

local function houseAt(origin: CFrame, i: number): CFrame
	local angle = i / #SIGNS * math.pi * 2 -- leaves the way in from the sleigh open
	local p = Vector3.new(math.cos(angle) * RING, 0, MIDDLE + math.sin(angle) * RING)
	return origin * CFrame.lookAt(p, Vector3.new(0, 0, MIDDLE)) -- the door (-Z) looks at the middle
end

local function build(place: Model, origin: CFrame)
	Kit.grass(place, Vector3.new(900, 8, 900), origin * CFrame.new(0, -4, -80))
	Kit.blades(origin * CFrame.new(0, 0, MIDDLE), 420, 420)
	Build.lamp(place, origin * CFrame.new(0, 0, MIDDLE), 14, Kit.Lamp, 60)
	local roofs = { Color3.fromRGB(96, 70, 54), Color3.fromRGB(74, 78, 68), Color3.fromRGB(84, 62, 60) }
	for i = 1, #SIGNS do
		local h = Build.group(place, "House" .. i)
		local cf = houseAt(origin, i)
		Build.part(h, "Floor", Vector3.new(18, 0.6, 16), cf * CFrame.new(0, 0.3, 0), Build.Wood, Enum.Material.WoodPlanks)
		local room = cf * CFrame.new(0, 0.6, 0)
		Cabin.build(h, room, {
			wide = 16.4, deep = 14.4, tall = 9.8, door = 6.8, pitch = 42, chimney = 2.4, roof = roofs[i % #roofs + 1], seed = 400 + i, dark = true,
			holes = {
				{ wall = "front", at = -6.3, wide = 2.2, low = 3, high = 6.6 }, { wall = "front", at = 6.3, wide = 2.2, low = 3, high = 6.6 },
				{ wall = "right", at = 0, wide = 4, low = 3, high = 6.6 },
			},
		})
		-- Enough inside to feel lived in, all of it along the back wall: people come in running.
		Rooms.rug(h, room, 9, 6.4, Color3.fromRGB(122, 56, 48), Color3.fromRGB(206, 188, 158))
		Rooms.shelf(h, room * CFrame.new(-4.4, 0, 6.3), 5.4, 3, Random.new(40 + i), 0.8)
		Rooms.shelf(h, room * CFrame.new(4.4, 0, 6.3), 5.4, 3, Random.new(50 + i), 0.8)
		local board = Build.part(h, "Sign", Vector3.new(12.4, 3.8, 0.4), cf * CFrame.new(0, 11.2, -10.5), Color3.fromRGB(48, 38, 34), Enum.Material.WoodPlanks)
		local face = Instance.new("SurfaceGui")
		face.Face = Enum.NormalId.Front
		face.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		face.PixelsPerStud = 40
		face.LightInfluence = 0
		face.Parent = board
		local text = Instance.new("TextLabel")
		text.Name = "Word"
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundTransparency = 1
		text.FontFace = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
		text.TextColor3 = Color3.fromRGB(255, 232, 196)
		text.TextSize = 128
		text.Text = SIGNS[i]
		text.Parent = face
		local hearth = Build.part(h, "Hearth", Vector3.new(1, 1, 1), cf * CFrame.new(0, 7, 0), Build.Warm, Enum.Material.SmoothPlastic)
		hearth.Transparency = 1
		hearth.CanCollide = false
		Build.glow(hearth, 30, 2.2, Build.Warm).Enabled = false
	end
	local random = Random.new(21)
	for i = 1, 60 do
		local angle = i / 60 * math.pi * 2
		local r = random:NextNumber(92, 170)
		Kit.tree(place, origin, Vector3.new(math.cos(angle) * r, 0, MIDDLE + math.sin(angle) * r), random)
	end
end

local function lights(place: Model, warm: number?)
	for i = 1, #SIGNS do
		local h = place:FindFirstChild("House" .. i) :: Model
		local on = i == warm
		for _, p in h:GetChildren() do
			if p.Name == "Window" then
				(p :: BasePart).Material = if on then Enum.Material.Neon else Enum.Material.Glass;
				(p :: BasePart).Color = if on then Build.Warm else Color3.fromRGB(52, 62, 86)
			elseif p.Name == "Hearth" then
				(p:FindFirstChildOfClass("PointLight") :: PointLight).Enabled = on
			end
		end
	end
end

local function play(place: Model, origin: CFrame, game_: Kit.Game)
	local random = Random.new()
	local words = table.clone(SIGNS)
	for round, seconds in ROUNDS do
		if #game_.players() == 0 then
			break
		end
		lights(place, nil)
		random:Shuffle(words)
		for i = 1, #SIGNS do
			local sign = (place:FindFirstChild("House" .. i) :: Model):FindFirstChild("Sign") :: BasePart
			((sign:FindFirstChildOfClass("SurfaceGui") :: SurfaceGui):FindFirstChild("Word") :: TextLabel).Text = words[i]
		end
		local warm = random:NextInteger(1, #SIGNS)
		game_.tell("Find the " .. words[warm], if round == 1 then "Only that house will light up. Read the signs." else "The signs have moved.", seconds)
		task.wait(seconds)
		lights(place, warm)
		game_.sound("Turn", 0.6)
		local inside = houseAt(origin, warm)
		for _, player in game_.players() do
			local root = game_.root(player)
			if root then
				local p = inside:PointToObjectSpace(root.Position)
				if math.abs(p.X) > 9.4 or math.abs(p.Z) > 9.2 then
					game_.out(player, "You were outside when the lamps went out.")
				end
			end
		end
		game_.tell("The " .. words[warm] .. " lit up", if round < #ROUNDS then "Stay a moment. It moves again." else "That was the last one.", 3)
		task.wait(3)
	end
	lights(place, nil)
	for _, player in game_.players() do
		game_.safe(player)
	end
end

return { name = "The Warm House", rule = "Six houses, one will light up. Get inside it in time.", build = build, play = play } :: Kit.Stop
