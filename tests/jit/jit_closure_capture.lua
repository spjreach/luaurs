-- value, reference and upvalue captures, DUPCLOSURE, closures in loops
local fs = {}
for i = 1, 5 do fs[i] = function() return i end end
local s = 0 for i = 1, 5 do s += fs[i]() end
assert(s == 15)
local x = 1
local function inc() x += 1 return x end
assert(inc() == 2 and inc() == 3 and x == 3)
local function outer(a)
    local b = a * 2
    return function(c) return function() return a + b + c end end
end
assert(outer(1)(10)() == 13)
local acc = {}
for i = 1, 100 do
    local v = i
    acc[#acc + 1] = function() v += 1 return v end
end
assert(acc[1]() == 2 and acc[1]() == 3 and acc[100]() == 101)
local k = 7
local g = {}
for i = 1, 3 do g[i] = function() return k end end
assert(g[1]() == 7 and g[3]() == 7)
for i = 1, 200000 do local f = function() return i end assert(f() == i) end
local ok, e = pcall(function() local t = nil local f = function() return t.x end return f() end)
assert(not ok and e:find("attempt to index nil"))
print("closures OK")
local function work()
    local x, f = 0, nil
    for i = 1, 3000000 do
        f = function() return i end
        x += i * 0.5
        x -= i * 0.25
        x += math.sqrt(i)
        x += (i % 7) * 1.5
    end
    return x, f
end
local function cb(list)
    local s = 0
    for i = 1, 2000000 do
        local v = list[(i % 100) + 1]
        s += v * 2 + 1
        local g = function() return v end
        s += v % 3
    end
    return s
end
local list = {} for i = 1, 100 do list[i] = i end
local t = os.clock() work() print("closure + arithmetic", math.floor(work()))
t = os.clock() cb(list) print("closure + table reads", cb(list))
