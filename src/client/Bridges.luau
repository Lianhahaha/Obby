--!strict
--!native
-- Rope bridges with weight. Each one is a string of masses: feet press it down, the dip runs along it as a wave,
-- walking makes it roll, and the wind pushes it to the side. Only bridges near you are worked out.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Bridges = {}
local NODES = 14

type Bridge = {
	a: Vector3, b: Vector3, along: Vector3, across: Vector3, long: number, sag: number, middle: Vector3, still: boolean,
	parts: { BasePart }, rest: { CFrame }, at: { number },
	dip: { number }, fast: { number }, roll: { number }, turn: { number }, side: number, drift: number,
}
local all: { [Instance]: Bridge } = {}

local function add(item: Instance)
	local a, b = item:GetAttribute("A") :: Vector3, item:GetAttribute("B") :: Vector3
	local flat = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	local bridge: Bridge = {
		a = a, b = b, along = flat.Unit, across = flat.Unit:Cross(Vector3.yAxis), long = flat.Magnitude, sag = item:GetAttribute("Sag") :: number, middle = a:Lerp(b, 0.5), still = true,
		parts = {}, rest = {}, at = {}, dip = table.create(NODES + 1, 0), fast = table.create(NODES + 1, 0), roll = table.create(NODES + 1, 0), turn = table.create(NODES + 1, 0), side = 0, drift = 0,
	}
	for _, p in item:GetChildren() do
		local t = p:GetAttribute("T") :: number?
		if p:IsA("BasePart") and t then
			table.insert(bridge.parts, p)
			table.insert(bridge.rest, p.CFrame)
			table.insert(bridge.at, t)
		end
	end
	all[item] = bridge
end

local press: { number } = table.create(NODES + 1, 0)
local lean: { number } = table.create(NODES + 1, 0)

local function step(bridge: Bridge, dt: number, now: number)
	table.clear(press)
	table.clear(lean)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local human = character and character:FindFirstChildOfClass("Humanoid")
		if root and human then
			local from = root.Position - bridge.a
			local far = from:Dot(bridge.along)
			local off = from:Dot(bridge.across)
			local t = far / bridge.long
			if t > 0 and t < 1 and math.abs(off) < 3 then
				local feet = root.Position.Y - root.Size.Y / 2 - human.HipHeight
				local level = bridge.a.Y + (bridge.b.Y - bridge.a.Y) * t - 4 * bridge.sag * t * (1 - t)
				if math.abs(feet - level) < 2.6 and human.FloorMaterial ~= Enum.Material.Air then
					local speed = root.AssemblyLinearVelocity
					local walk = math.min(1, Vector3.new(speed.X, 0, speed.Z).Magnitude / 16)
					-- Every footfall lands a little harder.
					local weight = 1 + walk * 0.55 * math.max(0, math.sin(now * 11))
					local n = t * NODES
					local i = math.floor(n)
					local part = n - i
					for k, share in { 1 - part, part } do
						local j = i + k
						press[j] = (press[j] or 0) + weight * share
						lean[j] = (lean[j] or 0) + (off * 0.05 + walk * 0.035 * math.sin(now * 5.5)) * share
					end
				end
			end
		end
	end
	local wind = math.noise(now * 0.31, bridge.middle.X / 40, bridge.middle.Z / 40)
	bridge.drift += ((wind * 0.7 - bridge.side) * 3.4 - bridge.drift * 0.7) * dt
	bridge.side += bridge.drift * dt
	local dip, fast, roll, turn = bridge.dip, bridge.fast, bridge.roll, bridge.turn
	for i = 2, NODES do
		local pull = (dip[i - 1] - 2 * dip[i] + dip[i + 1]) * 150
		fast[i] += (pull - dip[i] * 9 - (press[i] or 0) * 62 - fast[i] * 2.6) * dt
		local twist = (roll[i - 1] - 2 * roll[i] + roll[i + 1]) * 110
		turn[i] += (twist - roll[i] * 14 + (lean[i] or 0) * 60 + math.noise(now * 0.6, i / 5, bridge.long) * 0.35 - turn[i] * 2.4) * dt
	end
	for i = 2, NODES do
		dip[i] = math.clamp(dip[i] + fast[i] * dt, -2.6, 1.2)
		roll[i] = math.clamp(roll[i] + turn[i] * dt, -0.22, 0.22)
	end
end

local parts: { BasePart } = {}
local frames: { CFrame } = {}
local function pose(bridge: Bridge)
	for k, part in bridge.parts do
		local t = bridge.at[k]
		local n = t * NODES
		local i = math.min(math.floor(n) + 1, NODES)
		local f = n - (i - 1)
		local down = bridge.dip[i] + (bridge.dip[i + 1] - bridge.dip[i]) * f
		local roll = bridge.roll[i] + (bridge.roll[i + 1] - bridge.roll[i]) * f
		local hump = 4 * t * (1 - t)
		local at = bridge.a:Lerp(bridge.b, t) - Vector3.new(0, hump * bridge.sag, 0)
		table.insert(parts, part)
		table.insert(frames, CFrame.new(at + Vector3.new(0, down, 0) + bridge.across * bridge.side * hump) * CFrame.fromAxisAngle(bridge.along, roll) * CFrame.new(-at) * bridge.rest[k])
	end
end

function Bridges.run()
	for _, item in CollectionService:GetTagged("Bridge") do
		add(item)
	end
	CollectionService:GetInstanceAddedSignal("Bridge"):Connect(function(item)
		task.defer(add, item)
	end)
	CollectionService:GetInstanceRemovedSignal("Bridge"):Connect(function(item)
		all[item] = nil
	end)
	-- Before the physics of the frame, so feet stand on the boards where they are now.
	RunService.PreSimulation:Connect(function(dt)
		local eye = workspace.CurrentCamera.CFrame.Position
		local now = workspace:GetServerTimeNow() % 7200
		table.clear(parts)
		table.clear(frames)
		for _, bridge in all do
			if (bridge.middle - eye).Magnitude < 130 then
				local left = math.min(dt, 0.1)
				while left > 0 do
					local h = math.min(left, 1 / 90)
					left -= h
					step(bridge, h, now)
				end
				pose(bridge)
			end
		end
		if #parts > 0 then
			workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
end

return Bridges
