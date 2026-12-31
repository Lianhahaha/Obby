--!strict
-- Gifts and lanterns, saved between visits. Every gift also lights the world tree. The server decides; the client only shows it.
local CollectionService = game:GetService("CollectionService")
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Courses = require(ReplicatedStorage:WaitForChild("Shared").Courses)
local Options = require(ReplicatedStorage:WaitForChild("Shared").Options)
local Near = require(script.Parent.Near)
local Market = require(ReplicatedStorage:WaitForChild("Shared").Market)

local Progress = {}

export type Record = {
	lit: { [number]: boolean }, gifts: number, loaded: boolean, lastReturn: number,
	acorns: number, owned: { [string]: boolean }, stamps: { [string]: boolean }, wear: string, streak: number, lastDay: number,
	options: { [string]: string }, -- the settings (Options.luau)
	marks: { [string]: { number } }, -- by book: chapter, and the letter the page begins with
}
local records: { [Player]: Record } = {}

local store: DataStore? = nil
do
	-- Fails in a place that has not been published yet. The game still works, it just forgets.
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore("Player1")
	end)
	if ok and game.PlaceId ~= 0 then
		store = result
	end
end

local lanterns: { [number]: Model } = {}

local function publish(player: Player, record: Record)
	local count = 0
	for id in record.lit do
		count += 1
		player:SetAttribute("Lit" .. id, true)
	end
	player:SetAttribute("Lanterns", count)
	player:SetAttribute("Gifts", record.gifts)
	player:SetAttribute("Acorns", record.acorns)
	player:SetAttribute("Wear", record.wear)
	player:SetAttribute("Streak", record.streak)
	player:SetAttribute("LastDay", record.lastDay)
	for id in record.owned do
		player:SetAttribute("Has_" .. id, true)
	end
	for id, value in record.options do
		player:SetAttribute("Set_" .. id, value)
	end
	local stamps = 0
	for id in record.stamps do
		stamps += 1
		player:SetAttribute("Been_" .. id, true)
	end
	player:SetAttribute("Stamps", stamps)
	local board = player:FindFirstChild("leaderstats")
	if not board then
		local made = Instance.new("Folder")
		made.Name = "leaderstats"
		local gifts = Instance.new("IntValue")
		gifts.Name = "Gifts"
		gifts.Parent = made
		made.Parent = player
		board = made
	end
	((board :: Instance):FindFirstChild("Gifts") :: IntValue).Value = record.gifts
end

local function save(player: Player, record: Record)
	local open = store
	if not open or not record.loaded then
		return -- never write over a save we could not read
	end
	local ids = {}
	for id in record.lit do
		table.insert(ids, id)
	end
	local owned, stamps = {}, {}
	for id in record.owned do
		table.insert(owned, id)
	end
	for id in record.stamps do
		table.insert(stamps, id)
	end
	local ok, problem = pcall(function()
		open:UpdateAsync(tostring(player.UserId), function()
			return {
				lit = ids, gifts = record.gifts, acorns = record.acorns, owned = owned, stamps = stamps,
				wear = record.wear, streak = record.streak, lastDay = record.lastDay, marks = record.marks, options = record.options,
			}
		end)
	end)
	if not ok then
		warn("Could not save " .. player.Name .. ": " .. tostring(problem))
	end
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

function Progress.gift(player: Player, amount: number)
	local record = records[player]
	if record then
		record.gifts += amount
		publish(player, record)
	end
	workspace:SetAttribute("TreeLights", (workspace:GetAttribute("TreeLights") or 0) :: number + amount)
end

-- Gives acorns, or takes them when there are enough. Says whether it happened.
function Progress.acorns(player: Player, amount: number): boolean
	local record = records[player]
	if not record or record.acorns + amount < 0 then
		return false
	end
	record.acorns += amount
	publish(player, record)
	return true
end

-- Everything known about somebody, to change it. Call Progress.show afterwards.
function Progress.of(player: Player): Record?
	return records[player]
end
function Progress.show(player: Player)
	local record = records[player]
	if record then
		publish(player, record)
	end
end

local function light(player: Player, id: number)
	local record = records[player]
	if not record then
		return
	end
	player:SetAttribute("Checkpoint", id)
	if not record.lit[id] then
		record.lit[id] = true
		Progress.gift(player, 1)
	end
end

local function join(player: Player)
	if records[player] then
		return
	end
	local record: Record = { lit = {}, gifts = 0, loaded = false, lastReturn = 0, acorns = 0, owned = {}, stamps = {}, wear = "", streak = 0, lastDay = 0, marks = {}, options = {} }
	records[player] = record
	publish(player, record)
	local pocket = Market.Start
	if store then
		local ok, saved = pcall(function()
			return (store :: DataStore):GetAsync(tostring(player.UserId))
		end)
		record.loaded = ok
		if ok and type(saved) == "table" then
			for _, id in saved.lit or {} do
				if type(id) == "number" and lanterns[id] then
					record.lit[id] = true
				end
			end
			record.gifts += if type(saved.gifts) == "number" then saved.gifts else 0
			-- Saves from before the market have none of these.
			pocket = if type(saved.acorns) == "number" then saved.acorns else pocket
			for _, id in saved.owned or {} do
				record.owned[id] = true
			end
			for _, id in saved.stamps or {} do
				record.stamps[id] = true
			end
			record.wear = if type(saved.wear) == "string" then saved.wear else ""
			record.streak = if type(saved.streak) == "number" then saved.streak else 0
			for id, mark in saved.marks or {} do
				if type(mark) == "table" and type(mark[1]) == "number" and type(mark[2]) == "number" then
					record.marks[id] = { mark[1], mark[2] }
				end
			end
			for id, value in saved.options or {} do
				if Options.fits(id, value) then
					record.options[id] = value
				end
			end
			record.lastDay = if type(saved.lastDay) == "number" then saved.lastDay else 0
		end
	end
	record.acorns += pocket
	if records[player] then
		publish(player, record)
		player:SetAttribute("Known", true)
	end
end

function Progress.run()
	for _, model in CollectionService:GetTagged("Lantern") do
		lanterns[model:GetAttribute("Id") :: number] = model :: Model
	end

	local option = Instance.new("RemoteEvent")
	option.Name = "Option"
	option.OnServerEvent:Connect(function(player, id: unknown, value: unknown)
		local record = records[player]
		if record and Options.fits(id, value) then
			record.options[id :: string] = value :: string
			player:SetAttribute("Set_" .. id :: string, value :: string)
		end
	end)
	option.Parent = ReplicatedStorage

	local goBack = Instance.new("RemoteEvent")
	goBack.Name = "ReturnToLantern"
	goBack.OnServerEvent:Connect(function(player)
		local record = records[player]
		local root = rootOf(player)
		if not record or not root or os.clock() - record.lastReturn < 1 or player:GetAttribute("Riding") then
			return
		end
		record.lastReturn = os.clock()
		local id = player:GetAttribute("Checkpoint")
		local inside = player:GetAttribute("Realm") == true
		local lantern = if inside and type(id) == "number" then lanterns[id] else nil
		local character = player.Character :: Model
		if lantern then
			local deck = (lantern.Parent :: Instance):FindFirstChild("Deck") :: BasePart
			Near.ask(player, deck.Position)
			character:PivotTo(CFrame.lookAlong(deck.Position + Vector3.new(0, 4, 0), deck.CFrame.RightVector))
		elseif inside then
			local first = Courses.List[1].steps[1]
			character:PivotTo(CFrame.lookAlong(Vector3.new(first.x, first.y + 4, first.z), -Vector3.xAxis))
		else
			local world = workspace:FindFirstChild("World") :: Instance
			character:PivotTo((world:FindFirstChild("Spawn") :: BasePart).CFrame + Vector3.new(0, 4, 0))
		end
	end)
	goBack.Parent = ReplicatedStorage

	Players.PlayerAdded:Connect(join)
	for _, player in Players:GetPlayers() do
		task.spawn(join, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		local record = records[player]
		records[player] = nil
		if record then
			save(player, record)
		end
	end)
	game:BindToClose(function()
		local waiting = 0
		for player, record in records do
			waiting += 1
			task.spawn(function()
				save(player, record)
				waiting -= 1
			end)
		end
		while waiting > 0 do
			task.wait()
		end
	end)

	-- A server can stop without a goodbye, so what people have is also saved while they play.
	task.spawn(function()
		while true do
			task.wait(180)
			for player, record in table.clone(records) do
				if records[player] then
					save(player, record)
				end
			end
		end
	end)

	-- Standing on a lantern's deck lights it. Checked by distance, so a client cannot claim it from far away.
	task.spawn(function()
		while true do
			task.wait(0.2)
			for player in records do
				local root = rootOf(player)
				if root then
					for id, lantern in lanterns do
						local deck = (lantern.Parent :: Instance):FindFirstChild("Deck") :: BasePart
						local offset = deck.CFrame:PointToObjectSpace(root.Position)
						if math.abs(offset.X) < 8 and math.abs(offset.Z) < 8 and offset.Y > 0 and offset.Y < 7 then
							if player:GetAttribute("Checkpoint") ~= id then
								light(player, id)
							end
						end
					end
				end
			end
		end
	end)
end

return Progress
