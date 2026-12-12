-- Enabled by the conformance harness (LuaursTry), like luaurs_match.luau.
local function parse(s)
    local n = tonumber(s)
    if n == nil then return nil, "not a number: " .. s end
    return n
end

local function sum(a, b)
    local x = parse(a)?
    local y = parse(b)?
    return x + y
end
assert(sum("1", "2") == 3)
local v, err = sum("1", "q")
assert(v == nil and err == "not a number: q")
v, err = sum("z", "2")
assert(v == nil and err == "not a number: z")

-- results beyond the first are dropped on success; false is not nil
local function two() return 1, 2 end
local function f() local a = two()? return a end
assert(select("#", f()) == 1 and f() == 1)
local function no() return false, "kept going" end
local function g() local a = no()? return "reached", a end
local r1, r2 = g()
assert(r1 == "reached" and r2 == false)

-- any expression, in any position
local function h(t) return t.field? .. "!" end
assert(h({ field = "x" }) == "x!")
local a1, a2 = h({})
assert(a1 == nil and a2 == nil)
local function nested(t) return (t.inner?).value? end
assert(nested({ inner = { value = 5 } }) == 5 and nested({ inner = {} }) == nil and nested({}) == nil)

-- inside loops and with upvalues: an early return closes captured locals
local captured
local function loop(list)
    local total = 0
    for _, s in ipairs(list) do
        local cell = 0
        captured = function() return cell end
        cell = parse(s)?
        total += cell
    end
    return total
end
assert(loop({ "1", "2", "3" }) == 6)
local lv, lerr = loop({ "1", "oops", "3" })
assert(lv == nil and lerr == "not a number: oops" and captured() == 0)

-- small functions that the compiler inlines at -O2 return from themselves only
local function inner(s) local n = parse(s)? return n * 10 end
local function outer(s) local m, e = inner(s) return m, e, "after" end
local o1, o2, o3 = outer("4")
assert(o1 == 40 and o2 == nil and o3 == "after")
o1, o2, o3 = outer("w")
assert(o1 == nil and o2 == "not a number: w" and o3 == "after")
local function single(s) return (inner(s)) end
assert(single("2") == 20 and single("x") == nil)

-- `?` in a method call chain and with varargs
local obj = { get = function(self, k) return self[k], "missing " .. k end, a = 1 }
local function m(k) return obj:get(k)? end
assert(m("a") == 1)
local mv, me = m("b")
assert(mv == nil and me == "missing b")
local function va(...) local x = (...)? return x end
assert(va(3) == 3 and va(nil) == nil)

return "OK"
