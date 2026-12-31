--!strict
-- Butterflies. Each one sits on a flower near the player, opens and shuts its wings, then flutters to the next.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Wings = {}

local Ease = require(script.Parent.Ease)
local Settings = require(script.Parent.Settings)
local COUNT, NEAR = 14, 70
local COLORS = {
	{ Color3.fromRGB(232, 128, 44), Color3.fromRGB(56, 34, 24) }, { Color3.fromRGB(246, 226, 160), Color3.fromRGB(150, 120, 60) },
	{ Color3.fromRGB(104, 140, 226), Color3.fromRGB(34, 40, 84) }, { Color3.fromRGB(240, 236, 230), Color3.fromRGB(120, 110, 104) },
}
type Fly = { parts: { BasePart }, at: Vector3, from: Vector3, to: Vector3, face: number, start: number, long: number, rest: number, seed: number, seat: boolean }

local function piece(size: Vector3, color: Color3): BasePart
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color, p.Material = "Wing", size, color, Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	local round = Instance.new("SpecialMesh")
	round.MeshType = Enum.MeshType.Sphere
	round.Parent = p
	return p
end

function Wings.run()
	local world = workspace:WaitForChild("World", 30)
	local garden = world and world:WaitForChild("Garden", 30)
	local flowers = garden and garden:WaitForChild("Flowers", 30)
	if not flowers then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "Butterflies"
	folder.Parent = workspace
	-- The tops of all flowers that are here now.
	local tops: { [Instance]: Vector3 } = {}
	local function top(f: Instance)
		tops[f] = (f :: Model):GetPivot().Position + Vector3.new(0, ((f:GetAttribute("Tall") :: number?) or 2) * 0.94, 0)
	end
	flowers.ChildAdded:Connect(function(f)
		task.defer(top, f)
	end)
	flowers.ChildRemoved:Connect(function(f)
		tops[f] = nil
	end)
	for _, f in flowers:GetChildren() do
		top(f)
	end
	Ease.each("Perch", top, function(f) -- and those in the forest (Nooks.luau)
		tops[f] = nil
	end)
	local near: { Vector3 } = {}
	local random = Random.new()
	local flies: { Fly } = {}
	for i = 1, COUNT do
		local c = COLORS[i % #COLORS + 1]
		local parts = { piece(Vector3.new(0.1, 0.1, 0.5), c[2]) }
		for _ = 1, 2 do
			table.insert(parts, piece(Vector3.new(0.52, 0.06, 0.44), c[1])) -- fore wing, hind wing, and the dark edge under them
			table.insert(parts, piece(Vector3.new(0.38, 0.055, 0.35), c[1]:Lerp(c[2], 0.35)))
			table.insert(parts, piece(Vector3.new(0.6, 0.02, 0.5), c[2]))
		end
		for _, p in parts do
			p.Parent = folder
		end
		flies[i] = { parts = parts, at = Vector3.new(0, -500, 0), from = Vector3.zero, to = Vector3.zero, face = 0, start = 0, long = 0, rest = 0, seed = random:NextNumber(0, 99), seat = true }
	end

	task.spawn(function()
		while true do
			local eye = (workspace.CurrentCamera :: Camera).Focus.Position
			local list = {}
			for _, p in tops do
				if (p - eye).Magnitude < NEAR then
					list[#list + 1] = p
				end
			end
			near = list
			task.wait(1.5)
		end
	end)

	local most = 0
	local function count()
		most = if Settings.get("wings") == "off" then 0 else Ease.Now.wings
	end
	Settings.watch("wings", count)
	Ease.Changed.Event:Connect(count)
	local moved, frames = {} :: { BasePart }, {} :: { CFrame }
	RunService.RenderStepped:Connect(function()
		if Ease.Indoors then
			return
		end
		local now = os.clock()
		local eye = (workspace.CurrentCamera :: Camera).Focus.Position
		local root = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		table.clear(moved)
		table.clear(frames)
		for i, f in flies do
			if i > most then
				if f.at.Y > -400 then
					f.at = Vector3.new(0, -500, 0)
					for _, p in f.parts do
						moved[#moved + 1], frames[#frames + 1] = p, CFrame.new(f.at)
					end
				end
				continue
			end
			local lost = (f.at - eye).Magnitude > NEAR + 40
			if lost and #near == 0 then
				continue
			end
			if lost then
				f.at = near[random:NextInteger(1, #near)]
				f.seat, f.rest = true, now + random:NextNumber(0.5, 5)
			elseif f.seat and #near > 0 and (now > f.rest or root and (root.Position - f.at).Magnitude < 6) then
				-- Off to a flower that is not too far away.
				local best = near[random:NextInteger(1, #near)]
				for _ = 1, 8 do
					local other = near[random:NextInteger(1, #near)]
					if math.abs((other - f.at).Magnitude - 14) < math.abs((best - f.at).Magnitude - 14) then
						best = other
					end
				end
				f.from, f.to, f.start, f.seat = f.at, best, now, false
				f.long = math.max(0.8, (best - f.at).Magnitude / 7)
			end
			local open_: number
			if f.seat then
				open_ = 0.75 + math.sin(now * 1.7 + f.seed) * 0.62 -- slowly, in the sun
			else
				local t = math.min((now - f.start) / f.long, 1)
				local arc = math.sin(t * math.pi)
				local wild = arc * 1.3
				local was = f.at
				f.at = f.from:Lerp(f.to, t * t * (3 - 2 * t)) + Vector3.new(math.noise(now * 1.6, f.seed) * wild * 2, arc * 3 + math.noise(now * 2.6, f.seed, 5) * wild, math.noise(now * 1.6, f.seed, 9) * wild * 2)
				local go = f.at - was
				if math.abs(go.X) + math.abs(go.Z) > 0.002 then
					f.face = math.atan2(-go.X, -go.Z)
				end
				open_ = 0.35 + math.sin(now * 46 + f.seed) * 0.95
				if t >= 1 then
					f.seat, f.rest = true, now + random:NextNumber(2, 8)
				end
			end
			local body = CFrame.new(f.at) * CFrame.fromEulerAnglesYXZ(0.2, f.face, 0)
			moved[#moved + 1], frames[#frames + 1] = f.parts[1], body
			for s = 1, 2 do
				local way = if s == 1 then 1 else -1
				local hinge = body * CFrame.Angles(0, 0, way * open_)
				local first = 2 + (s - 1) * 3
				moved[#moved + 1], frames[#frames + 1] = f.parts[first], hinge * CFrame.new(way * 0.27, 0, -0.14) * CFrame.Angles(0, way * 0.5, 0)
				moved[#moved + 1], frames[#frames + 1] = f.parts[first + 1], hinge * CFrame.new(way * 0.2, 0, 0.18) * CFrame.Angles(0, -way * 0.5, 0)
				moved[#moved + 1], frames[#frames + 1] = f.parts[first + 2], hinge * CFrame.new(way * 0.29, 0, -0.14) * CFrame.Angles(0, way * 0.5, 0)
			end
		end
		workspace:BulkMoveTo(moved, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

return Wings
