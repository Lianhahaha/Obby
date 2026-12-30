local StudioTestService = game:GetService("StudioTestService")
local done = Instance.new("RemoteEvent")
done.Name = "BotDone"
done.OnServerEvent:Connect(function(_, text)
	print("[LastLight] RESULT " .. text)
	StudioTestService:EndTest(text)
end)
done.Parent = game:GetService("ReplicatedStorage")
