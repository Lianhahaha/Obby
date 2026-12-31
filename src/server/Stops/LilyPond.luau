--!strict
-- Lily pads that sink behind every step, and come back up slower and slower.
local TweenService = game:GetService("TweenService")
local Build = require(script.Parent.Parent.Build)
local Kit = require(script.Parent.Kit)

local COUNT, SIZE = 16, 8
local HALF = COUNT * SIZE / 2
local MIDDLE = -HALF + 24 -- the near edge of the pond is a step from the entry
local SECONDS = 40

local function build(place: Model, origin: CFrame)
	-- Meadow all round, with a square hole for the pond.
	local wide = 380
	for _, side in { -1, 1 } do
		Kit.blades(origin * CFrame.new(side * (HALF + 68), 0, MIDDLE), 128, HALF * 2 + 264)
		Kit.blades(origin * CFrame.new(0, 0, MIDDLE + side * (HALF + 68)), HALF * 2 + 8, 128)
		Kit.grass(place, Vector3.new(wide, 8, wide * 2 + HALF * 2), origin * CFrame.new(side * (HALF + wide / 2), -4, MIDDLE))
		Kit.grass(place, Vector3.new(HALF * 2, 8, wide), origin * CFrame.new(0, -4, MIDDLE + side * (HALF + wide / 2)))
		local earth = Color3.fromRGB(62, 52, 44)
		Build.part(place, "Bank", Vector3.new(1, 34, HALF * 2), origin * CFrame.new(side * (HALF + 0.4), -18, MIDDLE), earth, Enum.Material.Ground)
		Build.part(place, "Bank", Vector3.new(HALF * 2, 34, 1), origin * CFrame.new(0, -18, MIDDLE + side * (HALF + 0.4)), earth, Enum.Material.Ground)
	end
	Build.part(place, "Deep", Vector3.new(HALF * 2, 1, HALF * 2), origin * CFrame.new(0, -26, MIDDLE), Color3.fromRGB(12, 26, 34), Enum.Material.Mud)
	local water = Build.part(place, "Water", Vector3.new(HALF * 2, 0.2, HALF * 2), origin * CFrame.new(0, -1.5, MIDDLE), Color3.fromRGB(34, 62, 78), Enum.Material.Glass)
	water.Transparency, water.Reflectance, water.CanCollide = 0.25, 0.22, false

	local pads = Instance.new("Folder")
	pads.Name = "Pads"
	pads.Parent = place
	local random = Random.new(8)
	for i = 1, COUNT do
		for k = 1, COUNT do
			-- The square holds you; the round leaf is what you see.
			local at = origin * CFrame.new(-HALF + (i - 0.5) * SIZE, -0.5, MIDDLE - HALF + (k - 0.5) * SIZE)
			local tile = Build.part(pads, string.format("%d_%d", i, k), Vector3.new(SIZE, 1, SIZE), at, Color3.new(), Enum.Material.SmoothPlastic)
			tile.Transparency = 1
			tile.CastShadow = false
			local color = Color3.fromRGB(70, 128, 74):Lerp(Color3.fromRGB(128, 172, 92), random:NextNumber())
			local across = random:NextNumber(7.4, 8.4)
			local leaf = Build.egg(tile, "Leaf", Vector3.new(across, 0.7, across), at * CFrame.new(0, 0.16 + random:NextNumber(0, 0.12), 0) * CFrame.Angles(0, random:NextNumber(0, 6), 0), color, Enum.Material.Fabric)
			leaf.CastShadow = false
			local rim = Build.egg(leaf, "Petal", Vector3.new(across + 0.35, 0.5, across + 0.35), leaf.CFrame * CFrame.new(0, -0.06, 0), color:Lerp(Color3.fromRGB(150, 110, 80), 0.45), Enum.Material.SmoothPlastic)
			rim.CastShadow = false
			if random:NextNumber() < 0.1 then
				local heart = at * CFrame.new(random:NextNumber(-2, 2), 0.8, random:NextNumber(-2, 2))
				for petal = 1, 7 do
					Build.egg(leaf, "Petal", Vector3.new(0.6, 0.24, 1.5), heart * CFrame.Angles(0, petal / 7 * math.pi * 2, 0) * CFrame.Angles(math.rad(32), 0, 0) * CFrame.new(0, 0, -0.6), Color3.fromRGB(238, 190, 214), Enum.Material.SmoothPlastic).CastShadow = false
				end
				Build.ball(leaf, "Petal", heart.Position + Vector3.new(0, 0.3, 0), 0.5, Color3.fromRGB(244, 206, 96), Enum.Material.SmoothPlastic).CanCollide = false
			end
		end
	end
	local trees = Random.new(12)
	for i = 1, 64 do
		local angle = i / 64 * math.pi * 2
		local r = trees:NextNumber(108, 176)
		Kit.tree(place, origin, Vector3.new(math.cos(angle) * r, 0, MIDDLE + math.sin(angle) * r - 24), trees)
	end
	for _, x in { -1, 1 } do
		for _, z in { -1, 0, 1 } do
			Build.lamp(place, origin * CFrame.new(x * (HALF + 5), 0, MIDDLE + z * HALF), 11, Kit.Lamp, 46)
		end
	end
end

-- Moves a leaf and its flower together.
local function sink(tile: Part, deep: number, seconds: number)
	local leaf = tile:FindFirstChild("Leaf") :: BasePart
	local home = leaf:GetAttribute("Home") :: CFrame?
	if not home then
		home = leaf.CFrame
		leaf:SetAttribute("Home", leaf.CFrame)
		for _, petal in leaf:GetChildren() do
			if petal:IsA("BasePart") then
				petal:SetAttribute("Home", petal.CFrame)
			end
		end
	end
	local info = TweenInfo.new(seconds, Enum.EasingStyle.Sine)
	TweenService:Create(leaf, info, { CFrame = (home :: CFrame) - Vector3.new(0, deep, 0) }):Play()
	for _, petal in leaf:GetChildren() do
		if petal:IsA("BasePart") then
			TweenService:Create(petal, info, { CFrame = (petal:GetAttribute("Home") :: CFrame) - Vector3.new(0, deep, 0) }):Play()
		end
	end
end

local function play(place: Model, origin: CFrame, game_: Kit.Game)
	local pads = place:FindFirstChild("Pads") :: Folder
	local broken: { [Part]: boolean } = {}
	local running = true
	local began = os.clock()

	local function crack(tile: Part)
		broken[tile] = true
		sink(tile, 0.7, 0.7)
		task.delay(0.75, function()
			tile.CanCollide = false
			sink(tile, 5, 0.6)
			task.wait(math.min(9, 4 + (os.clock() - began) / 8))
			if running then
				sink(tile, 0, 0.5)
				task.wait(0.45)
				tile.CanCollide = true
				broken[tile] = nil
			end
		end)
	end

	game_.tell("Lily Pond", "Get onto the leaves.", 6)
	task.wait(6)
	began = os.clock()
	game_.tell("Keep moving", "A leaf only holds you once.", SECONDS)
	while os.clock() - began < SECONDS and #game_.players() > 0 do
		task.wait(0.08)
		for _, player in game_.players() do
			local root = game_.root(player)
			if root then
				local p = origin:PointToObjectSpace(root.Position)
				local i = math.floor((p.X + HALF) / SIZE) + 1
				local k = math.floor((p.Z - MIDDLE + HALF) / SIZE) + 1
				if p.Y < -9 then
					game_.sound("Splash", 1)
					game_.out(player, "You fell in the pond.")
				elseif i < 1 or i > COUNT or k < 1 or k > COUNT then
					if os.clock() - began > 1.5 then
						game_.out(player, "You left the pond.")
					end
				elseif p.Y < 4.6 then
					local tile = pads:FindFirstChild(string.format("%d_%d", i, k)) :: Part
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
		for _, tile in pads:GetChildren() do
			sink(tile :: Part, 0, 0.5);
			(tile :: Part).CanCollide = true
		end
	end)
end

return { name = "Lily Pond", rule = "Every leaf sinks behind you. Keep moving.", build = build, play = play } :: Kit.Stop
