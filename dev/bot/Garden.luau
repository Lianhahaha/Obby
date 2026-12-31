-- Walks the path up the hill, both bridges over the brook, and through the falls into the hollow. Run in the client while
-- playing; the answer is in workspace's attribute "Garden".
local Players, RS, Run = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService")
local player = Players.LocalPlayer
local character = player.Character
local human, root = character:WaitForChild("Humanoid"), character:WaitForChild("HumanoidRootPart")
local Land = require(RS.Shared.Land)
require(player.PlayerScripts:WaitForChild("PlayerModule")):GetControls():Disable()
human:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
local out, bad, good = {}, 0, 0
local function feet() return root.Position.Y - root.Size.Y / 2 - human.HipHeight end
local function drop(x, z) character:PivotTo(CFrame.new(x, Land.height(x, z) + 7, z)) task.wait(0.8) end
local function go(name, x, z, y, slack)
	local stop, at = os.clock() + 5, Vector3.new(x, 0, z)
	local flat = Vector3.new(1, 0, 1)
	while os.clock() < stop and ((at - root.Position) * flat).Magnitude > 1.5 do human:MoveTo(Vector3.new(x, root.Position.Y, z)) Run.Heartbeat:Wait() end
	human:MoveTo(root.Position)
	local d, up = ((at - root.Position) * flat).Magnitude, feet() - (y or Land.height(x, z))
	workspace:SetAttribute("Garden", name)
	if d < 2 and math.abs(up) < (slack or 2.5) then good += 1 else
		bad += 1 table.insert(out, string.format("FAIL %s: %.1f away, %.1f high", name, d, up))
		character:PivotTo(CFrame.new(x, (y or Land.height(x, z)) + 6, z)) task.wait(0.6)
	end
end
local fast = Run.PreSimulation:Connect(function() human.WalkSpeed = 28 end)
drop(Land.Trail[1][1], Land.Trail[1][2])
for i = 2, #Land.Trail do go("path " .. i, Land.Trail[i][1], Land.Trail[i][2]) end
for i, b in Land.Bridges do
	local a, c = Vector3.new(b[1], 0, b[2]), Vector3.new(b[3], 0, b[4])
	local on = (c - a).Unit
	for way = 1, 2 do
		local from, to = a - on * 5, c + on * 5
		if way == 2 then from, to = to, from end
		drop(from.X, from.Z)
		local mid = a:Lerp(c, 0.5)
		go("bridge " .. i .. " middle", mid.X, mid.Z, Land.height(a.X, a.Z) + 2, 4)
		go("bridge " .. i .. " end", to.X, to.Z)
	end
end
-- Behind the falling water: along the ledge from either side, then in, then out through the water into the pool.
local F, floor = Land.Falls, Land.Pool.level + 1.7
local function by(u, v) return F.x + u * F.fx - v * F.fz, F.z + u * F.fz + v * F.fx end
for _, side in { 1, -1 } do
	local x, z = by(F.cliff + 8.5, side * 17)
	character:PivotTo(CFrame.new(x, floor + 6, z)) task.wait(0.8)
	x, z = by(F.cliff + 8.5, side * 8) go("ledge " .. side, x, z, floor, 3)
	x, z = by(F.cliff + 6, 0) go("under the falls " .. side, x, z, floor, 3)
	x, z = by(F.cliff - 3, -1) go("hollow " .. side, x, z, floor)
end
fast:Disconnect()
workspace:SetAttribute("Garden", string.format("%d ok, %d failed\n%s", good, bad, table.concat(out, "\n")))
