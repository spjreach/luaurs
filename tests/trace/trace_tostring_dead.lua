-- tostring with its result unused: dropped from traces for nil, booleans
-- and numbers (nothing can observe it), kept for tables (their __tostring runs) and
-- strings (an unsandboxed string metatable may get a __tostring).
local calls = 0
local mt = { __tostring = function() calls += 1; return "T" end }
local obj = setmetatable({}, mt)
for i = 1, 300 do
    tostring(i)
    tostring(nil)
    tostring(i % 2 == 0)
    tostring(obj)
end
assert(calls == 300, calls)
print("OK")
