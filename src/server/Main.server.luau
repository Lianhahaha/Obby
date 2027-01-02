--!strict
local World = require(script.Parent.World)
local Trip = require(script.Parent.Trip)
local Forest = require(script.Parent.Forest)
local Progress = require(script.Parent.Progress)
local Portals = require(script.Parent.Portals)
local Keeping = require(script.Parent.Keeping)
local Library = require(script.Parent.Library)
local Four = require(script.Parent.Four)
local People = require(script.Parent.People)
local Playground = require(script.Parent.Playground)

if not workspace:FindFirstChild("World") then
	local started = os.clock()
	World.build()
	print(string.format("[LastLight] world built in %.1fs", os.clock() - started))
end
Forest.meadow(workspace:WaitForChild("World"))
People.run()
Progress.run()
Portals.run()
Trip.run()
Keeping.run()
Four.run()
Library.run()
Playground.run()
workspace:SetAttribute("Ready", true)

-- Characters wait for the ground (CharacterAutoLoads is off in the project file).
local Players = game:GetService("Players")
-- Everybody already here is loaded first. Switching auto-loading on before that can spawn them twice.
local function waiting(): Player?
	for _, player in Players:GetPlayers() do
		if not player.Character then
			return player
		end
	end
	return nil
end
local nextUp = waiting()
while nextUp do
	pcall(nextUp.LoadCharacterAsync, nextUp)
	if not nextUp.Character then
		task.wait()
	end
	nextUp = waiting()
end
Players.CharacterAutoLoads = true
