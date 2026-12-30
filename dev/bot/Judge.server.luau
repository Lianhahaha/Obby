local StudioTestService = game:GetService("StudioTestService")
local done = Instance.new("RemoteEvent")
done.Name = "BotDone"
done.OnServerEvent:Connect(function(_, text)
	print("[LastLight] RESULT " .. text)
	StudioTestService:EndTest(text)
end)
local hurry = Instance.new("RemoteEvent")
hurry.Name = "HurrySun"
hurry.OnServerEvent:Connect(function()
	local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
	Config.SunsetSeconds, Config.BlueHourSeconds = 5, 5
end)
hurry.Parent = game:GetService("ReplicatedStorage")
done.Parent = game:GetService("ReplicatedStorage")
