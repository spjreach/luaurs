-- GETGLOBAL in big global tables (slots past the 8-bit cache), with
-- globals removed, re-added, the table rehashed and _G given an __index
local env = getfenv(1)
for i = 1, 600 do env["g" .. i] = i end
g_last = 0
local function sum()
    local s = 0
    s = s + g1 + g37 + g250 + g300 + g451 + g599 + g600
    return s
end
local t = 0
for k = 1, 2000 do t = t + sum() end
print("sum", t)

-- a global becomes nil: the cached slot must not return the old value
local function readg()
    return g451
end
for k = 1, 500 do readg() end
g451 = nil
print("after nil", readg())
g451 = "back"
print("after re-add", readg())

-- rehash (grow the table) while a function keeps reading globals
local function many() return g2 + g599 end
local acc = 0
for k = 1, 3000 do
    acc = acc + many()
    if k % 100 == 0 then for j = 1, 200 do env["h" .. k .. "_" .. j] = j end end
end
print("rehash", acc)

-- remove many globals (the table may shrink at the next rehash)
for k = 1, 3000, 100 do for j = 1, 200 do env["h" .. k .. "_" .. j] = nil end end
for i = 3, 598 do env["g" .. i] = nil end
collectgarbage()
for j = 1, 2000 do env["z" .. j] = j end
acc = 0
for k = 1, 1000 do acc = acc + many() end
print("shrink", acc)

-- absent globals with an __index on _G
local G = _G
setmetatable(env, { __index = function(_, k) local v = G[k] if v ~= nil then return v end return "idx:" .. k end })
local function missing() return g3 end
for k = 1, 300 do missing() end
print("index", missing())
g3 = 3
print("set", missing())
