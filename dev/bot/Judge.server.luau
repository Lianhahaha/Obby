local StudioTestService = game:GetService("StudioTestService")
local done = Instance.new("RemoteEvent")
done.Name = "BotDone"
done.OnServerEvent:Connect(function(_, text)
	print("[LastLight] RESULT " .. text)
	StudioTestService:EndTest(text)
end)
-- A player must come into the world once, not twice.
local function watch(player)
	local spawns = 0
	player.CharacterAdded:Connect(function()
		spawns += 1
		if spawns > 1 then print("[LastLight] FAIL spawned " .. spawns .. " times") end
	end)
end
for _, player in game:GetService("Players"):GetPlayers() do watch(player) end
game:GetService("Players").PlayerAdded:Connect(watch)
local short = Instance.new("RemoteEvent")
short.Name = "ShortTrip"
short.OnServerEvent:Connect(function()
	workspace:SetAttribute("StopsPerTrip", 1)
end)
short.Parent = game:GetService("ReplicatedStorage")
done.Parent = game:GetService("ReplicatedStorage")
