--!strict
-- The old gates: arms of light that turn, runes that breathe, and the violet blink of going through.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Config)

local Ease = require(script.Parent.Ease)

local Gate = {}
type Spark = { part: BasePart, arm: number, out: number, wide: number, tall: number, middle: CFrame }

function Gate.run()
	local player = Players.LocalPlayer
	local gates: { [Instance]: { at: Vector3, parts: { BasePart }, sparks: { Spark } } } = {}
	Ease.each("PortalHeart", function(heart: BasePart)
		local gate = { at = (heart :: BasePart).Position, parts = {}, sparks = {} }
		for _, item in (heart.Parent :: Instance):GetChildren() do
			if item:HasTag("Swirl") then
				table.insert(gate.parts, item :: BasePart)
				table.insert(gate.sparks, {
					part = item :: BasePart, arm = item:GetAttribute("Arm") :: number, out = item:GetAttribute("Out") :: number,
					wide = item:GetAttribute("Wide") :: number, tall = item:GetAttribute("Tall") :: number, middle = item:GetAttribute("Middle") :: CFrame,
				})
			end
		end
		gates[heart] = gate
	end, function(heart)
		gates[heart] = nil
	end)
	local runes: { [Instance]: { part: BasePart, beat: number, at: Vector3, turn: number } } = {}
	local dealt = 0
	Ease.each("Rune", function(part: BasePart)
		dealt += 1
		runes[part] = { part = part, beat = part:GetAttribute("Beat") :: number, at = part.Position, turn = dealt % 8 }
	end, function(part)
		runes[part] = nil
	end)

	local tick_ = 0
	local places: { any } = {}
	RunService.RenderStepped:Connect(function()
		local eye = workspace.CurrentCamera.CFrame.Position
		local now = os.clock()
		for _, gate in gates do
			if (gate.at - eye).Magnitude < 260 then
				table.clear(places)
				for i, s in gate.sparks do
					-- Light runs down each arm into the middle; the inside turns faster.
					local out = (s.out - now * 0.05) % 0.92 + 0.05
					local a = s.arm + (out - s.out) * 4.6 - now * 0.55
					local x, y = math.cos(a) * out * s.wide, math.sin(a) * out * s.tall
					places[i] = s.middle * CFrame.new(x, y, 0) * CFrame.Angles(0, 0, math.atan2(math.cos(a) * s.tall, -math.sin(a) * s.wide))
				end
				workspace:BulkMoveTo(gate.parts, places, Enum.BulkMoveMode.FireCFrameChanged)
			end
		end
		tick_ = (tick_ + 1) % 8
		for _, r in runes do
			if r.turn == tick_ and (r.at - eye).Magnitude < 160 then
				r.part.Color = Color3.fromRGB(62, 18, 128):Lerp(Color3.fromRGB(170, 84, 255), 0.5 + 0.5 * math.sin(now * 1.3 + r.beat * 0.7))
			end
		end
	end)

	local gui = Instance.new("ScreenGui")
	gui.Name = "Gate"
	gui.IgnoreGuiInset, gui.ResetOnSpawn = true, false
	gui.DisplayOrder = -2
	gui.Parent = player:WaitForChild("PlayerGui")
	local blink = Instance.new("Frame")
	blink.Size = UDim2.fromScale(1, 1)
	blink.BackgroundColor3 = Color3.fromRGB(96, 34, 190)
	blink.BackgroundTransparency, blink.BorderSizePixel = 1, 0
	blink.Parent = gui
	local whoosh = Instance.new("Sound")
	whoosh.SoundId, whoosh.Volume = Config.Sounds.Portal, 0.55
	whoosh.Parent = SoundService
	local was = player:GetAttribute("Realm") == true
	player:GetAttributeChangedSignal("Realm"):Connect(function()
		local now = player:GetAttribute("Realm") == true
		if now == was then
			return
		end
		was = now
		whoosh:Play()
		TweenService:Create(blink, TweenInfo.new(0.18), { BackgroundTransparency = 0 }):Play()
		task.wait(0.55)
		TweenService:Create(blink, TweenInfo.new(1.1, Enum.EasingStyle.Sine), { BackgroundTransparency = 1 }):Play()
	end)
end

return Gate
