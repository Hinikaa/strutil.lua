-- Small string-helper library. Plain Lua 5.1-compatible (also runs fine
-- under LuaJIT and Luau), zero dependencies. The handful of string operations
-- every Lua codebase ends up rewriting once it grows past a few files.

local strutil = {}

-- Common UTF-8 Latin-1 / Latin Extended-A transliterations for ASCII slugs.
local SLUG_TRANSLIT = {
	["\195\128"] = "a", ["\195\129"] = "a", ["\195\130"] = "a", ["\195\131"] = "a",
	["\195\132"] = "a", ["\195\133"] = "a", ["\195\134"] = "ae", ["\195\135"] = "c",
	["\195\136"] = "e", ["\195\137"] = "e", ["\195\138"] = "e", ["\195\139"] = "e",
	["\195\140"] = "i", ["\195\141"] = "i", ["\195\142"] = "i", ["\195\143"] = "i",
	["\195\144"] = "d", ["\195\145"] = "n", ["\195\146"] = "o", ["\195\147"] = "o",
	["\195\148"] = "o", ["\195\149"] = "o", ["\195\150"] = "o", ["\195\152"] = "o",
	["\195\153"] = "u", ["\195\154"] = "u", ["\195\155"] = "u", ["\195\156"] = "u",
	["\195\157"] = "y", ["\195\158"] = "th", ["\195\159"] = "ss",
	["\195\160"] = "a", ["\195\161"] = "a", ["\195\162"] = "a", ["\195\163"] = "a",
	["\195\164"] = "a", ["\195\165"] = "a", ["\195\166"] = "ae", ["\195\167"] = "c",
	["\195\168"] = "e", ["\195\169"] = "e", ["\195\170"] = "e", ["\195\171"] = "e",
	["\195\172"] = "i", ["\195\173"] = "i", ["\195\174"] = "i", ["\195\175"] = "i",
	["\195\176"] = "d", ["\195\177"] = "n", ["\195\178"] = "o", ["\195\179"] = "o",
	["\195\180"] = "o", ["\195\181"] = "o", ["\195\182"] = "o", ["\195\184"] = "o",
	["\195\185"] = "u", ["\195\186"] = "u", ["\195\187"] = "u", ["\195\188"] = "u",
	["\195\189"] = "y", ["\195\190"] = "th", ["\195\191"] = "y",
}

-- Split string on literal "\n" preserving empty lines (and stripping optional "\r").
local function split_lines(s)
	local lines = {}
	local start = 1
	while true do
		local nl = s:find("\n", start, true)
		if not nl then
			local tail = s:sub(start)
			if tail:sub(-1) == "\r" then
				tail = tail:sub(1, -2)
			end
			table.insert(lines, tail)
			break
		end
		local line = s:sub(start, nl - 1)
		if line:sub(-1) == "\r" then
			line = line:sub(1, -2)
		end
		table.insert(lines, line)
		start = nl + 1
	end
	return lines
end

-- Extract alphanumeric words, splitting camelCase and acronym boundaries.
local function split_words(s)
	local spaced = s:gsub("([a-z0-9])([A-Z])", "%1 %2")
	spaced = spaced:gsub("([A-Z]+)([A-Z][a-z])", "%1 %2")
	local words = {}
	for w in spaced:gmatch("[A-Za-z0-9]+") do
		table.insert(words, w)
	end
	return words
end

-- Decode UTF-8 codepoints (falling back to raw byte values on malformed bytes).
local function utf8_codepoints(s)
	local cps = {}
	local i = 1
	local n = #s
	while i <= n do
		local b1 = s:byte(i)
		if b1 < 128 then
			table.insert(cps, b1)
			i = i + 1
		elseif b1 >= 194 and b1 <= 223 and i + 1 <= n then
			local b2 = s:byte(i + 1)
			if b2 >= 128 and b2 <= 191 then
				table.insert(cps, (b1 - 192) * 64 + (b2 - 128))
				i = i + 2
			else
				table.insert(cps, b1)
				i = i + 1
			end
		elseif b1 >= 224 and b1 <= 239 and i + 2 <= n then
			local b2, b3 = s:byte(i + 1, i + 2)
			if b2 >= 128 and b2 <= 191 and b3 >= 128 and b3 <= 191 then
				table.insert(cps, ((b1 - 224) * 64 + (b2 - 128)) * 64 + (b3 - 128))
				i = i + 3
			else
				table.insert(cps, b1)
				i = i + 1
			end
		elseif b1 >= 240 and b1 <= 244 and i + 3 <= n then
			local b2, b3, b4 = s:byte(i + 1, i + 3)
			if b2 >= 128 and b2 <= 191 and b3 >= 128 and b3 <= 191 and b4 >= 128 and b4 <= 191 then
				table.insert(cps, (((b1 - 240) * 64 + (b2 - 128)) * 64 + (b3 - 128)) * 64 + (b4 - 128))
				i = i + 4
			else
				table.insert(cps, b1)
				i = i + 1
			end
		else
			table.insert(cps, b1)
			i = i + 1
		end
	end
	return cps
end

-- Trim leading and trailing whitespace.
-- (s: string) -> string
function strutil.trim(s)
	return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- Split string by separator pattern (default whitespace), skipping empty fields.
-- (s: string, sep?: string) -> {string}
function strutil.split(s, sep)
	sep = sep or "%s"
	local parts = {}
	for part in s:gmatch("([^" .. sep .. "]+)") do
		table.insert(parts, part)
	end
	return parts
end

-- Join an array of strings with an optional separator (default "").
-- (parts: {string}, sep?: string) -> string
function strutil.join(parts, sep)
	return table.concat(parts, sep or "")
end

-- Check whether s begins with literal prefix.
-- (s: string, prefix: string) -> boolean
function strutil.starts_with(s, prefix)
	return s:sub(1, #prefix) == prefix
end

-- Check whether s ends with literal suffix.
-- (s: string, suffix: string) -> boolean
function strutil.ends_with(s, suffix)
	return suffix == "" or s:sub(-#suffix) == suffix
end

-- Plain-text substring check (pattern magic characters are treated literally).
-- (s: string, needle: string) -> boolean
function strutil.contains(s, needle)
	return s:find(needle, 1, true) ~= nil
end

-- Left-pad s up to width using char (default " ").
-- (s: string, width: number, char?: string) -> string
function strutil.pad_left(s, width, char)
	char = char or " "
	if #s >= width or char == "" then
		return s
	end
	local needed = width - #s
	if #char == 1 then
		return char:rep(needed) .. s
	end
	return char:rep(math.ceil(needed / #char)):sub(1, needed) .. s
end

-- Right-pad s up to width using char (default " ").
-- (s: string, width: number, char?: string) -> string
function strutil.pad_right(s, width, char)
	char = char or " "
	if #s >= width or char == "" then
		return s
	end
	local needed = width - #s
	if #char == 1 then
		return s .. char:rep(needed)
	end
	return s .. char:rep(math.ceil(needed / #char)):sub(1, needed)
end

-- Uppercase the first character of s, leaving the rest untouched.
-- (s: string) -> string
function strutil.capitalize(s)
	if s == "" then
		return s
	end
	return s:sub(1, 1):upper() .. s:sub(2)
end

-- Return true if s is nil or contains only whitespace.
-- (s?: string) -> boolean
function strutil.is_empty(s)
	return s == nil or strutil.trim(s) == ""
end

-- Escape all 12 Lua pattern magic characters so s matches literally.
-- (s: string) -> string
function strutil.escape_pattern(s)
	return (s:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1"))
end

-- Convert s to a lowercase URL/identifier slug using sep (default "-").
-- (s: string, sep?: string) -> string
function strutil.slugify(s, sep)
	sep = sep or "-"
	if s == "" then
		return ""
	end
	local ascii = s:gsub("[\195][\128-\191]", SLUG_TRANSLIT)
	ascii = ascii:lower()
	local esc_sep = strutil.escape_pattern(sep)
	local slug = ascii:gsub("[^a-z0-9]+", function()
		return sep
	end)
	if sep ~= "" then
		slug = slug:gsub("^" .. esc_sep .. "+", ""):gsub(esc_sep .. "+$", "")
	end
	return slug
end

-- Convert s to camelCase ("hello_world" -> "helloWorld").
-- (s: string) -> string
function strutil.camel_case(s)
	local words = split_words(s)
	if #words == 0 then
		return ""
	end
	local out = { words[1]:lower() }
	for i = 2, #words do
		out[i] = strutil.capitalize(words[i]:lower())
	end
	return table.concat(out)
end

-- Convert s to snake_case ("helloWorld" -> "hello_world").
-- (s: string) -> string
function strutil.snake_case(s)
	local words = split_words(s)
	for i = 1, #words do
		words[i] = words[i]:lower()
	end
	return table.concat(words, "_")
end

-- Convert s to kebab-case ("helloWorld" -> "hello-world").
-- (s: string) -> string
function strutil.kebab_case(s)
	local words = split_words(s)
	for i = 1, #words do
		words[i] = words[i]:lower()
	end
	return table.concat(words, "-")
end

-- Truncate s to at most max_len bytes, appending suffix (default "...") when cut.
-- (s: string, max_len: number, suffix?: string) -> string
function strutil.truncate(s, max_len, suffix)
	suffix = suffix or "..."
	if max_len <= 0 then
		return ""
	end
	if #s <= max_len then
		return s
	end
	if max_len <= #suffix then
		return suffix:sub(1, max_len)
	end
	return s:sub(1, max_len - #suffix) .. suffix
end

-- Word-wrap s to width columns (default 80), preserving paragraph newlines.
-- Words longer than width are split across lines so no line exceeds width.
-- (s: string, width?: number) -> string
function strutil.wrap(s, width)
	width = width or 80
	if width < 1 then
		width = 1
	end
	if s == "" then
		return ""
	end
	local input_lines = split_lines(s)
	local out_lines = {}
	for i = 1, #input_lines do
		local line = input_lines[i]
		local current = ""
		local has_word = false
		for word in line:gmatch("%S+") do
			has_word = true
			if #word > width then
				if current ~= "" then
					table.insert(out_lines, current)
					current = ""
				end
				local pos = 1
				while pos + width - 1 < #word do
					table.insert(out_lines, word:sub(pos, pos + width - 1))
					pos = pos + width
				end
				current = word:sub(pos)
			elseif current == "" then
				current = word
			elseif #current + 1 + #word <= width then
				current = current .. " " .. word
			else
				table.insert(out_lines, current)
				current = word
			end
		end
		if has_word then
			table.insert(out_lines, current)
		else
			table.insert(out_lines, "")
		end
	end
	return table.concat(out_lines, "\n")
end

-- Compute Levenshtein edit distance between strings a and b (UTF-8 aware).
-- (a: string, b: string) -> number
function strutil.levenshtein(a, b)
	if a == b then
		return 0
	end
	local ca = utf8_codepoints(a)
	local cb = utf8_codepoints(b)
	local la, lb = #ca, #cb
	if la == 0 then
		return lb
	end
	if lb == 0 then
		return la
	end
	-- Keep the DP row sized to the shorter string.
	if la < lb then
		ca, cb = cb, ca
		la, lb = lb, la
	end
	local row = {}
	for j = 0, lb do
		row[j] = j
	end
	for i = 1, la do
		local prev_diag = row[0]
		row[0] = i
		local ai = ca[i]
		for j = 1, lb do
			local old_diag = row[j]
			local cost = (ai == cb[j]) and 0 or 1
			local del = row[j] + 1
			local ins = row[j - 1] + 1
			local sub = prev_diag + cost
			local best = del
			if ins < best then
				best = ins
			end
			if sub < best then
				best = sub
			end
			row[j] = best
			prev_diag = old_diag
		end
	end
	return row[lb]
end

-- Interpolate {{key}} (and dotted {{user.name}}) placeholders from vars.
-- Missing keys are left untouched.
-- (tmpl: string, vars?: table) -> string
function strutil.template(tmpl, vars)
	vars = vars or {}
	return (tmpl:gsub("{{(.-)}}", function(raw_key)
		local key = strutil.trim(raw_key)
		if key == "" then
			return nil
		end
		local val = vars[key]
		if val == nil and key:find(".", 1, true) then
			local cur = vars
			local ok = true
			for part in key:gmatch("[^%.]+") do
				if type(cur) ~= "table" then
					ok = false
					break
				end
				cur = cur[part]
				if cur == nil then
					ok = false
					break
				end
			end
			if ok then
				val = cur
			end
		end
		if val == nil then
			return nil
		end
		return tostring(val)
	end))
end

-- Strip common leading whitespace from all non-blank lines of a string.
-- Whitespace-only lines are normalized to "".
-- (s: string) -> string
function strutil.dedent(s)
	if s == "" then
		return ""
	end
	local lines = split_lines(s)
	local common = nil
	for i = 1, #lines do
		local line = lines[i]
		if line:find("%S") then
			local indent = line:match("^([ \t]*)")
			if common == nil then
				common = indent
			else
				local max_len = math.min(#common, #indent)
				local match_len = 0
				for k = 1, max_len do
					if common:byte(k) == indent:byte(k) then
						match_len = k
					else
						break
					end
				end
				common = common:sub(1, match_len)
			end
		end
	end
	local strip_len = common and #common or 0
	for i = 1, #lines do
		local line = lines[i]
		if not line:find("%S") then
			lines[i] = ""
		elseif strip_len > 0 then
			lines[i] = line:sub(strip_len + 1)
		end
	end
	return table.concat(lines, "\n")
end

return strutil
