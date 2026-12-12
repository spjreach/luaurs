-- Enabled by the conformance harness (LuaursRanges), like luaurs_match.luau.
local function collect(f)
    local out = {}
    f(function(v) out[#out + 1] = v end)
    return table.concat(out, ",")
end

assert(collect(function(put) for i in 1..=5 do put(i) end end) == "1,2,3,4,5")
assert(collect(function(put) for i in 0..5 do put(i) end end) == "0,1,2,3,4")
assert(collect(function(put) for i in 5..5 do put(i) end end) == "")
assert(collect(function(put) for i in 5..=5 do put(i) end end) == "5")
assert(collect(function(put) for i in 3..=1 do put(i) end end) == "")

-- bounds are expressions, evaluated once, before the loop variable exists
local n, calls = 4, 0
local function lim() calls += 1 return n end
assert(collect(function(put) for i in 1..lim() do put(i) end end) == "1,2,3" and calls == 1)
local i = 10
assert(collect(function(put) for i in i - 8..=i - 6 do put(i) end end) == "2,3,4")
assert(i == 10)
assert(collect(function(put) for k in -2..=2 do put(k) end end) == "-2,-1,0,1,2")
assert(collect(function(put) for k in n * 2..n * 2 + 2 do put(k) end end) == "8,9")

-- break, nesting, closures capture a fresh variable per iteration
local fns = {}
for a in 1..=10 do
    if a > 3 then break end
    fns[a] = function() return a end
end
assert(#fns == 3 and fns[1]() == 1 and fns[3]() == 3)
local total = 0
for a in 1..=3 do for b in 0..a do total += b end end
assert(total == 0 + 1 + 3)

-- the usual numeric-for errors
assert(not pcall(function() for k in 1..=("x" :: any) do end end))

-- `..` outside this form is still concatenation
local s = ""
for _, v in ipairs({ "a" .. "b" }) do s = s .. v end
assert(s == "ab")
local t = { 1 .. 2 }
assert(t[1] == "12")

return "OK"
