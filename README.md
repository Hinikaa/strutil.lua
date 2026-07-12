# strutil.lua

Small string-helper library. Plain Lua 5.1-compatible (also runs fine
under Luau), no dependencies.

## Overview

The handful of string operations every Lua codebase ends up rewriting
once it grows past a few files: `trim`, `split`, `join`, `starts_with`,
`ends_with`, `contains`, `pad_left`, `pad_right`, `capitalize`,
`is_empty`.

## Usage

```lua
local strutil = require("strutil")

strutil.trim("  hello  ")              --> "hello"
strutil.split("a,b,c", ",")            --> {"a", "b", "c"}
strutil.join({"a", "b", "c"}, ", ")    --> "a, b, c"
strutil.starts_with("hello world", "hello")  --> true
strutil.pad_left("7", 3, "0")          --> "007"
strutil.capitalize("hello")            --> "Hello"
strutil.is_empty("   ")                --> true
```

## Notes

- `split` skips empty fields between consecutive separators (splitting
  `"a,,b"` on `,` gives `{"a", "b"}`, not `{"a", "", "b"}`) -- the pattern
  behind it (`[^sep]+`) requires at least one character per field. This
  matches how most simple whitespace-splitting use cases actually want it
  to behave; it isn't a CSV parser.
- `contains` does a plain substring search, not a Lua pattern match -- a
  needle containing pattern-magic characters like `$` or `.` is treated
  literally.

## License

MIT, see `LICENSE`.
