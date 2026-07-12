-- Runnable under lua5.1 or luau: lua5.1 test.lua
local strutil = require("strutil")

local function eq(a, b, msg)
	if a ~= b then
		error((msg or "assertion failed") .. ": expected " .. tostring(b) .. ", got " .. tostring(a), 2)
	end
end

local function test_trim()
	eq(strutil.trim("  hello  "), "hello")
	eq(strutil.trim("\t\nhello\n\t"), "hello")
	eq(strutil.trim("no-trim-needed"), "no-trim-needed")
	eq(strutil.trim(""), "")
	eq(strutil.trim("   "), "")
end

local function test_split()
	local parts = strutil.split("a,b,c", ",")
	eq(#parts, 3)
	eq(parts[1], "a")
	eq(parts[2], "b")
	eq(parts[3], "c")

	-- default separator is whitespace
	local words = strutil.split("the quick  brown fox")
	eq(#words, 4)
	eq(words[3], "brown")

	-- documented behavior: consecutive separators produce no empty fields
	-- (unlike e.g. Python's str.split), since "[^sep]+" requires at least
	-- one character per field
	local skipped = strutil.split("a,,b", ",")
	eq(#skipped, 2, "expected empty fields between consecutive separators to be skipped")
	eq(skipped[1], "a")
	eq(skipped[2], "b")

	eq(#strutil.split("", ","), 0)
end

local function test_join()
	eq(strutil.join({ "a", "b", "c" }, ","), "a,b,c")
	eq(strutil.join({}, ","), "")
	eq(strutil.join({ "only" }, ","), "only")
end

local function test_starts_ends_with()
	eq(strutil.starts_with("hello world", "hello"), true)
	eq(strutil.starts_with("hello world", "world"), false)
	eq(strutil.starts_with("hi", "hello"), false, "prefix longer than string")

	eq(strutil.ends_with("hello world", "world"), true)
	eq(strutil.ends_with("hello world", "hello"), false)
	eq(strutil.ends_with("anything", ""), true, "empty suffix always matches")
end

local function test_contains()
	eq(strutil.contains("hello world", "lo wo"), true)
	eq(strutil.contains("hello world", "xyz"), false)
	-- plain-text search: a needle with pattern-special characters must not
	-- be interpreted as a Lua pattern
	eq(strutil.contains("cost: $5.00", "$5.00"), true, "needle with magic chars must be treated literally")
end

local function test_padding()
	eq(strutil.pad_left("7", 3, "0"), "007")
	eq(strutil.pad_left("123", 3, "0"), "123")
	eq(strutil.pad_left("1234", 3, "0"), "1234", "already-longer strings are left unchanged")
	eq(strutil.pad_right("ab", 5, "."), "ab...")
	eq(strutil.pad_left("x", 3), "  x", "default pad char is a space")
end

local function test_capitalize()
	eq(strutil.capitalize("hello"), "Hello")
	eq(strutil.capitalize("Hello"), "Hello")
	eq(strutil.capitalize(""), "")
	eq(strutil.capitalize("a"), "A")
end

local function test_is_empty()
	eq(strutil.is_empty(""), true)
	eq(strutil.is_empty("   "), true)
	eq(strutil.is_empty(nil), true)
	eq(strutil.is_empty("x"), false)
	eq(strutil.is_empty(" x "), false)
end

test_trim()
test_split()
test_join()
test_starts_ends_with()
test_contains()
test_padding()
test_capitalize()
test_is_empty()

print("ok")
