--!strict
-- People walk through each other. In a crowd nobody is pushed off a bridge or shut in on a stair, and the server has no
-- pile of bodies to work out.
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")

local People = {}
local GROUP = "People"

function People.join(character: Model)
	local function add(item: Instance)
		if item:IsA("BasePart") then
			item.CollisionGroup = GROUP
		end
	end
	for _, item in character:GetDescendants() do
		add(item)
	end
	character.DescendantAdded:Connect(add)
end

function People.run()
	PhysicsService:RegisterCollisionGroup(GROUP)
	PhysicsService:CollisionGroupSetCollidable(GROUP, GROUP, false)
	local function meet(player: Player)
		player.CharacterAdded:Connect(People.join)
		if player.Character then
			People.join(player.Character)
		end
	end
	Players.PlayerAdded:Connect(meet)
	for _, player in Players:GetPlayers() do
		meet(player)
	end
end

return People
