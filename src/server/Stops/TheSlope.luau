--!strict
-- A long green hill, a lamp at the top, and Christmas baubles the size of cars.
local Build = require(script.Parent.Parent.Build)
local Kit = require(script.Parent.Kit)
local Forest = require(script.Parent.Parent.Forest)

local LONG, WIDE, TILT = 190, 64, math.rad(17)
local SECONDS = 50
local FASTEST = 42 -- without this they reach 97 studs a second at the bottom and nobody can step aside

local PAINT = { Color3.fromRGB(150, 8, 16), Color3.fromRGB(196, 120, 22), Color3.fromRGB(8, 92, 48), Color3.fromRGB(12, 60, 140) }

local function build(place: Model, origin: CFrame)
	Kit.grass(place, Vector3.new(900, 8, 420), origin * CFrame.new(0, -4, 206))
	Kit.blades(origin * CFrame.new(0, 0, 104), 400, 208)
	local slope = origin * CFrame.new(0, 0, -4) * CFrame.Angles(TILT, 0, 0)
	Kit.grass(place, Vector3.new(WIDE, 8, LONG), slope * CFrame.new(0, -4, -LONG / 2)).Name = "Slope"
	local top = slope * CFrame.new(0, 0, -LONG)
	local shelf = CFrame.new(top.Position) * origin.Rotation
	Kit.grass(place, Vector3.new(WIDE, 8, 70), shelf * CFrame.new(0, -4, -34))
	for _, side in { -1, 1 } do
		-- Banks of earth keep everything on the run.
		Kit.grass(place, Vector3.new(26, 16, LONG + 40), slope * CFrame.new(side * (WIDE / 2 + 12), -1, -LONG / 2 - 10) * CFrame.Angles(0, 0, math.rad(side * 16)))
		for z = 20, LONG, 42 do
			local at = (slope * CFrame.new(side * (WIDE / 2 + 7), 7, -z)).Position
			Build.lamp(place, CFrame.new(at), 9, Kit.Lamp, 75)
		end
	end
	Build.lamp(place, shelf * CFrame.new(0, 0, -12), 14, Build.Warm, 70)
	place:SetAttribute("Top", shelf.Position)
	local random = Random.new(5)
	-- Bushes and rocks where the banks begin, and trees along the top of them.
	for _, side in { -1, 1 } do
		for k = 0, 8 do
			Forest.plant(place, "bush", origin * Vector3.new(side * (WIDE / 2 - 2 + k * 3.6), random:NextNumber(0, 1), random:NextNumber(3, 9)), random:NextNumber(1.6, 2.6), random)
		end
		for z = 14, LONG + 10, 15 do
			local at = slope * Vector3.new(side * random:NextNumber(WIDE / 2 + 13, WIDE / 2 + 21), 4, -z)
			Forest.any(place, at, random)
		end
	end
	for _ = 1, 46 do
		local side = if random:NextNumber() < 0.5 then -1 else 1
		Kit.tree(place, origin, Vector3.new(side * random:NextNumber(66, 150), 0, random:NextNumber(4, 90)), random)
	end
end

local function play(place: Model, origin: CFrame, game_: Kit.Game)
	local random = Random.new()
	local slope = origin * CFrame.new(0, 0, -4) * CFrame.Angles(TILT, 0, 0)
	local topY = (place:GetAttribute("Top") :: Vector3).Y
	local balls = Instance.new("Folder")
	balls.Name = "Balls"
	balls.Parent = place

	game_.tell("Climb", "Reach the lamp at the top. Do not get rolled.", SECONDS)
	local stop, nextBall = os.clock() + SECONDS, 0
	while os.clock() < stop and #game_.players() > 0 do
		task.wait(0.05)
		if os.clock() > nextBall and #balls:GetChildren() < 16 then
			nextBall = os.clock() + random:NextNumber(0.85, 1.35)
			local width = random:NextNumber(6.5, 10)
			local ball = Build.ball(balls, "Bauble", (slope * CFrame.new(random:NextNumber(-WIDE / 2 + 8, WIDE / 2 - 8), width / 2 + 0.5, -LONG + 4)).Position, width, PAINT[random:NextInteger(1, #PAINT)], Enum.Material.SmoothPlastic)
			ball.Reflectance = 0.16
			ball.Anchored = false
			ball.CustomPhysicalProperties = PhysicalProperties.new(0.4, 0.9, 0.2)
			ball.AssemblyLinearVelocity = slope.LookVector * -26 + slope.RightVector * random:NextNumber(-4, 4)
			ball:SetNetworkOwner(nil)
		end
		for _, b in balls:GetChildren() do
			local ball = b :: Part
			if origin:PointToObjectSpace(ball.Position).Z > 6 then
				ball:Destroy()
				continue
			end
			local speed = ball.AssemblyLinearVelocity.Magnitude
			if speed > FASTEST then
				ball.AssemblyLinearVelocity *= FASTEST / speed
				ball.AssemblyAngularVelocity *= FASTEST / speed
			end
			for _, player in game_.players() do
				local root = game_.root(player)
				if root and (root.Position - ball.Position).Magnitude < ball.Size.X / 2 + 1.3 then
					game_.out(player, "A bauble rolled right over you.")
				end
			end
		end
		for _, player in game_.players() do
			local root = game_.root(player)
			if root and root.Position.Y > topY + 1.5 then
				game_.safe(player)
			end
		end
	end
	balls:Destroy()
	for _, player in game_.players() do
		game_.out(player, "The lamp went out before you reached it.")
	end
end

return { name = "The Slope", rule = "Climb to the lamp. Giant baubles are rolling down.", build = build, play = play } :: Kit.Stop
