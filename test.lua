-- Runnable under lua5.1, luajit, or luau: lua5.1 test.lua
local strutil = require("strutil")

local checks = 0
local suites = 0

local function eq(a, b, msg)
	checks = checks + 1
	if a ~= b then
		error((msg or "assertion failed") .. ": expected " .. tostring(b) .. ", got " .. tostring(a), 2)
	end
end

local function run(name, fn)
	fn()
	suites = suites + 1
	print(string.format("  \27[32mPASS\27[0m  %s", name))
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

	local words = strutil.split("the quick  brown fox")
	eq(#words, 4)
	eq(words[3], "brown")

	local skipped = strutil.split("a,,b", ",")
	eq(#skipped, 2, "expected empty fields between consecutive separators to be skipped")
	eq(skipped[1], "a")
	eq(skipped[2], "b")

	eq(#strutil.split("", ","), 0)
end

local function test_join()
	eq(strutil.join({ "a", "b", "c" }, ","), "a,b,c")
	eq(strutil.join({ "a", "b", "c" }), "abc")
	eq(strutil.join({}, ","), "")
	eq(strutil.join({ "only" }, ","), "only")
end

local function test_starts_ends_with()
	eq(strutil.starts_with("hello world", "hello"), true)
	eq(strutil.starts_with("hello world", "world"), false)
	eq(strutil.starts_with("hi", "hello"), false, "prefix longer than string")
	eq(strutil.starts_with("anything", ""), true)
	eq(strutil.starts_with("", ""), true)

	eq(strutil.ends_with("hello world", "world"), true)
	eq(strutil.ends_with("hello world", "hello"), false)
	eq(strutil.ends_with("hi", "hello"), false, "suffix longer than string")
	eq(strutil.ends_with("anything", ""), true, "empty suffix always matches")
	eq(strutil.ends_with("", ""), true)
end

local function test_contains()
	eq(strutil.contains("hello world", "lo wo"), true)
	eq(strutil.contains("hello world", "xyz"), false)
	eq(strutil.contains("hello", ""), true)
	eq(strutil.contains("", "a"), false)
	eq(strutil.contains("cost: $5.00", "$5.00"), true, "needle with magic chars must be treated literally")
	eq(strutil.contains("100% [ok] (v1+2)", "% [ok] (v1+2)"), true)
end

local function test_padding()
	eq(strutil.pad_left("7", 3, "0"), "007")
	eq(strutil.pad_left("123", 3, "0"), "123")
	eq(strutil.pad_left("1234", 3, "0"), "1234", "already-longer strings are left unchanged")
	eq(strutil.pad_left("x", 3), "  x", "default pad char is a space")
	eq(strutil.pad_left("x", 5, "ab"), "ababx")
	eq(strutil.pad_left("x", 4, ""), "x")
	eq(strutil.pad_left("", 3, "-"), "---")

	eq(strutil.pad_right("ab", 5, "."), "ab...")
	eq(strutil.pad_right("abc", 3, "."), "abc")
	eq(strutil.pad_right("abcd", 3, "."), "abcd")
	eq(strutil.pad_right("x", 3), "x  ")
	eq(strutil.pad_right("x", 4, "ab"), "xaba")
	eq(strutil.pad_right("", 2, "0"), "00")
end

local function test_capitalize()
	eq(strutil.capitalize("hello"), "Hello")
	eq(strutil.capitalize("Hello"), "Hello")
	eq(strutil.capitalize(""), "")
	eq(strutil.capitalize("a"), "A")
	eq(strutil.capitalize("123abc"), "123abc")
end

local function test_is_empty()
	eq(strutil.is_empty(""), true)
	eq(strutil.is_empty("   "), true)
	eq(strutil.is_empty("\t\n"), true)
	eq(strutil.is_empty(nil), true)
	eq(strutil.is_empty("x"), false)
	eq(strutil.is_empty(" x "), false)
end

local function test_escape_pattern()
	local raw = "^$()%.[]*+-?"
	local esc = strutil.escape_pattern(raw)
	eq(esc, "%^%$%(%)%%%.%[%]%*%+%-%?")
	local text = "prefix " .. raw .. " suffix"
	local s, e = text:find(esc)
	eq(s, 8)
	eq(e, 8 + #raw - 1)
	eq((text:gsub(esc, "OK")), "prefix OK suffix")
	eq(strutil.escape_pattern(""), "")
	eq(strutil.escape_pattern("plain123"), "plain123")
end

local function test_slugify()
	eq(strutil.slugify("Hello, World!"), "hello-world")
	eq(strutil.slugify("  Multiple   Spaces & Punctuation!!  "), "multiple-spaces-punctuation")
	eq(strutil.slugify("Lua 5.1 / Luau Helper"), "lua-5-1-luau-helper")
	eq(strutil.slugify("Café & Crème Brûlée"), "cafe-creme-brulee")
	eq(strutil.slugify("Über Straße"), "uber-strasse")
	eq(strutil.slugify("Hello, 世界!"), "hello")
	eq(strutil.slugify("Hello World!", "_"), "hello_world")
	eq(strutil.slugify("---already--slug---"), "already-slug")
	eq(strutil.slugify("!!!"), "")
	eq(strutil.slugify(""), "")
end

local function test_case_conversions()
	-- camel_case
	eq(strutil.camel_case("hello world"), "helloWorld")
	eq(strutil.camel_case("hello_world_test"), "helloWorldTest")
	eq(strutil.camel_case("hello-world-test"), "helloWorldTest")
	eq(strutil.camel_case("HelloWorld"), "helloWorld")
	eq(strutil.camel_case("HTTPServer"), "httpServer")
	eq(strutil.camel_case("parseHTMLString"), "parseHtmlString")
	eq(strutil.camel_case("v2_api_client"), "v2ApiClient")
	eq(strutil.camel_case("  --foo__bar--  "), "fooBar")
	eq(strutil.camel_case(""), "")
	eq(strutil.camel_case("---"), "")

	-- snake_case
	eq(strutil.snake_case("helloWorld"), "hello_world")
	eq(strutil.snake_case("HelloWorld"), "hello_world")
	eq(strutil.snake_case("hello-world test"), "hello_world_test")
	eq(strutil.snake_case("HTTPServer"), "http_server")
	eq(strutil.snake_case("parseHTMLString"), "parse_html_string")
	eq(strutil.snake_case("version2Update"), "version2_update")
	eq(strutil.snake_case(""), "")
	eq(strutil.snake_case("___"), "")

	-- kebab_case
	eq(strutil.kebab_case("helloWorld"), "hello-world")
	eq(strutil.kebab_case("hello_world_test"), "hello-world-test")
	eq(strutil.kebab_case("HTTPServer"), "http-server")
	eq(strutil.kebab_case("  My  Title! "), "my-title")
	eq(strutil.kebab_case(""), "")
	eq(strutil.kebab_case("!!!"), "")
end

local function test_truncate()
	eq(strutil.truncate("Hello, world!", 10), "Hello, ...")
	eq(strutil.truncate("Hello", 10), "Hello")
	eq(strutil.truncate("Hello", 5), "Hello")
	eq(strutil.truncate("Hello, world!", 8, "~"), "Hello, ~")
	eq(strutil.truncate("Hello, world!", 5, ""), "Hello")
	eq(strutil.truncate("Hello, world!", 2, "..."), "..")
	eq(strutil.truncate("Hello", 0), "")
	eq(strutil.truncate("Hello", -3), "")
	eq(strutil.truncate("", 5), "")
end

local function test_wrap()
	eq(strutil.wrap("the quick brown fox jumps over the lazy dog", 15),
		"the quick brown\nfox jumps over\nthe lazy dog")
	eq(strutil.wrap("short", 20), "short")
	eq(strutil.wrap("", 10), "")
	eq(strutil.wrap("   ", 10), "")
	eq(strutil.wrap("one\n\ntwo three four", 9), "one\n\ntwo three\nfour")
	eq(strutil.wrap("one\r\ntwo three", 5), "one\ntwo\nthree")
	eq(strutil.wrap("hi abcdefghij ok", 5), "hi\nabcde\nfghij\nok")
	eq(strutil.wrap("abcdef", 3), "abc\ndef")
	-- default width is 80
	local long = string.rep("word ", 20)
	local wrapped = strutil.wrap(long)
	eq(strutil.contains(wrapped, "\n"), true)
end

local function test_levenshtein()
	eq(strutil.levenshtein("", ""), 0)
	eq(strutil.levenshtein("same", "same"), 0)
	eq(strutil.levenshtein("abc", ""), 3)
	eq(strutil.levenshtein("", "abc"), 3)
	eq(strutil.levenshtein("kitten", "sitting"), 3)
	eq(strutil.levenshtein("sitting", "kitten"), 3)
	eq(strutil.levenshtein("flaw", "lawn"), 2)
	eq(strutil.levenshtein("café", "cafe"), 1)
	eq(strutil.levenshtein("naïve", "naive"), 1)
	eq(strutil.levenshtein("こんにちは", "こんばんは"), 2)
end

local function test_template()
	eq(strutil.template("Hello, {{name}}!", { name = "world" }), "Hello, world!")
	eq(strutil.template("{{ greeting }}, {{ name }}!", { greeting = "Hi", name = "Lua" }), "Hi, Lua!")
	eq(strutil.template("{{user.name}} <{{user.role}}>", { user = { name = "ada", role = "admin" } }), "ada <admin>")
	eq(strutil.template("{{a.b}}", { ["a.b"] = "flat" }), "flat")
	eq(strutil.template("{{known}} and {{missing}}", { known = "yes" }), "yes and {{missing}}")
	eq(strutil.template("ok={{ok}}, n={{n}}", { ok = false, n = 0 }), "ok=false, n=0")
	eq(strutil.template("rate: {{pct}}", { pct = "100%" }), "rate: 100%")
	eq(strutil.template("{{}} stays", {}), "{{}} stays")
	eq(strutil.template("", { a = 1 }), "")
	eq(strutil.template("{{x}}"), "{{x}}")
end

local function test_dedent()
	local block = [[
		line one
			line two
		line three
	]]
	-- Note: trailing line has one tab (no non-whitespace) so it becomes ""
	eq(strutil.dedent(block), "line one\n\tline two\nline three\n")

	eq(strutil.dedent("    alpha\n      beta\n\n    gamma"), "alpha\n  beta\n\ngamma")
	eq(strutil.dedent("    alpha\n  \n    beta"), "alpha\n\nbeta")
	eq(strutil.dedent("no_indent\n    indented"), "no_indent\n    indented")
	eq(strutil.dedent("\tfoo\n\t  bar"), "foo\n  bar")
	eq(strutil.dedent("    single"), "single")
	eq(strutil.dedent("   \n   "), "\n")
	eq(strutil.dedent(""), "")
	eq(strutil.dedent("  a\r\n  b"), "a\nb")
end

run("trim", test_trim)
run("split", test_split)
run("join", test_join)
run("starts_with / ends_with", test_starts_ends_with)
run("contains", test_contains)
run("pad_left / pad_right", test_padding)
run("capitalize", test_capitalize)
run("is_empty", test_is_empty)
run("escape_pattern", test_escape_pattern)
run("slugify", test_slugify)
run("camel_case / snake_case / kebab_case", test_case_conversions)
run("truncate", test_truncate)
run("wrap", test_wrap)
run("levenshtein", test_levenshtein)
run("template", test_template)
run("dedent", test_dedent)

print(string.format("\n%d suites, %d checks passed", suites, checks))
