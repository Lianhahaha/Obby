--!strict
-- The main mechanic: gold stones are real while you look toward the glow in the west, blue ones while you look away.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Config)

local Look = { Toward = true, Changed = Instance.new("BindableEvent") }

local FADE = TweenInfo.new(0.22, Enum.EasingStyle.Sine)
local stones: { [Model]: boolean } = {} -- the state each stone is currently shown in

local function real(kind: string): boolean
	return (kind == "sun") == Look.Toward
end

local function show(model: Model)
	local on = real(model:GetAttribute("Kind") :: string)
	if stones[model] == on then
		return
	end
	stones[model] = on
	local slab, glow = model:FindFirstChild("Slab") :: BasePart?, model:FindFirstChild("Glow") :: BasePart?
	if not slab or not glow then
		return
	end
	TweenService:Create(slab, FADE, { Transparency = if on then 0 else 0.86 }):Play()
	TweenService:Create(glow, FADE, { Transparency = if on then 0 else 0.8 }):Play()
	slab.CastShadow = on
	if on then
		slab.CanCollide = true
	else
		task.delay(Config.LetGoDelay, function()
			if stones[model] == false then
				slab.CanCollide = false
			end
		end)
	end
end

local function showAll()
	for _, model in CollectionService:GetTagged("LightStone") do
		show(model :: Model)
	end
end

function Look.run()
	RunService.RenderStepped:Connect(function()
		local flat = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
		if flat.Magnitude < 0.01 then
			return -- looking straight up or down keeps the last answer
		end
		local toward = -flat.Unit.X -- the glow is toward -X
		local now = if toward > Config.LookSwitch then true elseif toward < -Config.LookSwitch then false else Look.Toward
		if now ~= Look.Toward then
			Look.Toward = now
			showAll()
			Look.Changed:Fire()
		end
	end)
	CollectionService:GetInstanceAddedSignal("LightStone"):Connect(function(model)
		task.defer(show, model :: Model)
	end)
	CollectionService:GetInstanceRemovedSignal("LightStone"):Connect(function(model)
		stones[model :: Model] = nil
	end)
	showAll()
end

return Look
