-- Enabled by the conformance harness (LuaursEnum, with LuaursMatch and
-- LuaursIfLet), like luaurs_match.luau.
enum Shape { Circle(r), Rect(w, h), Empty }

local function area(s)
    return match s
        when Shape.Circle(r) then 3 * r * r
        when Shape.Rect(w, h) if w == h then -(w * h)
        when Shape.Rect(w, h) then w * h
        when Shape.Empty then 0
        else "not a shape"
    end
end

assert(area(Shape.Circle(2)) == 12)
assert(area(Shape.Rect(2, 3)) == 6)
assert(area(Shape.Rect(2, 2)) == -4)
assert(area(Shape.Empty) == 0)
assert(area(5) == "not a shape")
assert(area({}) == "not a shape")
assert(area({ tag = "Other.Circle", 1 }) == "not a shape")

-- values: frozen, payload by position and by name
local r = Shape.Rect(4, 5)
assert(r.tag == "Shape.Rect" and r.w == 4 and r.h == 5 and r[1] == 4 and r[2] == 5)
assert(table.isfrozen(r) and table.isfrozen(Shape) and table.isfrozen(Shape.Empty))
assert(Shape.Empty.tag == "Shape.Empty" and Shape.Empty == Shape.Empty)
assert(not pcall(function() r.w = 1 end))
assert(not pcall(function() Shape.Other = 1 end))

-- constructors check their argument count
local ok, err = pcall(Shape.Circle)
assert(not ok and err:find("Shape.Circle expects 1 value, got 0", 1, true))
ok, err = pcall(Shape.Rect, 1, 2, 3)
assert(not ok and err:find("Shape.Rect expects 2 values, got 3", 1, true))

-- nil payloads, nested patterns and literals inside payloads
enum Opt { Some(value), None }
local function get(o)
    match o
        when Opt.Some(Opt.Some(v)) then return "nested", v
        when Opt.Some(0) then return "zero"
        when Opt.Some(v) then return v
        when Opt.None then return "none"
    end
    return "no match"
end
assert(get(Opt.Some(7)) == 7)
assert(get(Opt.None) == "none")
assert(get(Opt.Some(nil)) == nil)
assert(get(Opt.Some(0)) == "zero")
local a, b = get(Opt.Some(Opt.Some("x")))
assert(a == "nested" and b == "x")
assert(get(Shape.Empty) == "no match")

-- if let, and a variant without fields named alone
if let Opt.Some(x) = Opt.Some(42) then assert(x == 42) else error("if let") end
if let Shape.Circle = Shape.Circle(1) then else error("tag only") end

-- in loops, as an upvalue
local hits = 0
for i = 1, 300 do
    local v = if i % 3 == 0 then Opt.None else Opt.Some(i)
    hits += match v when Opt.Some(n) then n % 2 when Opt.None then 10 end
end
assert(hits == 1100)
local function make() return function(v) return match v when Shape.Circle(r) then r else -1 end end end
assert(make()(Shape.Circle(9)) == 9)

-- `enum` stays a name
local enum = 5
assert(enum == 5)
enum = { x = 1 }
assert(enum.x == 1)
local t = { enum = 2 }
assert(t.enum == 2)

return "OK"
