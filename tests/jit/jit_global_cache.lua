-- GETGLOBAL / SETGLOBAL node caches (method JIT): many globals (past the
-- bytecode's 8-bit slot hint), updates, deletion, rehash, metatables on
-- the environment, a frozen environment. Output must match C++.
local ENV = setmetatable({}, {__index = _G})
ENV.ENV = ENV
local function main()
for i = 1, 600 do
    ENV["g" .. i] = i
end
G1, G2, G3 = 1, 2, 3
local function sum(n)
    local s = 0
    for _ = 1, n do
        s += G1 + G2 + G3
        G1 = G1 + 1
        G3 = G2
    end
    return s
end
print(sum(1000), G1, G2, G3)
-- delete and re-add (value nil: the node stays, the cache must miss)
G2 = nil
print(pcall(sum, 10))
G2 = 5
print(sum(100), G1, G2, G3)
-- rehash the environment between runs
for i = 601, 3000 do
    ENV["h" .. i] = i
end
print(sum(100), G1, G2, G3)
for i = 601, 3000 do
    ENV["h" .. i] = nil
end
collectgarbage()
print(sum(100), G1, G2, G3)
-- globals read through __index and written through __newindex
local log = {}
local env = setmetatable({}, {
    __index = function(_, k) log[#log + 1] = "get " .. k return 7 end,
    __newindex = function(t, k, v) log[#log + 1] = "set " .. k .. "=" .. tostring(v) rawset(t, k, v) end,
})
local function f()
    local s = 0
    for _ = 1, 50 do
        s += MISSING
        NEWG = s
        s += NEWG
    end
    return s
end
setfenv(f, env)
print(f(), #log, log[1], log[2], log[#log])
-- a frozen environment: SETGLOBAL errors, GETGLOBAL works
local fenv = table.freeze({A = 1, B = 2})
local function g()
    local s = 0
    for _ = 1, 20 do s += A + B end
    return s
end
setfenv(g, fenv)
print(g())
local function h() A = 3 end
setfenv(h, fenv)
print(pcall(h))
-- the same function with two environments
local function k() return KEY end
local e1, e2 = {KEY = "one"}, {KEY = "two"}
local out = {}
for i = 1, 40 do
    setfenv(k, if i % 2 == 0 then e1 else e2)
    out[#out + 1] = k()
end
print(table.concat(out, ","))
-- a global table value: GC barrier on store
for i = 1, 2000 do
    TBL = {i}
    if i % 500 == 0 then collectgarbage() end
end
print(TBL[1], g300, g599)
end
setfenv(main, ENV)
main()
