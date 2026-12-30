-- Last Light dev plugin. Does nothing in any other place.
-- Shows the land while editing, and plays the courses by itself in test builds.
local StudioTestService = game:GetService("StudioTestService")
local RunService = game:GetService("RunService")

if RunService:IsRunning() then return end
-- game.Loaded does not fire while editing, so look for the place's own mark instead.
for _ = 1, 20 do
	if workspace:GetAttribute("LastLight") then break end
	task.wait(0.5)
end
if not workspace:GetAttribute("LastLight") then return end
print("[LastLight] dev plugin on")
task.wait(1)

if not workspace:FindFirstChild("World") then
	local ok, problem = pcall(function()
		require(game:GetService("ServerScriptService").Server.World).build()
	end)
	print("[LastLight] edit build", ok, problem)
	local Land = require(game:GetService("ReplicatedStorage").Shared.Land)
	local random, sum, worst, count = Random.new(3), 0, 0, 0
	local only = RaycastParams.new()
	only.FilterType = Enum.RaycastFilterType.Include
	only.FilterDescendantsInstances = { workspace.Terrain }
	for _ = 1, 3000 do
		local x, z = random:NextNumber(-500, 500), random:NextNumber(-500, 500)
		local h = Land.height(x, z)
		local hit = workspace:Raycast(Vector3.new(x, 200, z), Vector3.new(0, -400, 0), only)
		if hit and h > 2 and hit.Material ~= Enum.Material.Rock then
			local off = hit.Position.Y - h
			sum += off; count += 1; worst = math.max(worst, math.abs(off))
		end
	end
	print(string.format("[LastLight] %s ground is %.2f off on average, %.2f at worst", if math.abs(sum / count) < 0.2 then "ok  " else "FAIL", sum / count, worst))
	workspace.CurrentCamera.CFrame = CFrame.lookAt(Vector3.new(150, 48, 40), Vector3.new(-100, 14, 0))
end

if workspace:GetAttribute("AutoTest") then
	-- Studio drops to its lowest quality in the background, which hides haze and shadows.
	local rendering = settings().Rendering
	local before = rendering.QualityLevel
	rendering.QualityLevel = Enum.QualityLevel.Level21
	local ok, result = pcall(function()
		return StudioTestService:ExecutePlayModeAsync({})
	end)
	rendering.QualityLevel = before
	print("[LastLight] test finished", ok, result)
end
