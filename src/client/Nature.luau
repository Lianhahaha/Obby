--!strict
--!native
-- Lanterns on cords swing in the wind, each like a pendulum. Everything that grows stands still: trees, leaves and flowers
-- never move, so the engine draws them once and keeps them.
-- Runs on each player's own machine, only round the camera, so it costs the server nothing.
local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local Ease = require(script.Parent.Ease)
local Wind = require(script.Parent.Wind)

local Nature = {}
local WIND = Wind.Way

type Lamp = { at: Vector3, parts: { BasePart }, from: { CFrame }, stiff: number, drag: number, lx: number, lz: number, vx: number, vz: number, last: number }
local lamps: { [Instance]: Lamp } = {}
local near: { Lamp } = {}

local function add(item: Instance)
	local model = item :: Model
	if not model:IsDescendantOf(workspace) then
		return
	end
	local at = model:GetPivot().Position
	local beat = math.sqrt(34 / ((model:GetAttribute("Tall") or 6) :: number)) -- a long cord swings slowly
	local lamp: Lamp = { at = at, parts = {}, from = {}, stiff = beat * beat, drag = beat * 0.16, lx = 0, lz = 0, vx = 0, vz = 0, last = 0 }
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") then
			table.insert(lamp.parts, p)
			table.insert(lamp.from, CFrame.new(-at) * p.CFrame)
		end
	end
	lamps[model] = lamp
end

function Nature.run()
	CollectionService:GetInstanceAddedSignal("Sway"):Connect(function(item)
		task.defer(add, item)
	end)
	CollectionService:GetInstanceRemovedSignal("Sway"):Connect(function(item)
		lamps[item] = nil
	end)
	for _, item in CollectionService:GetTagged("Sway") do
		add(item)
	end

	local parts: { BasePart }, frames: { CFrame } = {}, {}
	local looked, turn = 0, 0
	RunService.PreRender:Connect(function()
		debug.profilebegin("Nature")
		local begun = os.clock()
		local camera = workspace.CurrentCamera.CFrame
		if begun - looked > 0.3 then
			looked = begun
			table.clear(near)
			for _, l in lamps do
				local d = l.at - camera.Position
				if d.Magnitude < 90 and (d.Magnitude < 12 or d:Dot(camera.LookVector) > 0) then
					table.insert(near, l)
				end
			end
		end
		table.clear(parts)
		table.clear(frames)
		if not GuiService.ReducedMotionEnabled and #near > 0 then -- "Reduce motion" in the Roblox menu
			local now = Wind.now() -- the same gust reaches everybody
			for _ = 1, #near do
				if #parts >= Ease.Now.sway then
					break -- the others are served in the next frame
				end
				turn = turn % #near + 1
				local l = near[turn]
				local along, across = l.at.X * WIND.X + l.at.Z * WIND.Z, l.at.Z * WIND.X - l.at.X * WIND.Z
				local wind = (0.42 + math.noise(along / 46 - now * 0.34, across / 70, 4.2) * 0.95 + Wind.Here * 1.5) * 0.12
				local tx, tz = WIND.X * wind, WIND.Z * wind
				local left = math.clamp(now - l.last, 0, 0.25)
				l.last = now
				while left > 0 do
					local h = math.min(left, 1 / 40)
					left -= h
					l.vx += ((tx - l.lx) * l.stiff - l.vx * l.drag) * h
					l.vz += ((tz - l.lz) * l.stiff - l.vz * l.drag) * h
					l.lx += l.vx * h
					l.lz += l.vz * h
				end
				local top = CFrame.new(l.at) * CFrame.Angles(-l.lz, 0, l.lx)
				for i, p in l.parts do
					table.insert(parts, p)
					table.insert(frames, top * l.from[i])
				end
			end
			workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end
		workspace:SetAttribute("NatureMs", (os.clock() - begun) * 1000)
		debug.profileend()
	end)
end

return Nature
