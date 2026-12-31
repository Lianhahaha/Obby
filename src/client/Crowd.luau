--!strict
-- Everybody who is here, looked up once a frame for all scripts, and drawn with less detail the further off they are. A full
-- square of people costs little more than an empty one.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Ease = require(script.Parent.Ease)

export type Person = { who: any, character: Model, root: BasePart, human: Humanoid, at: Vector3, v: Vector3, feet: number, stands: boolean }
local Crowd = { List = {} :: { Person } }
local me = Players.LocalPlayer

local known: { [Model]: Person } = {}
local function meet(who: any, character: Model?, list: { Person })
	if not character then
		return
	end
	local p = known[character]
	if not p or not p.root.Parent then
		local root, human = character:FindFirstChild("HumanoidRootPart") :: BasePart?, character:FindFirstChildOfClass("Humanoid")
		if not root or not human then
			return
		end
		p = { who = who, character = character, root = root, human = human, at = Vector3.zero, v = Vector3.zero, feet = 0, stands = false }
		known[character] = p
	end
	p.at, p.v = p.root.Position, p.root.AssemblyLinearVelocity
	p.feet = p.at.Y - p.root.Size.Y / 2 - p.human.HipHeight -- avatars differ in height
	p.stands = p.human.FloorMaterial ~= Enum.Material.Air
	table.insert(list, p)
end

local function gather()
	table.clear(Crowd.List)
	for _, player in Players:GetPlayers() do
		meet(player, player.Character, Crowd.List)
	end
	for _, puppet in CollectionService:GetTagged("Puppet") do -- the test for a full server (dev/bot/Crowd.luau)
		meet(puppet, puppet :: Model, Crowd.List)
	end
end

-- Those near you are whole. Further away nobody sees a belt or a shadow, only the body, the clothes and the hair.
type Look = { shadow: boolean, small: boolean }
local looks: { [Model]: Look } = {}
local BIG = { [Enum.AccessoryType.Hair] = true, [Enum.AccessoryType.Hat] = true, [Enum.AccessoryType.Jacket] = true, [Enum.AccessoryType.DressSkirt] = true, [Enum.AccessoryType.Unknown] = true }
local function dress(character: Model, shadow: boolean, small: boolean)
	looks[character] = { shadow = shadow, small = small }
	for _, item in character:GetDescendants() do
		if item:IsA("BasePart") then
			item.CastShadow = shadow
			local holder = item.Parent
			if holder and holder:IsA("Accessory") and not BIG[holder.AccessoryType] then
				item.LocalTransparencyModifier = if small then 0 else 1
			end
		elseif item:IsA("ParticleEmitter") or item:IsA("Trail") then
			item.Enabled = small
		end
	end
end
local function care()
	local eye = (workspace.CurrentCamera :: Camera).CFrame.Position
	local order = table.clone(Crowd.List)
	table.sort(order, function(a: Person, b: Person)
		return (a.at - eye).Magnitude < (b.at - eye).Magnitude
	end)
	local most, far = Ease.Now.crowd, Ease.Now.faces
	local changed = 0
	for i, p in order do
		if p.who == me then
			continue
		end
		local d = (p.at - eye).Magnitude
		local before = looks[p.character]
		-- Who is whole already keeps it a little longer, so nobody flickers between two looks.
		local slack = if before and before.small then 1.2 else 1
		local small = i <= most * slack and d < far * slack
		local shadow = small and Ease.Level > 1 and i <= most * 0.6 * slack
		if (not before or before.small ~= small or before.shadow ~= shadow) and changed < 4 then
			changed += 1
			dress(p.character, shadow, small)
		end
	end
	for character in known do
		if not character.Parent then
			known[character], looks[character] = nil, nil
		end
	end
end

function Crowd.run()
	gather()
	RunService.PreSimulation:Connect(gather)
	task.spawn(function()
		while true do
			task.wait(0.25)
			care()
		end
	end)
	-- What somebody puts on or picks up later has to follow the same rule.
	local function watch(player: Player)
		local function fresh(character: Model)
			character.ChildAdded:Connect(function()
				looks[character] = nil
			end)
		end
		player.CharacterAdded:Connect(fresh)
		if player.Character then
			fresh(player.Character)
		end
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		if player ~= me then
			watch(player)
		end
	end
end

return Crowd
