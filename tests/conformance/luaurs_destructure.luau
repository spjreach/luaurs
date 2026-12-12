-- Enabled by the conformance harness (LuaursDestructure), like luaurs_match.luau.

-- array parts, by position
local { a, b, c } = { 10, 20 }
assert(a == 10 and b == 20 and c == nil)

-- named fields, renamed
local point = { x = 3, y = 4 }
local { x = px, y = py } = point
assert(px == 3 and py == 4)

-- nesting, wildcards, mixed
local { name = n, inner = { v = deep } } = { name = "bob", inner = { v = 99 } }
assert(n == "bob" and deep == 99)
local { _, second, tag = t } = { 1, 2, tag = "t" }
assert(second == 2 and t == "t")

-- any expression on the right, evaluated once
local calls = 0
local function make() calls += 1 return { 7, 8 } end
local { f1, f2 } = make()
assert(f1 + f2 == 15 and calls == 1)

-- fresh locals per iteration (captured by closures)
local fns = {}
for i = 1, 3 do
    local { v } = { i * 2 }
    fns[i] = function() return v end
end
assert(fns[1]() == 2 and fns[2]() == 4 and fns[3]() == 6)

-- metamethods: fields are read with normal indexing
local proxy = setmetatable({}, { __index = function(_, k) return "idx:" .. tostring(k) end })
local { field = pf, p1 } = proxy
assert(pf == "idx:field" and p1 == "idx:1")

-- shadowing: the new locals hide outer ones after the statement
local s = "outer"
do
    local { s } = { "inner" }
    assert(s == "inner")
end
assert(s == "outer")

-- non-tables raise an error with the line
local ok, err = pcall(function() local { q } = 5 return q end)
assert(not ok and err:find("cannot destructure number", 1, true) and err:find(":%d+:"))
ok, err = pcall(function() local { q = { r } } = { q = "s" } return r end)
assert(not ok and err:find("cannot destructure string", 1, true))
ok, err = pcall(function() local { q } = nil return q end)
assert(not ok and err:find("cannot destructure nil", 1, true))

-- `local` still works normally, and `{` after `local` only starts a pattern
local plain1, plain2 = 1, 2
assert(plain1 + plain2 == 3)

return "OK"
