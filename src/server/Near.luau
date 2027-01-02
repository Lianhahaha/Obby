--!strict
-- Streaming: a device only holds what lies round its player. This file says what must come in one piece, what is always
-- there, and asks for a place before somebody is carried to it.
local CollectionService = game:GetService("CollectionService")
local Build = require(script.Parent.Build)

local Models = game:GetService("ServerStorage"):WaitForChild("Nature")

local Near = {}

function Near.ask(player: Player, at: Vector3)
	task.spawn(pcall, player.RequestStreamAroundAsync, player, at, 6)
end

-- Scripts on the player's side take these models apart, so half of one is no use to them.
local WHOLE = { "Sway", "Plant", "Bridge", "LightStone", "Lantern", "HeartDoor", "Keeper", "Four", "Acorn" }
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

-- The same land again, a little lower, always there: where the real one has not arrived yet, this is the horizon. Round it
-- lie the far hills, soft and low, until the haze takes them. Smooth meshes, made from Land.height by dev/far/make.py;
-- whoever changes the land has to run that again (tests/courses.luau looks after it).
local COLOR = Color3.fromRGB(96, 112, 62)
function Near.far(parent: Instance)
	local m = Build.group(parent, "Far")
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	for _, item in (Models:FindFirstChild("FarLand") :: Model):GetChildren() do
		local p = item:Clone() :: MeshPart
		p.CFrame = CFrame.new(p:GetAttribute("At") :: Vector3)
		p.Color, p.Material = COLOR, Enum.Material.Grass
		p.Anchored, p.CastShadow, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false, false
		p.Parent = m
	end
end

return Near
