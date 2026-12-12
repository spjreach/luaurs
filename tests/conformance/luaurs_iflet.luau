-- Enabled by the conformance harness (LuaursIfLet), like luaurs_match.luau.
local function shape(s)
    if let { kind = "circle", r = r } = s then
        return "circle " .. r
    elseif let { kind = "rect", w = w, h = h } = s then
        return "rect " .. w * h
    elseif s == nil then
        return "nil"
    else
        return "other"
    end
end
assert(shape({ kind = "circle", r = 2 }) == "circle 2")
assert(shape({ kind = "rect", w = 2, h = 3 }) == "rect 6")
assert(shape(nil) == "nil" and shape(5) == "other" and shape({ kind = "tri" }) == "other")

-- type tests, literals, alternatives, ranges
if let n: number = 42 then assert(n == 42) else error("number") end
if let s: string = 42 then error("string") end
local hit = false
if let 1, 2 = 2 then hit = true end
assert(hit)
hit = false
if let 1..=5 = 3 then hit = true end
assert(hit)

-- a failed match runs else; bindings are scoped to the then branch
local x = "outer"
if let { x = 1 } = { x = 2 } then error("bad") else assert(x == "outer") end
if let { x } = { "inner" } then assert(x == "inner") end
assert(x == "outer")

-- the value is evaluated once
local calls = 0
local function get() calls += 1 return { 1, 2 } end
if let { a, b } = get() then assert(a + b == 3) end
assert(calls == 1)

-- missing fields fail the match (as in match)
if let { y = y } = { x = 1 } then error("missing field matched") end

-- inside loops, with break and closures
local fns = {}
for i = 1, 5 do
    if let { v } = { i } then
        if v == 4 then break end
        fns[#fns + 1] = function() return v end
    end
end
assert(#fns == 3 and fns[1]() == 1 and fns[3]() == 3)

-- a plain `if` with a call named let still parses
local function let(v) return v end
if let(true) then hit = "call" end
assert(hit == "call")

return "OK"
