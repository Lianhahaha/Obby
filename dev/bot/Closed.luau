-- While the rides are on hold (Config.GateOpen, Config.SleighOpen): walks at the shut gate and through the sleigh.
-- Nobody may pass the one or sit in the other. Run in the client while the game is playing.
local RS, Run = game:GetService("ReplicatedStorage"), game:GetService("RunService")
local Land = require(RS.Shared.Land)
local player = game:GetService("Players").LocalPlayer
local character = player.Character
local human, root = character.Humanoid, character.HumanoidRootPart
local good, out = 0, {}
local function check(ok, what) if ok then good += 1 else table.insert(out, "FAIL " .. what) end end
local function put(x, z) player:RequestStreamAroundAsync(Vector3.new(x, 10, z), 5) character:PivotTo(CFrame.new(x, Land.height(x, z) + 4, z)) task.wait(2) end
local function walk(goal, seconds) local stop = os.clock() + seconds while os.clock() < stop do human:MoveTo(goal) Run.Heartbeat:Wait() end end
local gate = Vector3.new(Land.Gate.x, 0, Land.Gate.z)
local way = Vector3.new(6, 0, 16).Unit
for _, side in { 1, -1 } do
	local from, to = gate + way * 11 * side, gate - way * 11 * side
	put(from.X, from.Z) walk(to, 3)
	check(((root.Position - gate) * Vector3.new(1, 0, 1)):Dot(way) * side > 0.4, "the gate holds from side " .. side)
	check((root.Position - gate).Magnitude < 60 and not player:GetAttribute("Realm"), "nobody is taken away")
end
local seats = {}
for _, d in workspace.Sleigh:GetDescendants() do if d:IsA("Seat") then table.insert(seats, d) end check(not d:IsA("ProximityPrompt"), "no prompt on the sleigh") end
check(#seats == 14, "fourteen seats, found " .. #seats)
for i = 1, #seats, 3 do
	local s = seats[i]
	character:PivotTo(s.CFrame + Vector3.new(0, 4, 0)) task.wait(0.8)
	check(not human.Sit and not s.Occupant, "seat " .. i .. " stays empty")
end
put(137, 100)
workspace:SetAttribute("ClosedBot", string.format("%d ok, %d failed\n%s", good, #out, table.concat(out, "\n")))
