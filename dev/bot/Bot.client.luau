-- Plays all three courses with the real character, the real camera rule and the real physics.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer

while not workspace:GetAttribute("Ready") do task.wait() end
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local root = character:WaitForChild("HumanoidRootPart")
local Courses = require(ReplicatedStorage.Shared.Courses)
local Land = require(ReplicatedStorage.Shared.Land)
require(player.PlayerScripts:WaitForChild("PlayerModule")):GetControls():Disable()
task.wait(3)

local fails, passes = 0, 0
local function check(ok, name)
	if ok then passes += 1 else fails += 1 end
	print("[LastLight] " .. (if ok then "ok   " else "FAIL ") .. name)
end

local camera = workspace.CurrentCamera
camera.CameraType = Enum.CameraType.Scriptable
local look = -Vector3.xAxis
local shot: CFrame? = nil
RunService:BindToRenderStep("BotCamera", 150, function()
	camera.CameraType = Enum.CameraType.Scriptable
	local from = root.Position - look * 16 + Vector3.new(0, 7, 0)
	camera.CFrame = shot or CFrame.lookAt(from, root.Position + look * 6)
end)
local function face(kind)
	if kind == "sun" then look = Vector3.new(-1, 0, 0.35).Unit
	elseif kind == "dusk" then look = Vector3.new(1, 0, 0.35).Unit end
end
local function flat(v) return Vector3.new(v.X, 0, v.Z) end
local function top(s) return Vector3.new(s.x, s.y, s.z) end
local function reach(s, dir)
	local a = math.rad(s.heading)
	local along = math.abs(dir:Dot(Vector3.new(math.cos(a), 0, math.sin(a))))
	local across = math.sqrt(math.max(0, 1 - along * along))
	return math.min(along > 1e-3 and s.sx / 2 / along or 1e9, across > 1e-3 and s.sz / 2 / across or 1e9)
end
local function on(s)
	local d = root.Position - top(s)
	return humanoid.FloorMaterial ~= Enum.Material.Air and flat(d).Magnitude < s.sx / 2 + 2 and d.Y > 1 and d.Y < 6
end
local function go(target, near, limit, extra)
	local stop = os.clock() + limit
	while os.clock() < stop do
		local d = flat(target - root.Position)
		if d.Magnitude < near then break end
		humanoid:Move(d.Unit * math.min(1, d.Magnitude / 1.5))
		if extra and extra() then break end
		RunService.Heartbeat:Wait()
	end
	humanoid:Move(Vector3.zero)
end

-- The rule itself
local sun = Lighting:GetSunDirection()
print(string.format("[LastLight] sun direction %.2f %.2f %.2f", sun.X, sun.Y, sun.Z))
check(sun.X < -0.9 and sun.Y > 0 and sun.Y < 0.35, "the sun is low and toward -X")
local gold, blue
for _, m in game:GetService("CollectionService"):GetTagged("LightStone") do
	if m:GetAttribute("Kind") == "sun" then gold = m else blue = m end
end
face("sun") task.wait(0.7)
check(gold.Slab.CanCollide and not blue.Slab.CanCollide, "looking at the sun: gold holds, blue does not")
face("dusk") task.wait(0.7)
check(blue.Slab.CanCollide and not gold.Slab.CanCollide, "looking away: blue holds, gold does not")

local shotsOnly = workspace:GetAttribute("ShotsOnly")
for c, course in if shotsOnly then {} else Courses.List do
	local clean = 0
	character:PivotTo(CFrame.new(top(course.steps[1]) + Vector3.new(0, 4, 0)))
	task.wait(0.8)
	for i = 1, #course.steps - 1 do
		local a, b = course.steps[i], course.steps[i + 1]
		face(if a.kind == "sun" or a.kind == "dusk" then a.kind else b.kind)
		go(top(a), 0.8, 2)
		local dir = flat(top(b) - top(a)).Unit
		local edge = reach(a, dir) - 0.9
		go(top(b), 1, 3, function() return flat(root.Position - top(a)):Dot(dir) > edge end)
		humanoid.Jump = true
		humanoid:Move(dir)
		task.wait(0.12)
		face(b.kind)
		if b.lift then
			local middle = top(b) - dir * (b.sx / 2 + b.gap / 2)
			local stop = os.clock() + 5
			while os.clock() < stop and root.Position.Y < b.y + 4 do
				local d = flat(middle - root.Position)
				humanoid:Move(if d.Magnitude > 0.5 then d.Unit * math.min(1, d.Magnitude / 3) else Vector3.zero)
				RunService.Heartbeat:Wait()
			end
		end
		go(top(b), 1, 2.5)
		local stop = os.clock() + 1.2
		while not on(b) and os.clock() < stop do task.wait() end
		if on(b) then clean += 1 else
			local d = root.Position - top(b)
			check(false, string.format("%s: %d %s to %d %s, off by (%.1f, %.1f, %.1f)", course.name, i, a.kind, i + 1, b.kind, d.X, d.Y, d.Z))
			face(b.kind) task.wait(0.4)
			character:PivotTo(CFrame.new(top(b) + Vector3.new(0, 4, 0)))
			task.wait(0.6)
		end
	end
	check(clean == #course.steps - 1, string.format("%s: %d of %d jumps made", course.name, clean, #course.steps - 1))
	task.wait(0.5)
end
if not shotsOnly then
check(player:GetAttribute("Lanterns") == 9, "nine lanterns lit, got " .. tostring(player:GetAttribute("Lanterns")))
check(player:GetAttribute("Kite") == true, "the kite is given")

character:PivotTo(CFrame.new(300, 60, 0)) task.wait(1)
ReplicatedStorage.ReturnToLantern:FireServer() task.wait(1)
check(flat(root.Position - top(Courses.List[3].steps[#Courses.List[3].steps])).Magnitude < 6, "Back returns to the last lantern")
end

local frames, begin = 0, os.clock()
while os.clock() - begin < 3 do RunService.RenderStepped:Wait() frames += 1 end
print(string.format("[LastLight] %.0f frames a second, %d parts", frames / 3, #workspace.World:GetDescendants()))

local swings = game:GetService("CollectionService"):GetTagged("Swing")
local steady = #swings == 2
for _, s in swings do
	local up = s.Position.Y - Land.height(s.Position.X, s.Position.Z)
	if up < 1 or up > 5 then steady = false end
end
check(steady, "both swings hang where they should")
local air = Lighting.Atmosphere
print(string.format("[LastLight] clock %.2f, haze %.2f, density %.2f", Lighting.ClockTime, air.Haze, air.Density))
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
local function view(name, x, up, z, tx, tup, tz)
	shot = CFrame.lookAt(Vector3.new(x, Land.height(x, z) + up, z), Vector3.new(tx, Land.height(tx, tz) + tup, tz))
	task.wait(1.5)
	print("[LastLight] SHOT " .. name)
	task.wait(1.6)
end
view("spawn", 92, 6, 4, -100, 9, 0)
view("tree", -100, 7, 50, -170, 16, 30)
view("pond", -262, 13, -40, -340, 8, -76)
view("course", 60, 14, -30, -40, 12, -110)
view("lift", 215, 20, 100, 150, 45, 190)
local low = RunService.RenderStepped:Connect(function() workspace:SetAttribute("SunLevel", 0.03) end)
shot = CFrame.lookAt(Vector3.new(92, Land.height(92, 0) + 6, 4), Vector3.new(-100, 14, 0))
task.wait(5)
view("low", 92, 6, 4, -100, 9, 0)
low:Disconnect()
workspace:SetAttribute("BlueHour", true)
task.wait(8)
check(gold.Slab.CanCollide and blue.Slab.CanCollide, "blue hour: every stone holds")
view("blue", 60, 14, -30, -40, 12, -110)
shot = nil
workspace:SetAttribute("BlueHour", false)
ReplicatedStorage:WaitForChild("HurrySun"):FireServer()
local function within(seconds, test)
	local stop = os.clock() + seconds
	while os.clock() < stop do if test() then return true end task.wait() end
	return false
end
check(within(9, function() return workspace:GetAttribute("BlueHour") == true end), "the server's sun really sets")
check(within(9, function() return workspace:GetAttribute("BlueHour") == false and workspace:GetAttribute("SunLevel") > 0.7 end), "and comes back up")
ReplicatedStorage:WaitForChild("BotDone"):FireServer(string.format("%d ok, %d failed", passes, fails))
