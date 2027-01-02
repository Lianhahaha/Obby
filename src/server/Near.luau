--!strict
-- Streaming: a device only holds what lies round its player. This file says what must come in one piece, what is always
-- there, and asks for a place before somebody is carried to it.
local CollectionService = game:GetService("CollectionService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Config)
local Land = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Land)
local Build = require(script.Parent.Build)

local Near = {}

function Near.ask(player: Player, at: Vector3)
	task.spawn(pcall, player.RequestStreamAroundAsync, player, at, 6)
end

-- Scripts on the player's side take these models apart, so half of one is no use to them.
local WHOLE = { "Sway", "Bridge", "LightStone", "Lantern", "HeartDoor", "Keeper", "Four", "Acorn" }
function Near.whole(world: Instance)
	-- The great tree is seen from everywhere. Its wood and its crown never leave; what stands in its houses does.
	local tree = world:FindFirstChild("WorldTree", true)
	local wood = tree and tree:FindFirstChild("Wood")
	if wood and wood:IsA("Model") then
		wood.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	end
	for _, tag in WHOLE do
		for _, item in CollectionService:GetTagged(tag) do
			if item:IsA("Model") and item:IsDescendantOf(world) then
				item.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
			end
		end
	end
	for _, item in CollectionService:GetTagged("PortalHeart") do
		local gate = item.Parent
		if gate and gate:IsA("Model") and gate:IsDescendantOf(world) then
			gate.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		end
	end
end

-- The same land again, coarse and a little lower, always there. Where the real one has not arrived yet, this is the
-- horizon: the hills stand in it from the first moment.
function Near.far(parent: Instance)
	local m = Build.group(parent, "Far")
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local color = Color3.fromRGB(96, 112, 62)
	local half, tile = Config.HalfSize, 80
	local n = half * 2 // tile
	local high: { [number]: number } = {}
	local function key(i: number, k: number): number
		return i * 100 + k
	end
	for i = 0, n do
		for k = 0, n do
			high[key(i, k)] = Land.height(i * tile - half, k * tile - half) - 1.5
		end
	end
	-- Corners go down until nothing of this sticks out of the real land.
	for _ = 1, 5 do
		for i = 0, n - 1 do
			for k = 0, n - 1 do
				local a, b, c, d = high[key(i, k)], high[key(i + 1, k)], high[key(i, k + 1)], high[key(i + 1, k + 1)]
				local over = 0
				for u = 0, 8 do
					for v = 0, 8 do
						local s, t = u / 8, v / 8
						local flat = if s + t <= 1 then a + (b - a) * s + (c - a) * t else d + (c - d) * (1 - s) + (b - d) * (1 - t)
						over = math.max(over, flat + 1.2 - Land.height((i + s) * tile - half, (k + t) * tile - half))
					end
				end
				if over > 0 then
					for _, at in { key(i, k), key(i + 1, k), key(i, k + 1), key(i + 1, k + 1) } do
						high[at] -= over * 0.7
					end
				end
			end
		end
	end
	local function corner(i: number, k: number): Vector3
		return Vector3.new(i * tile - half, high[key(i, k)], k * tile - half)
	end
	for i = 0, n - 1 do
		for k = 0, n - 1 do
			local a, b, c, d = corner(i, k), corner(i + 1, k), corner(i, k + 1), corner(i + 1, k + 1)
			local tint = if math.min(a.Y, b.Y, c.Y, d.Y) > -8 then color else Color3.fromRGB(64, 78, 66) -- under water
			Build.triangle(m, a, b, c, 0.4, tint, Enum.Material.Grass)
			Build.triangle(m, d, c, b, 0.4, tint, Enum.Material.Grass)
		end
	end
	for i = -1, 1 do
		for k = -1, 1 do
			if i ~= 0 or k ~= 0 then
				Build.part(m, "Field", Vector3.new(half * 2, 1, half * 2), CFrame.new(i * half * 2, Land.Level - 1.5, k * half * 2), color, Enum.Material.Grass)
			end
		end
	end
	-- Beyond the land: three lines of hills, one behind the other in the haze. Each is one long slope with a crest that
	-- never repeats; nobody sees its back.
	for line, r in { { 1140, 1300, 30 }, { 1330, 1560, 58 }, { 1600, 1900, 96 } } do
		local steps = 108
		local foot: { Vector3 }, crest: { Vector3 } = {}, {}
		for i = 0, steps do
			local a = i % steps / steps * math.pi * 2
			local c, s = math.cos(a), math.sin(a)
			local rise = 0.42 + math.noise(c * 3.1, s * 3.1, line * 9.7) * 0.9 + math.noise(c * 8.3, s * 8.3, line * 5.3) * 0.38
			local out = r[2] + math.noise(c * 4, s * 4, line * 3.3) * 110
			foot[i] = Vector3.new(c * r[1], Land.Level - 4, s * r[1])
			crest[i] = Vector3.new(c * out, Land.Level + r[3] * math.clamp(rise, 0.06, 1.1), s * out)
		end
		for i = 0, steps - 1 do
			Build.triangle(m, foot[i], foot[i + 1], crest[i], 0.4, color, Enum.Material.Grass)
			Build.triangle(m, crest[i + 1], crest[i], foot[i + 1], 0.4, color, Enum.Material.Grass)
		end
	end
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.CastShadow, p.CanCollide, p.CanQuery, p.CanTouch = false, false, false, false
		end
	end
end

return Near
