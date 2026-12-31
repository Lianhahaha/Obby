--!strict
-- Small helpers every builder uses.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Land = require(ReplicatedStorage:WaitForChild("Shared").Land)

local Build = {}

Build.Wood = Color3.fromRGB(108, 78, 56)
Build.Bark = Color3.fromRGB(74, 60, 54)
Build.Iron = Color3.fromRGB(46, 44, 48)
Build.Stone = Color3.fromRGB(118, 114, 116)
Build.Warm = Color3.fromRGB(255, 186, 104)
Build.Flame = Color3.fromRGB(255, 138, 60) -- what glows. Neon washes out toward yellow, so it starts redder than its light
Build.Gold, Build.Blue = Color3.fromRGB(255, 176, 74), Color3.fromRGB(96, 150, 255)

function Build.group(parent: Instance, name: string): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

function Build.part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Parent = parent
	return p
end

-- A round post between two points.
function Build.rod(parent: Instance, name: string, a: Vector3, b: Vector3, width: number, color: Color3, material: Enum.Material): Part
	local up = if math.abs((b - a).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
	local cf = CFrame.lookAt(a:Lerp(b, 0.5), b, up) * CFrame.Angles(0, math.rad(90), 0)
	local p = Build.part(parent, name, Vector3.new((b - a).Magnitude, width, width), cf, color, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

function Build.ball(parent: Instance, name: string, at: Vector3, width: number, color: Color3, material: Enum.Material): Part
	local p = Build.part(parent, name, Vector3.one * width, CFrame.new(at), color, material)
	p.Shape = Enum.PartType.Ball
	return p
end

-- A stretched ball, for bodies and leaves.
function Build.egg(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material): Part
	local p = Build.part(parent, name, size, cf, color, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	p.CanCollide = false
	return p
end

-- A flat board with three corners, out of two wedges.
function Build.triangle(m: Instance, a: Vector3, b: Vector3, c: Vector3, thick: number, color: Color3, material: Enum.Material)
	local ab, ac, bc = b - a, c - a, c - b
	if ab:Dot(ab) > ac:Dot(ac) and ab:Dot(ab) > bc:Dot(bc) then
		a, c = c, a
	elseif ac:Dot(ac) > bc:Dot(bc) then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local high = math.abs(ab:Dot(up))
	for i, w in { { a:Lerp(b, 0.5), math.abs(ab:Dot(back)), 1 }, { a:Lerp(c, 0.5), math.abs(ac:Dot(back)), -1 } } :: { { any } } do
		local p = Instance.new("WedgePart")
		p.Name, p.Anchored = "Roof", true
		p.Size = Vector3.new(thick, high, w[2])
		p.CFrame = CFrame.fromMatrix(w[1], right * w[3], up, back * w[3])
		p.Color, p.Material = color, material
		p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
		p.Parent = m
	end
end

function Build.ground(x: number, z: number): Vector3
	return Vector3.new(x, Land.height(x, z), z)
end

function Build.glow(parent: Instance, range: number, brightness: number, color: Color3): PointLight
	local l = Instance.new("PointLight")
	l.Range = range
	l.Brightness = brightness
	l.Color = color
	l.Parent = parent
	return l
end

function Build.seat(parent: Instance, name: string, cf: CFrame, size: Vector3): Seat
	local s = Instance.new("Seat")
	s.Name = name
	s.Anchored = true
	s.Transparency = 1
	s.CanCollide = false
	s.Size = size
	s.CFrame = cf
	s.Parent = parent
	return s
end

-- Faces along the CFrame's look direction. Origin is on the ground under the middle.
function Build.bench(parent: Instance, cf: CFrame)
	local m = Build.group(parent, "Bench")
	for i = -1, 1 do
		Build.part(m, "Slat", Vector3.new(6, 0.22, 0.6), cf * CFrame.new(0, 1.7, i * 0.68), Build.Wood, Enum.Material.WoodPlanks)
	end
	for i = 0, 1 do
		Build.part(m, "Back", Vector3.new(6, 0.6, 0.2), cf * CFrame.new(0, 2.6 + i * 0.75, 1.2 + i * 0.12) * CFrame.Angles(math.rad(9), 0, 0), Build.Wood, Enum.Material.WoodPlanks)
	end
	for _, side in { -2.6, 2.6 } do
		Build.part(m, "Leg", Vector3.new(0.3, 1.7, 1.9), cf * CFrame.new(side, 0.8, 0), Build.Iron, Enum.Material.Metal)
		Build.part(m, "Arm", Vector3.new(0.3, 2.2, 0.3), cf * CFrame.new(side, 2.5, 1.3) * CFrame.Angles(math.rad(9), 0, 0), Build.Iron, Enum.Material.Metal)
	end
	Build.seat(m, "Sit", cf * CFrame.new(-1.4, 1.85, 0), Vector3.new(2, 0.2, 2))
	Build.seat(m, "Sit", cf * CFrame.new(1.4, 1.85, 0), Vector3.new(2, 0.2, 2))
end

-- A street lamp. Always warm.
function Build.lamp(parent: Instance, cf: CFrame, height: number, color: Color3, range: number, hanging: boolean?): Model
	local m = Build.group(parent, "Lamp")
	local at = cf.Position
	if hanging then
		Build.rod(m, "Hook", at + Vector3.new(0, height + 1.8, 0), at + Vector3.new(0, height + 2.5, 0), 0.14, Build.Iron, Enum.Material.Metal)
	else
		Build.rod(m, "Post", at - Vector3.new(0, 1.5, 0), at + Vector3.new(0, height, 0), 0.36, Build.Iron, Enum.Material.Metal)
		Build.rod(m, "Foot", at - Vector3.new(0, 0.5, 0), at + Vector3.new(0, 0.8, 0), 0.9, Build.Iron, Enum.Material.Metal)
	end
	Build.part(m, "Tray", Vector3.new(1.3, 0.18, 1.3), cf * CFrame.new(0, height, 0), Build.Iron, Enum.Material.Metal)
	Build.part(m, "Cap", Vector3.new(1.5, 0.22, 1.5), cf * CFrame.new(0, height + 1.75, 0), Build.Iron, Enum.Material.Metal)
	for _, x in { -0.52, 0.52 } do
		for _, z in { -0.52, 0.52 } do
			Build.part(m, "Rib", Vector3.new(0.1, 1.6, 0.1), cf * CFrame.new(x, height + 0.9, z), Build.Iron, Enum.Material.Metal)
		end
	end
	local flame = Build.part(m, "Flame", Vector3.new(0.26, 0.62, 0.26), cf * CFrame.new(0, height + 0.55, 0), if color == Build.Warm then Build.Flame else color, Enum.Material.Neon)
	flame.CanCollide = false
	flame.CastShadow = false
	local round = Instance.new("SpecialMesh")
	round.MeshType = Enum.MeshType.Sphere
	round.Parent = flame
	local pane = Build.part(m, "Pane", Vector3.new(0.96, 1.5, 0.96), cf * CFrame.new(0, height + 0.86, 0), color:Lerp(Color3.new(1, 0.5, 0.2), 0.3), Enum.Material.Neon)
	pane.Transparency = 0.62
	pane.CanCollide, pane.CastShadow = false, false
	Build.glow(flame, range * 0.8, 0.55, color)
	return m
end

-- Words on a board, readable from both sides.
function Build.sign(parent: Instance, cf: CFrame, size: Vector3, words: string, small: string)
	local board = Build.part(parent, "Board", size, cf, Build.Wood, Enum.Material.WoodPlanks)
	for _, side in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local face = Instance.new("SurfaceGui")
		face.Face = side
		face.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		face.PixelsPerStud = 44
		face.LightInfluence = 0.25
		face.Parent = board
		for i, text in { words, small } do
			local l = Instance.new("TextLabel")
			l.BackgroundTransparency = 1
			l.Position = UDim2.fromScale(0.04, if i == 1 then 0.08 else 0.56)
			l.Size = UDim2.fromScale(0.92, if i == 1 then 0.48 else 0.36)
			l.FontFace = Font.new("rbxasset://fonts/families/Merriweather.json", if i == 1 then Enum.FontWeight.Bold else Enum.FontWeight.Regular)
			l.TextSize = if i == 1 then 46 else 23
			l.TextWrapped = true
			l.TextColor3 = Color3.fromRGB(255, 236, 206)
			l.Text = text
			l.Parent = face
		end
	end
end

return Build
