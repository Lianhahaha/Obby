--!strict
-- The ice breaks behind every step, and freezes again slower and slower.
local TweenService = game:GetService("TweenService")
local Build = require(script.Parent.Parent.Build)
local Kit = require(script.Parent.Kit)

local COUNT, SIZE = 16, 8
local HALF = COUNT * SIZE / 2
local MIDDLE = -HALF + 24 -- the near edge of the lake is a step from the entry
local SECONDS = 40

local function build(place: Model, origin: CFrame)
	-- Snow all round, with a square hole for the lake.
	local wide = 380
	for _, side in { -1, 1 } do
		Kit.snow(place, Vector3.new(wide, 8, wide * 2 + HALF * 2), origin * CFrame.new(side * (HALF + wide / 2), -4, MIDDLE))
		Kit.snow(place, Vector3.new(HALF * 2, 8, wide), origin * CFrame.new(0, -4, MIDDLE + side * (HALF + wide / 2)))
	end
	for _, side in { -1, 1 } do
		Build.part(place, "Bank", Vector3.new(1, 34, HALF * 2), origin * CFrame.new(side * HALF, -21, MIDDLE), Color3.fromRGB(70, 88, 120), Enum.Material.Glacier)
		Build.part(place, "Bank", Vector3.new(HALF * 2, 34, 1), origin * CFrame.new(0, -21, MIDDLE + side * HALF), Color3.fromRGB(70, 88, 120), Enum.Material.Glacier)
	end
	local deep = Build.part(place, "Deep", Vector3.new(HALF * 2, 1, HALF * 2), origin * CFrame.new(0, -30, MIDDLE), Color3.fromRGB(16, 34, 60), Enum.Material.Glass)
	deep.Reflectance = 0.1

	local ice = Instance.new("Folder")
	ice.Name = "Ice"
	ice.Parent = place
	local random = Random.new(8)
	for i = 1, COUNT do
		for k = 1, COUNT do
			local tile = Build.part(ice, string.format("%d_%d", i, k), Vector3.new(SIZE - 0.12, 1, SIZE - 0.12),
				origin * CFrame.new(-HALF + (i - 0.5) * SIZE, -0.5, MIDDLE - HALF + (k - 0.5) * SIZE),
				Color3.fromRGB(150, 190, 226):Lerp(Color3.fromRGB(196, 222, 244), random:NextNumber()), Enum.Material.Ice)
			tile.Transparency = 0.12
		end
	end
	local trees = Random.new(12)
	for i = 1, 22 do
		local angle = i / 22 * math.pi * 2
		local r = trees:NextNumber(112, 150)
		Kit.bareTree(place, origin, Vector3.new(math.cos(angle) * r, 0, MIDDLE + math.sin(angle) * r - 24), trees:NextNumber(24, 40), trees)
	end
	for _, x in { -1, 1 } do
		for _, z in { -1, 0, 1 } do
			Build.lamp(place, origin * CFrame.new(x * (HALF + 5), 0, MIDDLE + z * HALF), 11, Kit.Cold, 46)
		end
	end
end

local function play(place: Model, origin: CFrame, game_: Kit.Game)
	local ice = place:FindFirstChild("Ice") :: Folder
	local home: { [Part]: Color3 } = {}
	for _, tile in ice:GetChildren() do
		home[tile :: Part] = (tile :: Part).Color
	end
	local broken: { [Part]: boolean } = {}
	local running = true
	local began = os.clock()

	local function crack(tile: Part)
		broken[tile] = true
		tile.Color = Color3.fromRGB(92, 128, 176)
		TweenService:Create(tile, TweenInfo.new(0.7), { Transparency = 0.55 }):Play()
		task.delay(0.75, function()
			tile.CanCollide = false
			tile.Transparency = 1
			task.wait(math.min(9, 4 + (os.clock() - began) / 8))
			if running then
				tile.Color = home[tile]
				tile.Transparency = 0.12
				tile.CanCollide = true
				broken[tile] = nil
			end
		end)
	end

	game_.tell("Thin ice", "Get onto the lake.", 6)
	task.wait(6)
	began = os.clock()
	game_.tell("Keep moving", "The ice will not hold you twice.", SECONDS)
	while os.clock() - began < SECONDS and #game_.players() > 0 do
		task.wait(0.08)
		for _, player in game_.players() do
			local root = game_.root(player)
			if root then
				local p = origin:PointToObjectSpace(root.Position)
				local i = math.floor((p.X + HALF) / SIZE) + 1
				local k = math.floor((p.Z - MIDDLE + HALF) / SIZE) + 1
				if p.Y < -9 then
					game_.out(player, "The water was colder than it looked.")
				elseif i < 1 or i > COUNT or k < 1 or k > COUNT then
					if os.clock() - began > 1.5 then
						game_.out(player, "You left the ice.")
					end
				elseif p.Y < 4.6 then
					local tile = ice:FindFirstChild(string.format("%d_%d", i, k)) :: Part
					if tile and not broken[tile] then
						crack(tile)
					end
				end
			end
		end
	end
	running = false
	for _, player in game_.players() do
		game_.safe(player)
	end
	task.delay(3, function()
		for tile, color in home do
			tile.Color = color
			tile.Transparency = 0.12
			tile.CanCollide = true
		end
	end)
end

return { name = "Thin Ice", rule = "The ice breaks behind you and freezes again. Keep moving.", build = build, play = play } :: Kit.Stop
