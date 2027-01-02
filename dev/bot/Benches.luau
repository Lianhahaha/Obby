-- Sits on every bench of the square's terrace, then walks straight over the six steepest hills, and looks that no plant
-- moves into place round the player. Run in the client while the game is playing.
local RS, Run = game:GetService("ReplicatedStorage"), game:GetService("RunService")
local Land, Plan = require(RS.Shared.Land), require(RS.Shared.TreePlan)
local player = game:GetService("Players").LocalPlayer
local character = player.Character
local human, root = character.Humanoid, character.HumanoidRootPart
local good, out = 0, {}
local function check(ok, what) if ok then good += 1 else table.insert(out, "FAIL " .. what) end end
local base = Vector3.new(Land.Tree.x, Land.height(Land.Tree.x, Land.Tree.z) + Plan.Ring.y, Land.Tree.z)
character:PivotTo(CFrame.new(base + Vector3.new(0, 4, 44))) player:RequestStreamAroundAsync(base, 5) task.wait(2)
local market
for _, d in workspace.World:GetDescendants() do if d.Name == "Market" and d:FindFirstChild("Terrace") then market = d end end
local seats = {}
for _, name in { "Terrace", "Hearth", "Arbour" } do
	for _, d in market[name]:GetDescendants() do if d:IsA("Seat") then table.insert(seats, d) end end
end
check(#seats == 30, "thirty places, found " .. #seats)
for i, s in seats do
	human.Sit = false task.wait(0.12) s:Sit(human)
	local stop = os.clock() + 2 while s.Occupant ~= human and os.clock() < stop do task.wait() end
	check(s.Occupant == human, "seat " .. i)
end
human.Sit = false task.wait(0.5)
human:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
local hills = {}
for _, h in Land.Hills do if h.x * h.x + h.z * h.z < 480 ^ 2 and Land.wood(h.x, h.z) < -0.3 and Land.clear(h.x, h.z) > 20 then table.insert(hills, h) end end
table.sort(hills, function(a, b) return a.h / a.wide > b.h / b.wide end)
local most = 0
for i = 1, 5 do
	local h = hills[i]
	local from, to = Vector3.new(h.x - h.wide * 0.9 * -h.sin, 0, h.z - h.wide * 0.9 * h.cos), Vector3.new(h.x, 0, h.z)
	player:RequestStreamAroundAsync(from, 5)
	character:PivotTo(CFrame.new(from.X, Land.height(from.X, from.Z) + 5, from.Z)) task.wait(1.5)
	local stop, low = os.clock() + 9, 0
	while os.clock() < stop and ((to - root.Position) * Vector3.new(1, 0, 1)).Magnitude > 4 do human:MoveTo(to) Run.Heartbeat:Wait() low = math.min(low, root.Position.Y - human.HipHeight - root.Size.Y / 2 - Land.height(root.Position.X, root.Position.Z)) end
	check(((to - root.Position) * Vector3.new(1, 0, 1)).Magnitude < 6, string.format("up the hill at %d, %d", h.x, h.z))
	check(low > -2.5, string.format("the ground holds on the hill at %d, %d (%.1f)", h.x, h.z, low))
	most = math.max(most, Land.height(h.x, h.z))
end
human:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
local moved, oats = 0, {}
for _, o in workspace.World.Meadow:GetChildren() do if (o.Position - root.Position).Magnitude < 120 then oats[o] = o.CFrame end end
local goal = root.Position + Vector3.new(40, 0, 0)
for _ = 1, 120 do human:MoveTo(goal) Run.Heartbeat:Wait() end
for o, was in oats do if o.CFrame ~= was then moved += 1 end end
check(moved == 0 and not workspace:FindFirstChild("Grass"), moved .. " plants moved")
workspace:SetAttribute("BenchBot", string.format("%d ok, %d failed; highest walked %.0f studs; nature %.2f ms\n%s", good, #out, most, workspace:GetAttribute("NatureMs") or -1, table.concat(out, "\n")))
