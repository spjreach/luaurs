-- tostring(x) feeding a concatenation: a number is passed through to the
-- concatenation (lvmload fuse_tostring_concat). Output must match C++.
local vals = {0, -0, 1, -1, 1.5, -2.25, 1e15, 2^53, 2^53 + 2, 2^63, -2^63, 1e300, 1e-300, 0.1, 1/3, math.huge, -math.huge, 0/0, 123456789012, 5e-324}
local out = {}
for _, v in vals do
    local s = "v=" .. tostring(v)
    local k = 3
    local t = "a" .. tostring(v) .. ":" .. tostring(k) .. "|" .. tostring(2.5)
    local u = tostring(v) .. tostring(v)
    local e = tostring(v) .. ""
    out[#out + 1] = s .. " " .. t .. " " .. u .. " " .. e .. " " .. type(e)
end
for i = 1, 200 do
    out[#out + 1] = "Luau_" .. tostring(i * 7 - 300)
end
-- non-numbers still go through tostring
local mt = setmetatable({}, {__tostring = function() return "OBJ" end})
out[#out + 1] = "x" .. tostring(mt) .. tostring(nil) .. tostring(true) .. tostring("str")
local cc = setmetatable({}, {__concat = function(a, b) return "CC(" .. type(a) .. "," .. type(b) .. ")" end, __tostring = function() return "T" end})
local n = 42
-- a local operand: not fused (its type is unknown), __concat sees a string
out[#out + 1] = tostring(n) .. cc
out[#out + 1] = cc .. tostring(n)
local p = "p"
out[#out + 1] = p .. tostring(n)
-- integers
out[#out + 1] = "i" .. tostring(n // 1)
-- in a loop, both JITs
local acc = 0
for i = 1, 5000 do
    local s = "k" .. tostring(i) .. "=" .. tostring(i * 0.5)
    acc += #s
end
out[#out + 1] = tostring(acc)
-- errors name the same operand
print(pcall(function() return "a" .. tostring(1) .. {} end))
print(pcall(function() local t = {} return tostring(1) .. t.x end))
print(table.concat(out, "\n"))
