-- A value loaded and then indexed as a table right away (`t[i][j]`): the
-- method JIT checks its type where it loads it and keeps the pointer in a
-- register. Rows that stop being tables (bail), rows with metatables,
-- MOVE before the read, and writes through another alias.
local function grid(w, h)
  local g = {}
  for y = 1, h do
    local row = {}
    for x = 1, w do row[x] = (x * 7 + y * 3) % 5 end
    g[y] = row
  end
  return g
end

local function sum(g, h, w)
  local s = 0
  for y = 1, h do
    for x = 1, w do s = s + g[y][x] end
  end
  return s
end

local g = grid(20, 20)
for r = 1, 200 do assert(sum(g, 20, 20) == 800) end
print("sum", sum(g, 20, 20))

-- a row that is no longer a table: the error must be the interpreter's
for _, bad in ipairs({"str", 42, false}) do
  local g2 = grid(10, 10)
  g2[7] = bad
  print(pcall(sum, g2, 10, 10))
end
local g3 = grid(10, 10)
g3[5] = nil
print(pcall(sum, g3, 10, 10))

-- rows with __index (missing cells read through the metatable)
local mt = {__index = function(t, k) return 100 end}
local g4 = grid(10, 10)
for y = 1, 10 do setmetatable(g4[y], mt) end
for y = 1, 10 do g4[y][3] = nil end
print("meta", sum(g4, 10, 10))

-- MOVE then GETTABLE (the copy is indexed right away)
local function viaMove(g, n)
  local s = 0
  for i = 1, n do
    local row = g[i]
    local r2 = row
    s = s + r2[1] + r2[n]
  end
  return s
end
for r = 1, 300 do viaMove(g, 20) end
print("move", viaMove(g, 20))

-- writes through an alias between reads of the same row
local function alias(g, n)
  local s = 0
  for i = 1, n do
    local a = g[i]
    s = s + g[i][1]
    a[1] = a[1] + 1
    s = s + g[i][1]
  end
  return s
end
for r = 1, 100 do alias(g, 20) end
print("alias", alias(g, 20))

-- the row table replaced while iterating
local function swap(g, n)
  local s = 0
  for i = 1, n do
    s = s + g[i][2]
    if i % 4 == 0 then g[i] = {9, 9, 9} end
    s = s + g[i][2]
  end
  return s
end
for r = 1, 50 do swap(grid(20, 20), 20) end
print("swap", swap(grid(20, 20), 20))
