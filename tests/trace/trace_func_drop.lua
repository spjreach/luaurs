-- A recursive function whose function trace exits on most calls (the
-- paths after its first guard end in a recursive call with variable
-- results, which no side trace can follow): the trace is dropped while
-- calls of it are still on the stack, and the method JIT / interpreter
-- finish them.

local function ack(m, n)
  if m == 0 then return n + 1 end
  if n == 0 then return ack(m - 1, 1) end
  return ack(m - 1, ack(m, n - 1))
end
print("ack", ack(2, 3), ack(3, 4), ack(3, 6))

-- the same shape with a table argument and a string result
local function walk(t, d)
  if d == 0 then return t.v end
  if t.v % 2 == 0 then return walk({ v = t.v + 1 }, d - 1) end
  return walk({ v = walk({ v = t.v * 3 }, d - 1) }, d - 1) .. ""
end
local acc = {}
for i = 1, 40 do acc[#acc + 1] = walk({ v = i }, 6) end
print("walk", table.concat(acc, ","))

-- after the drop the function still recurses fine, also with errors
local function depth(n)
  if n == 0 then error("bottom") end
  if n % 3 == 0 then return depth(n - 1) end
  return (depth(n - 1))
end
for _, n in ipairs({ 5, 40, 300 }) do
  local ok, e = pcall(depth, n)
  print("depth", n, ok, (tostring(e):gsub("^.-:%d+: ", "")))
end
print("ack again", ack(2, 10), ack(3, 3))
