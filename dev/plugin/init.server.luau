-- Last Light dev plugin. Does nothing in any other place.
-- Shows the land while editing, and plays the courses by itself in test builds.
local StudioTestService = game:GetService("StudioTestService")
local RunService = game:GetService("RunService")

if RunService:IsRunning() then return end
if not game:IsLoaded() then game.Loaded:Wait() end
task.wait(2)
if not workspace:GetAttribute("LastLight") then return end

if not workspace:FindFirstChild("World") then
	local ok, problem = pcall(function()
		require(game:GetService("ServerScriptService").Server.World).build()
	end)
	print("[LastLight] edit build", ok, problem)
	workspace.CurrentCamera.CFrame = CFrame.lookAt(Vector3.new(150, 48, 40), Vector3.new(-100, 14, 0))
end

if workspace:GetAttribute("AutoTest") then
	local ok, result = pcall(function()
		return StudioTestService:ExecutePlayModeAsync({})
	end)
	print("[LastLight] test finished", ok, result)
end
