-- A numeric for loop's index kept as an exact integer in a register
-- across iterations (method JIT): ranges it must not take, the index after
-- the loop, bails mid-loop and re-entry at the loop's end.

local t = {}
for i = 1, 300 do t[i] = i * 2 end

local function sum(a, b, step)
  local s = 0
  for i = a, b, step do
    local v = t[i]
    if v then s = s + v else s = s + 0.5 end
  end
  return s
end
for _ = 1, 4 do sum(1, 300, 1) end
print("up", sum(1, 300, 1), sum(5, 250, 3), sum(1, 300.5, 1), sum(1, 299.99, 2))
print("down", sum(300, 1, -1), sum(300, 5, -7), sum(10, -10, -1), sum(3, -3, -2))
print("cross", sum(-10, 10, 1), sum(-5, 300, 5), sum(0, 3, 1))
print("big", sum(2 ^ 31 - 3, 2 ^ 31 + 3, 1), sum(2 ^ 31 + 5, 2 ^ 31 - 5, -1), sum(2 ^ 40, 2 ^ 40 + 2, 1))
print("frac", sum(0.5, 10.5, 1), sum(1.25, 20, 2))

-- the index as a number in arithmetic, a string and a key
local function mixed(n)
  local acc, keys = 0, {}
  for i = 1, n do
    acc = acc + i * 0.5 + t[i % 300 + 1]
    if i % 97 == 0 then keys[#keys + 1] = tostring(i) .. ":" .. (i / 3) end
  end
  return acc, table.concat(keys, ",")
end
print("mixed", mixed(1000))

-- a bail in the body every so often (the interpreter runs the rest of
-- that iteration, then native code is entered at FORNLOOP again)
local function bails(n)
  local s = 0
  local u = { 1, 2, 3, 4, 5 }
  for i = 1, n do
    local v = u[i % 5 + 1]
    if i % 37 == 0 then u[i % 5 + 1] = "x" end
    if type(v) == "string" then s = s + #v; u[i % 5 + 1] = i else s = s + v end
  end
  return s
end
for _ = 1, 3 do bails(200) end
print("bails", bails(200), bails(5000))

-- nested loops: both indices carried, inner index used to index rows
local function nested(n)
  local m = {}
  for i = 1, n do
    m[i] = {}
    for j = 1, n do m[i][j] = i * j end
  end
  local s = 0
  for i = 1, n do
    local row = m[i]
    for j = n, 1, -1 do s = s + row[j] * j end
  end
  return s
end
print("nested", nested(10), nested(60))

-- after the loop the index variable isn't visible, but values computed from
-- it are; a loop that never runs; a loop of one iteration
local function edges()
  local last
  for i = 1, 10 do last = t[i] end
  local never = 0
  for i = 10, 1 do never = never + t[i] end
  local once = 0
  for i = 7, 7 do once = t[i] end
  return last, never, once
end
for _ = 1, 3 do edges() end
print("edges", edges())
