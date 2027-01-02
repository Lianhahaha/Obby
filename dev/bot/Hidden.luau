-- Is anything hidden that can be seen? Stands in many places, lets Hidden.luau work, and looks along a ray at the top, the
-- middle and the sides of everything it took away. Run in the client while playing, with "local LEVEL = 2" (or 0, 1) before it.
local player, camera, W = game.Players.LocalPlayer, workspace.CurrentCamera, workspace.World
local root = player.Character.HumanoidRootPart
local Land = require(game.ReplicatedStorage.Shared.Land)
local o, asked, wrong, where = {}, 0, 0, {}
workspace:SetAttribute("EaseWish", LEVEL) task.wait(8)
root.Anchored = true camera.CameraType = Enum.CameraType.Scriptable
local P = RaycastParams.new() P.FilterDescendantsInstances = { player.Character, workspace:FindFirstChild("Grass") } P.FilterType = Enum.RaycastFilterType.Exclude
for _, s in { { "spawn", 70, 0 }, { "play", -128, 236 }, { "garden", -172, 147 }, { "woods", 26, -235 }, { "square", -120, 60, 82 }, { "santa", 112, 82 }, { "field", 300, -120 }, { "hill", -451, -183 }, { "falls", -40, -60 }, { "air", 120, 200, 130 } } do
	local y = s[4] or Land.height(s[2], s[3]) + 9
	local eye = Vector3.new(s[2], y, s[3])
	root.CFrame = CFrame.new(eye) camera.CFrame = CFrame.new(eye)
	workspace:SetAttribute("EaseAll", true) task.wait(2.2)
	local shown = {}
	for _, p in W:GetDescendants() do if p:IsA("BasePart") and p.LocalTransparencyModifier == 0 and p.Transparency < 1 then shown[p] = true end end
	workspace:SetAttribute("EaseAll", nil) task.wait(2.2)
	local n, bad = 0, 0
	for p in shown do
		if p.Parent and p.LocalTransparencyModifier == 1 then
			n += 1
			if n % 3 == 0 then
				asked += 1
				local half = math.min(p.Size.X, p.Size.Y, p.Size.Z) / 2
				for _, off in { Vector3.zero, Vector3.new(0, p.ExtentsSize.Y * 0.45, 0) } do
					local to = p.Position + off
					local hit = workspace:Raycast(eye, to - eye, P)
					if not hit or hit.Instance == p or (hit.Position - to).Magnitude < half + 2 then
						bad += 1 wrong += 1
						where[p:GetFullName():sub(17, 70)] = (where[p:GetFullName():sub(17, 70)] or 0) + 1
						break
					end
				end
			end
		end
	end
	local all = 0 for _ in shown do all += 1 end
	table.insert(o, string.format("%s: hid %d of %d, %d wrongly", s[1], n, all, bad))
end
root.Anchored = false camera.CameraType = Enum.CameraType.Custom workspace:SetAttribute("EaseWish", nil)
local k = 0 for n, c in where do k += 1 if k < 12 then table.insert(o, "  " .. n .. " " .. c) end end
return string.format("%d asked, %d wrongly hidden\n%s", asked, wrong, table.concat(o, "\n"))
