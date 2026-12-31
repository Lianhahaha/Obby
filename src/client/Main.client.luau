--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- The black opening goes up first, so nobody watches the land being built.
require(script.Parent.Hud).run()
while not workspace:GetAttribute("Ready") do
	task.wait(0.05)
end

require(script.Parent.Look).run()
require(script.Parent.Sleigh).run()
require(script.Parent.Sky).run()
require(script.Parent.Gate).run()
require(script.Parent.Move).run()
require(script.Parent.Nature).run()

local WindShake = require(ReplicatedStorage:WaitForChild("WindShake")) :: any
WindShake:Init({ MatchWorkspaceWind = true })
