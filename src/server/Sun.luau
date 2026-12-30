--!strict
-- One sun for the whole server. It publishes two attributes on Workspace: SunLevel and BlueHour.
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Config)

local Sun = { Cycle = 1 }

local level = 1

function Sun.lift()
	if not workspace:GetAttribute("BlueHour") then
		level = math.min(1, level + Config.LanternLift)
		workspace:SetAttribute("SunLevel", level)
	end
end

function Sun.run()
	workspace:SetAttribute("SunLevel", level)
	workspace:SetAttribute("BlueHour", false)
	task.spawn(function()
		while true do
			local passed = task.wait(1)
			level = math.max(0, level - passed / Config.SunsetSeconds)
			workspace:SetAttribute("SunLevel", level)
			if level <= 0 then
				workspace:SetAttribute("BlueHour", true)
				task.wait(Config.BlueHourSeconds)
				level = 1
				Sun.Cycle += 1
				workspace:SetAttribute("SunLevel", level)
				workspace:SetAttribute("BlueHour", false)
			end
		end
	end)
end

return Sun
