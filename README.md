<div align="center">
  <img src="logo.png" alt="strutil.lua logo" width="110" />
  <h1>strutil.lua</h1>
  <p>Zero-dependency string helpers for Lua 5.1+, LuaJIT, and Luau in a single drop-in module.</p>

  <p>
    <a href="https://github.com/Hinikaa/strutil.lua/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/Hinikaa/strutil.lua/ci.yml?branch=main&style=flat-square&logo=github&label=CI" alt="CI" /></a>
    <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-7dcfff?style=flat-square" alt="License: MIT" /></a>
    <img src="https://img.shields.io/badge/Lua-5.1%2B%20%7C%20Luau-7aa2f7?style=flat-square&logo=lua&logoColor=white" alt="Lua 5.1+ | Luau" />
    <img src="https://img.shields.io/badge/dependencies-zero-9ece6a?style=flat-square" alt="Zero Dependencies" />
  </p>

  <img src="demo.gif" alt="strutil.lua demo" />
</div>

## What is strutil.lua?

`strutil.lua` is the handful of string operations almost every Lua codebase ends up re-implementing once it grows past a couple of files. It ships as a single file with pure Lua 5.1 semantics—no C modules, no LuaRocks scaffolding required, and no Luau-only syntax that breaks standard Lua VMs.

Whether you need whitespace trimming, case conversion (`camel_case`, `snake_case`, `kebab_case`), URL slugification, plain-text pattern escaping, word wrapping, multiline `dedent`, `{{key}}` template interpolation, or UTF-8-aware Levenshtein edit distance, everything lives in one module you can vendor directly.

## Install

Copy [`strutil.lua`](strutil.lua) into your project's module path (or add the repo as a submodule) and `require` it:

```bash
curl -fsSLO https://raw.githubusercontent.com/Hinikaa/strutil.lua/main/strutil.lua
```

To run the included test suite locally under both Lua 5.1 and LuaJIT:

```bash
git clone https://github.com/Hinikaa/strutil.lua.git
cd strutil.lua
make test
```

## Quick tour

```lua
local strutil = require("strutil")

-- Cleanup & checks
strutil.trim("  hello lua  ")                   --> "hello lua"
strutil.split("a,b,c", ",")                     --> {"a", "b", "c"}
strutil.join({"a", "b", "c"}, " / ")            --> "a / b / c"
strutil.contains("cost: $5.00", "$5.00")        --> true
strutil.escape_pattern("$5.00 (100%)")          --> "%$5%.00 %(100%%%)"

-- Case conversion & slugs
strutil.slugify("Café & Crème Brûlée!")         --> "cafe-creme-brulee"
strutil.camel_case("parseHTMLString")           --> "parseHtmlString"
strutil.snake_case("HTTPServer")                --> "http_server"
strutil.kebab_case("helloWorld")                --> "hello-world"

-- Formatting & templates
strutil.pad_left("7", 3, "0")                   --> "007"
strutil.truncate("Hello, world!", 10)           --> "Hello, ..."
strutil.wrap("the quick brown fox jumps", 12)   --> "the quick\nbrown fox\njumps"
strutil.dedent("    alpha\n      beta\n    gamma")
--> "alpha\n  beta\ngamma"

strutil.template("Hi {{user.name}}, {{n}} msgs", {
  user = { name = "ada" },
  n = 3,
})                                              --> "Hi ada, 3 msgs"

-- Fuzzy matching
strutil.levenshtein("kitten", "sitting")        --> 3
```

## API reference

| Function | Signature | Description |
| :--- | :--- | :--- |
| `trim` | `trim(s)` | Strip leading and trailing whitespace (`%s`). |
| `split` | `split(s, sep?)` | Split `s` on separator pattern (default `%s`), skipping empty fields between consecutive separators. |
| `join` | `join(parts, sep?)` | Concatenate array `parts` with `sep` (default `""`). |
| `starts_with` | `starts_with(s, prefix)` | Literal prefix check. |
| `ends_with` | `ends_with(s, suffix)` | Literal suffix check (`""` always returns `true`). |
| `contains` | `contains(s, needle)` | Plain-text substring check (pattern magic characters are matched literally). |
| `pad_left` | `pad_left(s, width, char?)` | Left-pad `s` to `width` bytes using `char` (default `" "`). |
| `pad_right` | `pad_right(s, width, char?)` | Right-pad `s` to `width` bytes using `char` (default `" "`). |
| `capitalize` | `capitalize(s)` | Uppercase the first byte of `s`, leaving the rest unchanged. |
| `is_empty` | `is_empty(s?)` | Return `true` if `s` is `nil` or contains only whitespace. |
| `escape_pattern` | `escape_pattern(s)` | Escape all 12 Lua pattern magic characters (`^$()%.[]*+-?`). |
| `slugify` | `slugify(s, sep?)` | Transliterate common Latin accents, lowercase, and join alphanumeric runs with `sep` (default `"-"`). |
| `camel_case` | `camel_case(s)` | Convert words/acronyms/delimiters to `camelCase`. |
| `snake_case` | `snake_case(s)` | Convert words/acronyms/delimiters to `snake_case`. |
| `kebab_case` | `kebab_case(s)` | Convert words/acronyms/delimiters to `kebab-case`. |
| `truncate` | `truncate(s, max_len, suffix?)` | Clamp `s` to at most `max_len` bytes, appending `suffix` (default `"..."`) when truncated. |
| `wrap` | `wrap(s, width?)` | Word-wrap `s` to `width` columns (default `80`), preserving blank lines and hard-splitting overlong words. |
| `levenshtein` | `levenshtein(a, b)` | Compute UTF-8 codepoint edit distance between `a` and `b`. |
| `template` | `template(tmpl, vars?)` | Interpolate `{{key}}` and dotted `{{user.name}}` keys from `vars`, leaving missing keys untouched. |
| `dedent` | `dedent(s)` | Remove common leading spaces/tabs across non-blank lines; normalize whitespace-only lines to `""`. |

## What strutil.lua doesn't do

- **Full Unicode segmentation or locale collation**: Lua 5.1 ships without `utf8`, so `pad_left`, `pad_right`, `truncate`, `wrap`, and `capitalize` operate on bytes, and `slugify` only transliterates common Latin-1 accented characters (`\195\128`–`\195\191`). Only `levenshtein` decodes UTF-8 codepoints.
- **CSV / RFC-4180 parsing**: `split("a,,b", ",")` skips empty fields (`{"a", "b"}`) by design (`[^sep]+`), making it great for tokens and whitespace rather than quoted records.
- **Logic-bearing templating**: `template` does `{{key}}` / `{{a.b}}` value substitution only—no loops, conditionals, or HTML escaping.
- **Monkey-patching `string`**: Everything is returned in the `strutil` table; global metatables are never touched.

## How it compares

| Feature | `strutil.lua` | Penlight (`pl.stringx`) | Lume |
| :--- | :---: | :---: | :---: |
| Single file, zero deps | Yes | No (multi-module) | Yes |
| Lua 5.1 + LuaJIT + Luau safe | Yes | Partial (LuaFileSystem / `pl.utils`) | Mostly |
| `slugify`, `camel`/`snake`/`kebab` | Yes | No | No |
| `levenshtein` & `template` | Yes | `dedent` only | `format` only |
| `escape_pattern` & `wrap` | Yes | Yes | `wordwrap` only |
| Mutates global `string` | Never | Optional | Never |

## Under the hood

- **Portable Lua 5.1 subset**: Avoids Lua 5.2+ (`goto`, `table.pack`, `utf8`) and Luau-only type annotations so the exact same file loads cleanly in Lua 5.1, Lua 5.2–5.4, LuaJIT, and Roblox Luau.
- **Locale-independent word splitting**: `camel_case`, `snake_case`, and `kebab_case` split on explicit ASCII ranges (`[a-z0-9]`, `[A-Z]`, `[A-Za-z0-9]+`) rather than `%w`/`%l`/`%u`, preventing `LC_CTYPE` surprises across hosts.
- **O(min(n, m)) edit distance**: `levenshtein` decodes UTF-8 codepoints (falling back to raw bytes on invalid sequences) and maintains a single 1D DP row sized to the shorter string.
- **Longest common whitespace prefix**: `dedent` inspects only lines with non-whitespace characters, computes their shared space/tab prefix byte-by-byte so mixed tabs and spaces are never silently corrupted, and clears whitespace-only lines.

## License

MIT — see [LICENSE](LICENSE).
