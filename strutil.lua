-- Small string-helper library. Plain Lua 5.1-compatible (also runs fine
-- under Luau), no dependencies. The handful of string operations every
-- Lua codebase ends up rewriting once it grows past a few files.

local strutil = {}

function strutil.trim(s)
	return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

function strutil.split(s, sep)
	sep = sep or "%s"
	local parts = {}
	for part in s:gmatch("([^" .. sep .. "]+)") do
		table.insert(parts, part)
	end
	return parts
end

function strutil.join(parts, sep)
	return table.concat(parts, sep or "")
end

function strutil.starts_with(s, prefix)
	return s:sub(1, #prefix) == prefix
end

function strutil.ends_with(s, suffix)
	return suffix == "" or s:sub(-#suffix) == suffix
end

function strutil.contains(s, needle)
	return s:find(needle, 1, true) ~= nil
end

function strutil.pad_left(s, width, char)
	char = char or " "
	if #s >= width then
		return s
	end
	return char:rep(width - #s) .. s
end

function strutil.pad_right(s, width, char)
	char = char or " "
	if #s >= width then
		return s
	end
	return s .. char:rep(width - #s)
end

function strutil.capitalize(s)
	if s == "" then
		return s
	end
	return s:sub(1, 1):upper() .. s:sub(2)
end

function strutil.is_empty(s)
	return s == nil or strutil.trim(s) == ""
end

return strutil
