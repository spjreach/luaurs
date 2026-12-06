-- Loop-carried tables and integers (kept in general-purpose registers
-- across iterations by the method JIT): their values, their stores, and
-- what happens when one changes type or identity.

-- two tables carried through an inner loop (LU-style row update)
local function rows(n)
  local a = {}
  for i = 1, n do
    a[i] = {}
    for j = 1, n do a[i][j] = (i * 7 + j * 3) % 11 + 0.5 end
  end
  for j = 1, n - 1 do
    for i = j + 1, n do
      local vi, vj = a[i], a[j]
      local e = vi[j] * 0.01
      for k = j + 1, n do vi[k] = vi[k] - e * vj[k] end
    end
  end
  local s = 0
  for i = 1, n do for j = 1, n do s = s + a[i][j] end end
  return s
end
print("rows", rows(12), rows(40))

-- integers carried: an accumulator and a mask
local function ints(n)
  local acc, mask = 0i, 255i
  for i = 1, n do
    acc = integer.add(acc, integer.band(integer.create(i), mask))
    if i % 100 == 0 then mask = integer.bor(mask, integer.lshift(1i, integer.create(i // 100 % 20 + 8))) end
  end
  return acc, mask
end
print("ints", ints(1000), ints(5000))

-- the carried table is swapped for another one inside the loop
local function swap(n)
  local t, u = { 1, 2, 3 }, { 10, 20, 30 }
  local s = 0
  for i = 1, n do
    s = s + t[i % 3 + 1]
    if i % 7 == 0 then t, u = u, t end
  end
  return s
end
print("swap", swap(100), swap(1001))

-- the carried table becomes something else (the loop leaves the plan and
-- the function is compiled again without carrying)
local function change(n, at)
  local t = { 5, 6, 7, 8 }
  local s = 0
  for i = 1, n do
    s = s + #t + (t[1] or 0)
    if i == at then t = "abcdef" end
    if i == at + 50 then t = { 1 } end
  end
  return s
end
for _ = 1, 3 do change(200, 1000) end
print("change", change(200, 1000), change(200, 120), change(300, 30))

-- an integer that turns into a number
local function intnum(n)
  local x = 1i
  local out = {}
  for i = 1, n do
    if typeof(x) == "integer" then x = integer.add(x, 2i) else x = x + 0.5 end
    if i == n // 2 then x = 3.25 end
    if i % (n // 4) == 0 then out[#out + 1] = tostring(x) end
  end
  return table.concat(out, ",")
end
for _ = 1, 3 do intnum(400) end
print("intnum", intnum(400), intnum(4000))

-- a carried table written through and grown inside the loop
local function grow(n)
  local t = {}
  local u = { 0 }
  for i = 1, n do
    t[#t + 1] = i
    u[1] = u[1] + #t
  end
  return #t, u[1]
end
print("grow", grow(10), grow(3000))
