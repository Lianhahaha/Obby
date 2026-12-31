-- Walks the forest path under the fallen giant to the fire in the glade, and Santa's clearing: arch, platform, workshop, fire.
-- Run in the client while playing; the answer is in workspace's attribute "Woods".
local Players, RS, Run = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService")
local player = Players.LocalPlayer
local character = player.Character
local human, root = character:WaitForChild("Humanoid"), character:WaitForChild("HumanoidRootPart")
local Land = require(RS.Shared.Land)
require(player.PlayerScripts:WaitForChild("PlayerModule")):GetControls():Disable()
human:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
local out, bad, good = {}, 0, 0
local function feet() return root.Position.Y - root.Size.Y / 2 - human.HipHeight end
local function drop(x, z) player:RequestStreamAroundAsync(Vector3.new(x, 10, z), 5) character:PivotTo(CFrame.new(x, Land.height(x, z) + 7, z)) task.wait(1) end
local function go(name, x, z, slack)
	local stop, at, flat = os.clock() + 6, Vector3.new(x, 0, z), Vector3.new(1, 0, 1)
	while os.clock() < stop and ((at - root.Position) * flat).Magnitude > 1.5 do human:MoveTo(Vector3.new(x, root.Position.Y, z)) Run.Heartbeat:Wait() end
	human:MoveTo(root.Position)
	local d, up = ((at - root.Position) * flat).Magnitude, feet() - Land.height(x, z)
	workspace:SetAttribute("Woods", name)
	if d < 2 and math.abs(up) < (slack or 2) then good += 1 else
		bad += 1 table.insert(out, string.format("FAIL %s: %.1f away, %.1f high", name, d, up))
		drop(x, z)
	end
end
local fast = Run.PreSimulation:Connect(function() human.WalkSpeed = 30 end)
local path = Land.Paths[#Land.Paths]
drop(path[3][1], path[3][2])
for i = 3, #path - 1 do for k = 1, 5 do local t = k / 5 go("path " .. i .. "." .. k, path[i][1] + (path[i + 1][1] - path[i][1]) * t, path[i][2] + (path[i + 1][2] - path[i][2]) * t) end end
local G = Land.Glade
for i = 0, 6 do local a = math.rad(90 + i * 51) go("round the glade " .. i, G.x + math.cos(a) * 11.6, G.z + math.sin(a) * 11.6) end
-- The nooks: in from the path, and a seat in each of them.
for _, n in Land.Nooks do
	drop(n.from[1], n.from[2])
	local dx, dz = n.x - n.from[1], n.z - n.from[2]
	local long = math.sqrt(dx * dx + dz * dz)
	local stay = if n.name == "pond" then 13 else 9
	for k = 1, 3 do local t = (long - stay) / long * k / 3 go(n.name .. " way in " .. k, n.from[1] + dx * t, n.from[2] + dz * t) end
	local home = workspace.World.Props.Nooks:FindFirstChild(n.name)
	local seats = {}
	for _, s in home and home:GetDescendants() or {} do if s:IsA("Seat") then table.insert(seats, s) end end
	human:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
	local sat = 0
	for _, s in seats do
		for _ = 1, 4 do -- a body that has just got up refuses the next seat for a moment
			human.Sit = false task.wait(0.35) s:Sit(human)
			local stop = os.clock() + 0.6 while s.Occupant ~= human and os.clock() < stop do task.wait() end
			if s.Occupant == human then break end
		end
		if s.Occupant == human then sat += 1 end
	end
	human.Sit = false task.wait(0.3)
	human:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
	if #seats >= 3 and sat == #seats then good += 1 else bad += 1 table.insert(out, string.format("FAIL seats of %s: %d of %d", n.name, sat, #seats)) end
end
local S = Land.Paths[2]
drop(S[2][1], S[2][2])
go("under the arch", S[3][1], S[3][2]) go("the platform", 128, 119) go("along it", 156, 119) go("off it", 156, 110) go("cocoa", 152, 106)
go("round the sleigh", 190, 118) go("behind it", 186, 146)
local W = Land.Workshop
local cf = CFrame.lookAt(Vector3.new(W.x, 0, W.z), Vector3.new(Land.Station.x + 20, 0, Land.Station.z))
for _, p in { { "before the workshop", 0, -20 }, { "its porch", 0, -12 }, { "its door", 0, -9 }, { "inside", 0, -4 }, { "at the bench", 2, 2 }, { "out again", 0, -12 }, { "on the grass", 0, -20 } } do local at = cf * Vector3.new(p[2], 0, p[3]) go(p[1], at.X, at.Z) end
drop(112, 152) go("to the fire", Land.SantaFire.x + 5, Land.SantaFire.z - 5)
fast:Disconnect() human:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
workspace:SetAttribute("Woods", string.format("%d ok, %d failed\n%s", good, bad, table.concat(out, "\n")))
