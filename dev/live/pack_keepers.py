"""Turns the generated shopkeepers standing in the open place (GenBear, GenFox, GenOwl) into assets/Keepers.rbxm."""
import base64
from live import run, ROOT
size = int(run('''
local store = game:GetService("ServerStorage")
local old = store:FindFirstChild("Keepers") if old then old:Destroy() end
local pack = Instance.new("Folder") pack.Name = "Keepers"
local NAMES = { ["body with legs_geom"] = "Body", ["head_geom"] = "Head", ["left arm_geom"] = "LeftArm", ["right arm_geom"] = "RightArm" }
for name, tall in { Bear = 7.6, Fox = 6.8, Owl = 5.3 } do
	local from = workspace["Gen" .. name]
	local low, high, mid = 1e9, -1e9, Vector3.zero
	for _, d in from:GetDescendants() do if d:IsA("MeshPart") then low = math.min(low, d.Position.Y - d.Size.Y / 2) high = math.max(high, d.Position.Y + d.Size.Y / 2) if d.Name:find("^body") then mid = d.Position end end end
	local k = tall / (high - low)
	local m = Instance.new("Model") m.Name = name
	for _, d in from:GetDescendants() do if d:IsA("MeshPart") then
		local p = d:Clone() p:ClearAllChildren() p.Name = NAMES[d.Name] p.Size = d.Size * k
		p.CFrame = CFrame.new((d.Position.X - mid.X) * k, (d.Position.Y - low) * k, (d.Position.Z - mid.Z) * k)
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
		p.CollisionFidelity = Enum.CollisionFidelity.Box
		local s = Instance.new("SurfaceAppearance") s.ColorMap = d.TextureID s.RoughnessMap = "rbxassetid://5022686366" s.Color = name == "Owl" and Color3.new(0.6, 0.56, 0.56) or Color3.new(0.7, 0.62, 0.57) s.Parent = p
		-- Where it turns: a neck, or a shoulder.
		if p.Name ~= "Body" then p:SetAttribute("Joint", p.Position + Vector3.new(0, p.Size.Y * (p.Name == "Head" and -0.42 or 0.4), 0)) end
		p.Parent = m
	end end
	m.WorldPivot = CFrame.new() m.Parent = pack
end
pack.Parent = store
_G.Pack = buffer.tostring(game:GetService("EncodingService"):Base64Encode(game:GetService("SerializationService"):SerializeInstancesAsync({ pack })))
return #_G.Pack''').strip())
data = base64.b64decode("".join(run(f"return string.sub(_G.Pack, {i + 1}, {i + 90000})").strip() for i in range(0, size, 90000)), validate=True)
assert data.startswith(b"<roblox!")
(ROOT / "assets/Keepers.rbxm").write_bytes(data)
print("saved", len(data))
