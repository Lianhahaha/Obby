-- lune run tests/books.luau
-- Every old book is whole, and turning its pages neither loses nor repeats a word.
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local Books = require("../src/shared/Books")
local checks, failures = 0, 0
local function check(ok, message) checks += 1 if not ok then failures += 1 print("FAIL " .. message) end end
local least = { Edda = 40, Odyssey = 24, Tao = 81, Aesop = 300, Meditations = 12, Enchiridion = 51, Analects = 20, War = 13 }
for _, book in Books.List do
	local chapters = {}
	for _, name in fs.readDir("src/library/" .. book.id) do
		local source = fs.readFile("src/library/" .. book.id .. "/" .. name)
		check(#source < 190000, book.id .. " " .. name .. " fits in one script")
		for _, c in luau.load(source, { debugName = name })() do table.insert(chapters, c) end
	end
	check(#chapters >= least[book.id], book.title .. " has " .. #chapters .. " chapters")
	for i, c in chapters do
		local where = book.id .. ", " .. c[1]
		check(#c[2] > 60 and not c[2]:lower():find("gutenberg") and not c[2]:find("%[") and not c[2]:find("Footnote"), where .. " is clean")
		check(utf8.len(c[2]) ~= nil, where .. " is good text")
		if i % 9 == 1 then
			-- A page of 27 lines with 52 letters.
			local function fits(piece)
				local lines = 0
				for line in (piece .. "\n"):gmatch("(.-)\n") do lines += math.max(1, math.ceil(#line / 52)) end
				return lines <= 27
			end
			local from, words, pages = 1, {}, 0
			while from <= #c[2] do
				local to = Books.pageEnd(c[2], from, fits)
				pages += 1
				check(to >= from and fits((c[2]:sub(from, to):gsub("%s+$", ""))), where .. " page " .. pages .. " fits")
				for w in c[2]:sub(from, to):gmatch("%S+") do table.insert(words, w) end
				from = to + 1
			end
			local all = {} for w in c[2]:gmatch("%S+") do table.insert(all, w) end
			check(table.concat(all, " ") == table.concat(words, " "), where .. " keeps every word over " .. pages .. " pages")
		end
	end
end
print(checks .. " checks, " .. failures .. " failed")
process.exit(if failures > 0 then 1 else 0)
