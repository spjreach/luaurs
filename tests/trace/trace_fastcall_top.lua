-- A builtin called with the results of another call as its last
-- arguments (`table.insert(t, math.sin(i))`: the CALL takes its arguments up
-- to the stack top the inner call left). When the trace's inline version
-- exits (here: the array part is full), the exit must restore that top, or
-- the CALL sees the wrong number of arguments.
local t = {}
for i = 1, 100 do table.insert(t, math.sin(i)) end
print(#t, t[1] == math.sin(1), t[100] == math.sin(100))

local u = {}
for i = 1, 300 do table.insert(u, math.floor(i / 3)) end
print(#u, u[300])

local s = {}
for i = 1, 200 do table.insert(s, string.char(65 + i % 26)) end
print(#s, table.concat(s, "", 1, 10))

-- the same with select / unpack style multiple results
local m = {}
for i = 1, 200 do table.insert(m, select(2, i, i * 2)) end
print(#m, m[200])

local function two(i) return i, i + 1 end
local w = {}
for i = 1, 200 do w[#w + 1] = math.max(two(i)) end
print(#w, w[200])
