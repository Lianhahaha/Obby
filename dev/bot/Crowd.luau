-- A full server without other people: thirty dressed avatars that walk about one place. Run on the server while playing; every
-- client counts them as people (src/client/Crowd.luau). WHERE and COUNT are set by build scripts; COUNT 0 sends them home.
local CS, Players = game:GetService("CollectionService"), game:GetService("Players")
local where, count = WHERE, COUNT
for _, m in CS:GetTagged("Puppet") do m:Destroy() end
if count == 0 then return "gone" end
local random = Random.new(5)
local me = Players:GetPlayers()[1]
local looks = me.Character:FindFirstChildOfClass("Humanoid"):GetAppliedDescription()
local first = Players:CreateHumanoidModelFromDescription(looks, Enum.HumanoidRigType.R15)
local parts = 0
for i = 1, count do
	local m = first:Clone()
	m.Name = "Puppet" .. i
	local h = m:FindFirstChildOfClass("Humanoid")
	h.DisplayName = "Guest " .. i
	for _, d in m:GetDescendants() do if d:IsA("BasePart") then parts += 1 d.CollisionGroup = "People" if d.Name:find("Torso") then d.Color = Color3.fromHSV(i / count, 0.5, 0.7) end end end
	m:PivotTo(CFrame.new(where + Vector3.new(random:NextNumber(-22, 22), 4, random:NextNumber(-22, 22))))
	m:AddTag("Puppet") m.Parent = workspace
	local walk = Instance.new("Animation") walk.AnimationId = "rbxassetid://507777826"
	local track = h:FindFirstChildOfClass("Animator"):LoadAnimation(walk) track.Looped = true track:Play()
	task.spawn(function()
		while m.Parent do h:MoveTo(where + Vector3.new(random:NextNumber(-22, 22), 0, random:NextNumber(-22, 22))) task.wait(random:NextNumber(1, 4)) end
	end)
end
return count .. " people, " .. parts .. " parts"
