--!strict
-- Old trees all round Santa's clearing. The way the sleigh comes in and goes out stays open: only flowers grow there.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Land = require(Shared.Land)
local Flight = require(Shared.Flight)
local Build = require(script.Parent.Build)
local Elder = require(script.Parent.Elder)
local Forest = require(script.Parent.Forest)

local Grove = {}
local V = Vector3.new
local S = Land.Station

-- The lines the sleigh flies near the ground, so no crown reaches into them.
local flown: { Vector3 } = {}
for _, path in { Flight.leave(Flight.home(), true), Flight.arrive(Flight.home()) } do
	for i, p in path.points do
		if i % 2 == 0 and p.Y < 130 then
			table.insert(flown, p)
		end
	end
end
local WIDE = 21 -- half the room it gets: the sleigh, its bells and a wind
function Grove.free(x: number, z: number, top: number): boolean
	for _, p in flown do
		if p.Y - 10 < top and (p.X - x) ^ 2 + (p.Z - z) ^ 2 < WIDE ^ 2 then
			return false
		end
	end
	return true
end

function Grove.build(parent: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Grove"
	folder.Parent = parent
	local random = Random.new(1224)
	local stand: { { at: Vector3, room: number } } = {}
	local grown = 0
	for _ = 1, 9000 do
		if grown >= 84 then
			break
		end
		local x, z = S.x + random:NextNumber(-250, 250), S.z + random:NextNumber(-250, 250)
		local deep = Land.grove(x, z)
		if deep <= 0 or Land.clear(x, z) <= 0 or math.sqrt((x - Land.Workshop.x) ^ 2 + (z - Land.Workshop.z) ^ 2) < 34 or (x - Land.Spawn.x) ^ 2 + (z - Land.Spawn.z) ^ 2 < 62 ^ 2 or x < 62 and z < 118 then -- from the start one sees the great tree
			continue
		end
		-- Low trees in front, tall ones behind, so the wood rises like a wall of a hall.
		local kind = if deep < 0.35 then (if random:NextNumber() < 0.7 then Elder.Young else 6) else Elder.pick(random)
		local tall = Elder.height(kind, random)
		local at = Build.ground(x, z)
		local room = Elder.room(kind)
		local free = Grove.free(x, z, at.Y + tall)
		for k = 1, 8 do -- not at the foot of a slope, where the ground would rise into the leaves
			local a = k * math.pi / 4
			free = free and Land.height(x + math.cos(a) * 15, z + math.sin(a) * 15) < at.Y + 3
		end
		for _, fir in Land.Firs do
			free = free and (fir[1] - x) ^ 2 + (fir[2] - z) ^ 2 > 13 ^ 2
		end
		for _, o in stand do
			if not free then
				break
			end
			free = (o.at - V(x, 0, z)).Magnitude > (o.room + room) * 0.8
		end
		if free then
			grown += 1
			table.insert(stand, { at = V(x, 0, z), room = room })
			Forest.tree(folder, "Elder" .. kind, at, tall, random, 13)
			local bx, bz = x + random:NextNumber(-6, 6), z + random:NextNumber(-6, 6)
			if Land.clear(bx, bz) > -4 then
				local low = random:NextNumber()
				if low < 0.4 then
					Forest.put(folder, if low < 0.2 then "Fern" else "FernTall", CFrame.new(Build.ground(bx, bz) - V(0, 0.2, 0)) * CFrame.Angles(0, low * 40, 0), random:NextNumber(2.2, 3.6))
				elseif low < 0.5 then
					Forest.rock(folder, if low < 0.45 then "BoulderMoss" else "LogMossy", Build.ground(bx, bz), random:NextNumber(2, 3.4), random)
				end
			end
			if grown % 50 == 0 then
				task.wait()
			end
		end
	end
	folder:SetAttribute("Trees", grown)

	-- Meadow flowers down the lane, thick at its sides and thin in the middle, where the runners pass.
	local flowers = 0
	for _ = 1, 1600 do
		if flowers >= 380 then
			break
		end
		local east = random:NextNumber() < 0.6
		local x = if east then random:NextNumber(212, 372) else random:NextNumber(4, 62)
		local side = (random:NextNumber() ^ 0.6) * 22 * (if random:NextNumber() < 0.5 then -1 else 1)
		local z = S.z + side
		if Land.pathDistance(x, z) > 6 and math.noise(x / 14, z / 14, 5) > -0.15 then
			flowers += 1
			local name = ({ "FlowerA", "FlowerC", "Cosmos", "Lavender", "BluePoppy", "FlowerB" })[math.floor((math.noise(x / 24, z / 24, 9) + 0.5) * 5.9) % 6 + 1]
			Forest.put(folder, name, CFrame.new(Build.ground(x, z) - V(0, 0.15, 0)) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0), random:NextNumber(1.9, 2.9))
		end
	end
	folder:SetAttribute("Flowers", flowers)
end

return Grove
