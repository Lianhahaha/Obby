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

-- A flat field under the real one. Where the land has not arrived yet, this is what you see at the horizon.
function Near.far(parent: Instance)
	local m = Build.group(parent, "Far")
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local color = Color3.fromRGB(80, 112, 84)
	local function slab(x: number, z: number, wx: number, wz: number, top: number)
		local p = Build.part(m, "Field", Vector3.new(wx, 1, wz), CFrame.new(x, top - 0.5, z), color, Enum.Material.Grass)
		p.CastShadow, p.CanQuery, p.CanTouch = false, false, false
	end
	local tile, half = 100, Config.HalfSize
	for x = -half, half - tile, tile do
		for z = -half, half - tile, tile do
			local low = math.huge
			for i = 0, 10 do
				for k = 0, 10 do
					low = math.min(low, Land.height(x + i * tile / 10, z + k * tile / 10))
				end
			end
			if low > 4.4 then -- not where there is water
				slab(x + tile / 2, z + tile / 2, tile, tile, low - 1.6)
			end
		end
	end
	for i = -1, 1 do
		for k = -1, 1 do
			if i ~= 0 or k ~= 0 then
				slab(i * half * 2, k * half * 2, half * 2, half * 2, Land.Level - 1)
			end
		end
	end
end

return Near
