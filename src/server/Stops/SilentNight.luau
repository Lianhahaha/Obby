--!strict
-- Walk while the bells ring. When they stop, something at the far end opens its eyes.
local Build = require(script.Parent.Parent.Build)
local Kit = require(script.Parent.Kit)

local LENGTH = 200

local function build(place: Model, origin: CFrame)
	Kit.grass(place, Vector3.new(900, 8, 900), origin * CFrame.new(0, -4, -120))
	Kit.blades(origin * CFrame.new(0, 0, -100), 400, 480)
	Kit.lampRows(place, origin, 34, 20, -LENGTH, 44)
	local random = Random.new(3)
	for _ = 1, 70 do
		local side = if random:NextNumber() < 0.5 then -1 else 1
		Kit.tree(place, origin, Vector3.new(side * random:NextNumber(48, 150), 0, random:NextNumber(-LENGTH - 60, 40)), random)
	end
	-- The gate at the end, with the only warm light here.
	for _, side in { -1, 1 } do
		Build.part(place, "Gate", Vector3.new(2.4, 15, 2.4), origin * CFrame.new(side * 11, 7.5, -LENGTH), Build.Stone, Enum.Material.Slate)
		Build.lamp(place, origin * CFrame.new(side * 11, 15, -LENGTH), 1.4, Build.Warm, 50)
	end
	Build.part(place, "Gate", Vector3.new(27, 2, 2.8), origin * CFrame.new(0, 15.6, -LENGTH), Build.Stone, Enum.Material.Slate)

	-- It stands behind the gate, far taller than a person should be.
	local it = Build.group(place, "Watcher")
	local black = Color3.fromRGB(16, 15, 22)
	local foot = origin * CFrame.new(0, 0, -LENGTH - 46)
	Build.egg(it, "Cloak", Vector3.new(17, 46, 13), foot * CFrame.new(0, 17, 0), black, Enum.Material.Fabric)
	Build.egg(it, "Hood", Vector3.new(10, 12, 10), foot * CFrame.new(0, 40, 1.5), black, Enum.Material.Fabric)
	for _, side in { -1, 1 } do
		local a, b, c = Vector3.new(side * 2.5, 45, 1), Vector3.new(side * 8, 53, 0), Vector3.new(side * 7, 63, 2)
		Build.rod(it, "Horn", foot * a, foot * b, 1.4, black, Enum.Material.Wood)
		Build.rod(it, "Horn", foot * b, foot * c, 1, black, Enum.Material.Wood)
		Build.rod(it, "Horn", foot * b, foot * Vector3.new(side * 13, 58, 1), 0.7, black, Enum.Material.Wood)
		local eye = Build.egg(it, "Eye", Vector3.new(1.7, 0.75, 0.5), foot * CFrame.new(side * 1.9, 40.5, 6.4), Color3.fromRGB(255, 96, 60), Enum.Material.Neon)
		eye.Transparency = 1
	end
end

local function play(place: Model, origin: CFrame, game_: Kit.Game)
	local it = place:FindFirstChild("Watcher") :: Model
	local random = Random.new()
	local function eyes(open: boolean)
		for _, p in it:GetChildren() do
			if p.Name == "Eye" then
				(p :: BasePart).Transparency = if open then 0 else 1
			end
		end
	end
	local function finished()
		for _, player in game_.players() do
			local root = game_.root(player)
			if root and origin:PointToObjectSpace(root.Position).Z < -LENGTH then
				game_.safe(player)
			end
		end
	end

	local stop = os.clock() + 80
	while os.clock() < stop and #game_.players() > 0 do
		local left = stop - os.clock()
		game_.tell("Walk", "The bells are ringing. Reach the gate.", left)
		game_.sound("Bells", 0.7)
		local ring = os.clock() + random:NextNumber(3.2, 5.4)
		while os.clock() < ring do
			finished()
			task.wait(0.1)
		end
		game_.sound("Bells", 0)
		game_.tell("Stand still", "It is looking.", stop - os.clock())
		task.wait(0.85) -- time to read it, stop, and for the message to arrive
		eyes(true)
		local stood: { [Player]: Vector3 } = {}
		for _, player in game_.players() do
			local root = game_.root(player)
			if root then
				stood[player] = root.Position
			end
		end
		local quiet = os.clock() + random:NextNumber(2.2, 3.4)
		while os.clock() < quiet do
			task.wait(0.1)
			for _, player in game_.players() do
				local root = game_.root(player)
				if root and stood[player] and (root.Position - stood[player]).Magnitude > 1.6 then
					game_.out(player, "It saw you move.")
				end
			end
		end
		eyes(false)
	end
	finished()
	for _, player in game_.players() do
		game_.out(player, "The bells did not start again.")
	end
end

return { name = "Silent Night", rule = "Walk while the bells ring. Stand still when they stop.", build = build, play = play } :: Kit.Stop
