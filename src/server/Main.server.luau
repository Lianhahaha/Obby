--!strict
local World = require(script.Parent.World)
local Trip = require(script.Parent.Trip)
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
People.run()
Progress.run()
Portals.run()
Trip.run()
Keeping.run()
Four.run()
Library.run()
Playground.run()
-- Hammocks (Square.luau) take whoever asks for it and is near.
game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt, player)
	local seat, human = prompt.Parent, player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if prompt:GetAttribute("Use") == "lie" and seat and seat:IsA("Seat") and not seat.Occupant and human and human.Health > 0 and not human.Sit then
		seat:Sit(human)
	end
end)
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
