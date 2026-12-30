--!strict
local World = require(script.Parent.World)
local Sun = require(script.Parent.Sun)
local Progress = require(script.Parent.Progress)

if not workspace:FindFirstChild("World") then
	local started = os.clock()
	World.build()
	print(string.format("[LastLight] world built in %.1fs", os.clock() - started))
end
Sun.run()
Progress.run()
workspace:SetAttribute("Ready", true)

-- Characters wait for the ground (CharacterAutoLoads is off in the project file).
local Players = game:GetService("Players")
Players.CharacterAutoLoads = true
for _, player in Players:GetPlayers() do
	if not player.Character then
		task.spawn(player.LoadCharacterAsync, player)
	end
end
