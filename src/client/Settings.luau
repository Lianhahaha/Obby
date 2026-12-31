--!strict
-- The player's own choices (Options.luau). They work at once here, and the server keeps them for the next visit.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Options = require(ReplicatedStorage:WaitForChild("Shared").Options)

local Settings = {}
local player = Players.LocalPlayer

function Settings.get(id: string): string
	local value = player:GetAttribute("Set_" .. id)
	return if Options.fits(id, value) then value :: string else (Options.find(id) :: Options.Option).start
end

function Settings.set(id: string, value: string)
	if Settings.get(id) ~= value then
		player:SetAttribute("Set_" .. id, value)
		local remote = ReplicatedStorage:FindFirstChild("Option") :: RemoteEvent?
		if remote then
			remote:FireServer(id, value)
		end
	end
end

-- Calls back now and at every change.
function Settings.watch(id: string, back: (string) -> ())
	player:GetAttributeChangedSignal("Set_" .. id):Connect(function()
		back(Settings.get(id))
	end)
	back(Settings.get(id))
end

-- Every sound belongs to one of two groups, and the menu turns the groups down.
local groups: { [string]: SoundGroup } = {}
for _, id in { "music", "sounds" } do
	local g = Instance.new("SoundGroup")
	g.Name = id
	g.Parent = SoundService
	groups[id] = g
end
function Settings.sound(s: Sound, id: string?)
	s.SoundGroup = groups[id or "sounds"]
end

function Settings.run()
	for id, g in groups do
		Settings.watch(id, function(value)
			g.Volume = if value == "off" then 0 elseif value == "soft" then 0.4 else 1
		end)
	end
	local function add(item: Instance)
		if item:IsA("Sound") and not item.SoundGroup then
			Settings.sound(item)
		end
	end
	for _, place in { workspace, SoundService } :: { Instance } do
		place.DescendantAdded:Connect(add)
		for _, item in place:GetDescendants() do
			add(item)
		end
	end
end

return Settings
