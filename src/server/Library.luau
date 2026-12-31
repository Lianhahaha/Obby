--!strict
-- Lends the old books. One each, for as long as the reader stays under the crown; then the book flies home.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Books = require(Shared.Books)
local Land = require(Shared.Land)
local Build = require(script.Parent.Build)
local Progress = require(script.Parent.Progress)

local Library = {}
local V = Vector3.new

type Chapter = { string } -- its name and its words
local open: { [string]: { Chapter } } = {}
local function chapters(id: string): { Chapter }
	if not open[id] then
		local list: { Chapter } = {}
		local home = ServerStorage:WaitForChild("Library"):FindFirstChild(id)
		if home then
			local files = home:GetChildren()
			table.sort(files, function(a: Instance, b: Instance): boolean
				return a.Name < b.Name
			end)
			for _, file in files do
				for _, chapter in (require :: any)(file) :: { Chapter } do
					table.insert(list, chapter)
				end
			end
		end
		open[id] = list
	end
	return open[id]
end

local function held(player: Player): Tool?
	for _, place in { player.Character, player:FindFirstChildOfClass("Backpack") } :: { Instance } do
		for _, t in place:GetChildren() do
			if t:IsA("Tool") and t:GetAttribute("Book") then
				return t
			end
		end
	end
	return nil
end

local function make(book: Books.Book): Tool
	local t = Instance.new("Tool")
	t.Name, t.ToolTip, t.CanBeDropped = book.title, "Click to read", false
	t:SetAttribute("Book", book.id)
	local handle = Build.part(t, "Handle", V(0.4, 0.4, 0.4), CFrame.new(), Build.Wood, Enum.Material.Wood)
	handle.Transparency = 1
	local color = Color3.fromRGB(book.color[1], book.color[2], book.color[3])
	-- Open in the hand, tilted to the reader's eyes.
	local cf = CFrame.new(-0.5, 0.35, 0) * CFrame.Angles(math.rad(-35), 0, 0)
	Build.part(t, "Cover", V(1.9, 0.08, 1.35), cf, color, Enum.Material.Leather)
	for _, s in { -1, 1 } do
		Build.part(t, "Pages", V(0.88, 0.16, 1.24), cf * CFrame.new(s * 0.45, 0.1, 0) * CFrame.Angles(0, 0, s * 0.1), Color3.fromRGB(226, 212, 180), Enum.Material.SmoothPlastic)
	end
	Build.part(t, "Ribbon", V(0.08, 0.02, 1.6), cf * CFrame.new(0, 0.2, 0.15), Color3.fromRGB(140, 44, 40), Enum.Material.Fabric)
	for _, p in t:GetChildren() do
		local piece = p :: BasePart
		piece.Anchored, piece.CanCollide, piece.CanTouch, piece.CanQuery, piece.Massless = false, false, false, false, true
		if piece ~= handle then
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1 = handle, piece
			weld.Parent = piece
		end
	end
	return t
end

local function tell(player: Player, text: string, seconds: number)
	(ReplicatedStorage:WaitForChild("Tell") :: RemoteEvent):FireClient(player, text, seconds)
end

local stands: { [string]: BasePart } = {}
local function take(player: Player, id: unknown)
	local book = if type(id) == "string" then Books.find(id) else nil
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local human = character and character:FindFirstChildOfClass("Humanoid")
	local pack = player:FindFirstChildOfClass("Backpack")
	if not book or not root or not human or not pack or not stands[book.id] or (root.Position - stands[book.id].Position).Magnitude > 16 then
		return
	end
	local old = held(player)
	if old then
		if old:GetAttribute("Book") == book.id then
			human:EquipTool(old)
			return
		end
		old:Destroy()
	end
	local t = make(book)
	t.Parent = pack
	human:EquipTool(t)
end

function Library.run()
	for _, call in CollectionService:GetTagged("BookStand") do
		stands[call:GetAttribute("Book") :: string] = call :: BasePart
	end
	local borrow = Instance.new("RemoteEvent")
	borrow.Name = "TakeBook"
	borrow.OnServerEvent:Connect(take)
	borrow.Parent = ReplicatedStorage

	-- Asked without a chapter it gives their names and the bookmark, else the words. Only to somebody who holds the book.
	local read = Instance.new("RemoteFunction")
	read.Name = "ReadBook"
	read.OnServerInvoke = function(player, id: unknown, chapter: unknown): (any, any)
		local t = held(player)
		if type(id) ~= "string" or not t or t:GetAttribute("Book") ~= id then
			return nil, nil
		end
		local list = chapters(id)
		if type(chapter) == "number" then
			local one = list[chapter]
			return one and one[2], nil
		end
		local names = {}
		for i, c in list do
			names[i] = c[1]
		end
		local record = Progress.of(player)
		return names, record and record.marks[id]
	end
	read.Parent = ReplicatedStorage

	local mark = Instance.new("RemoteEvent")
	mark.Name = "MarkPage"
	mark.OnServerEvent:Connect(function(player, id: unknown, chapter: unknown, letter: unknown)
		local record = Progress.of(player)
		if record and type(id) == "string" and Books.find(id) and type(chapter) == "number" and type(letter) == "number" then
			local one = chapters(id)[chapter]
			if one and letter >= 1 and letter <= #one[2] and letter % 1 == 0 then
				record.marks[id] = { chapter, letter }
			end
		end
	end)
	mark.Parent = ReplicatedStorage

	-- The rule of the house.
	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, player in Players:GetPlayers() do
				local t = held(player)
				local root = player.Character and (player.Character :: Model):FindFirstChild("HumanoidRootPart") :: BasePart?
				if t and root then
					local away = math.sqrt((root.Position.X - Land.Tree.x) ^ 2 + (root.Position.Z - Land.Tree.z) ^ 2)
					if away > Books.Shade or player:GetAttribute("Riding") then
						t:Destroy()
						tell(player, "The book flew home. The old books never leave the shade of the tree.", 5)
						player:SetAttribute("BookWarned", nil)
					elseif away > Books.Shade - 22 then
						if not player:GetAttribute("BookWarned") then
							player:SetAttribute("BookWarned", true)
							tell(player, "The book grows heavy. It wants to stay under the tree.", 4)
						end
					else
						player:SetAttribute("BookWarned", nil)
					end
				end
			end
		end
	end)
end

return Library
