--!strict
-- The eight old books in the heart of the tree. Their words are in ServerStorage.Library (made by dev/books.py).
local Books = {}
export type Book = { id: string, title: string, by: string, from: string, note: string, color: { number } }
Books.Shade = 205 -- how far from the trunk a book lets itself be carried: the crown is about this wide
Books.List = {
	{ id = "Edda", title = "The Eddas", by = "Collected in Iceland", from = "Translated by Benjamin Thorpe and J. A. Blackwell", note = "How the world began, and the ash tree that holds it", color = { 74, 92, 70 } },
	{ id = "Odyssey", title = "The Odyssey", by = "Homer", from = "Translated by Samuel Butler", note = "Ten years on the way home", color = { 58, 82, 104 } },
	{ id = "Tao", title = "The Tao Te Ching", by = "Laozi", from = "Translated by James Legge", note = "Eighty-one short chapters about the way", color = { 108, 116, 96 } },
	{ id = "Aesop", title = "Aesop's Fables", by = "Aesop", from = "Translated by George Fyler Townsend", note = "Small stories, mostly about foxes", color = { 150, 84, 48 } },
	{ id = "Meditations", title = "Meditations", by = "Marcus Aurelius", from = "Translated by Meric Casaubon", note = "An emperor's notes to himself", color = { 112, 48, 50 } },
	{ id = "Enchiridion", title = "The Enchiridion", by = "Epictetus", from = "Translated by T. W. Higginson", note = "A handbook for staying calm", color = { 96, 78, 110 } },
	{ id = "Analects", title = "The Analects", by = "Confucius", from = "Translated by James Legge", note = "Talks with a teacher", color = { 150, 116, 58 } },
	{ id = "War", title = "The Art of War", by = "Sun Tzu", from = "Translated by Lionel Giles", note = "How to win without a fight", color = { 62, 58, 62 } },
} :: { Book }

function Books.find(id: string): Book?
	for _, b in Books.List do
		if b.id == id then
			return b
		end
	end
	return nil
end

-- Where a page ends: the last space that still fits. "fits" says whether a piece of the text has room.
function Books.pageEnd(text: string, from: number, fits: (string) -> boolean): number
	local low, high = from, math.min(#text, from + 2600)
	if high == #text and fits(text:sub(from)) then
		return #text
	end
	while high - low > 24 do
		local mid = (low + high) // 2
		if fits(text:sub(from, mid)) then
			low = mid
		else
			high = mid
		end
	end
	for i = low, from + 1, -1 do
		local c = text:byte(i)
		if c == 32 or c == 10 then
			return i
		end
	end
	return math.max(low, from) -- one endless word
end

return Books
