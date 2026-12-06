-- More deoptimization and fallback paths: things a hot loop has specialized
-- for change under it (metatables, metamethods, frozen tables, replaced
-- methods, array layout, number ranges, errors). Every mode must print the
-- same as the interpreter.

local function errmsg(f, ...)
  local ok, err = pcall(f, ...)
  if ok then return "ok" end
  return (tostring(err):gsub("^.-:%d+: ", ""))
end

-- a metatable appears, changes and goes away while a loop indexes the table
do
  local t = { 1, 2, 3 }
  local out = {}
  for i = 1, 300 do
    if i == 100 then setmetatable(t, { __index = function(_, k) return k * 10 end }) end
    if i == 200 then setmetatable(t, { __index = { [4] = "four", [5] = "five" } }) end
    if i == 250 then setmetatable(t, nil) end
    local v = t[(i % 5) + 1]
    if i % 25 == 3 or i % 25 == 4 then out[#out + 1] = tostring(v) end
  end
  print("index", table.concat(out, ","))
end

-- __newindex added mid-loop: writes to absent keys go to it
do
  local log = {}
  local t = {}
  local mt = { __newindex = function(tt, k, v) log[#log + 1] = k; rawset(tt, k, v * 2) end }
  for i = 1, 300 do
    if i == 150 then setmetatable(t, mt) end
    t[i] = i
  end
  print("newindex", #log, log[1], log[#log], t[149], t[150], t[300])
end

-- arithmetic and comparison metamethods appear on values the loop has seen
-- as numbers
do
  local V = {}
  V.__add = function(a, b) return setmetatable({ v = (type(a) == "table" and a.v or a) + (type(b) == "table" and b.v or b) }, V) end
  V.__lt = function(a, b) return a.v < b.v end
  local limit = setmetatable({ v = 300 }, V)
  V.__len = function(a) return a.v end
  V.__eq = function(a, b) return a.v == b.v end
  local acc, lt, len, eq = 0, 0, 0, 0
  for i = 1, 400 do
    local x = i
    if i > 200 then x = setmetatable({ v = i }, V) end
    acc = acc + x
    if (type(x) == "table" and x < limit) or (type(x) == "number" and x < 300) then lt = lt + 1 end
    if i > 200 then
      len = len + #x
      if x == setmetatable({ v = i }, V) then eq = eq + 1 end
    end
    if type(acc) == "table" then acc = acc.v end
  end
  print("arith", acc, lt, len, eq)
end

-- table.freeze while a loop writes: the write after the freeze errors
do
  local t = {}
  local function fill(n, freezeAt)
    for i = 1, n do
      if i == freezeAt then table.freeze(t) end
      t[i] = i
    end
  end
  print("freeze", errmsg(fill, 300, 200), #t, table.isfrozen(t))
end

-- the array shrinks and grows under a loop that reads it
do
  local t = {}
  for i = 1, 100 do t[i] = i end
  local s = 0
  for i = 1, 400 do
    if i == 150 then for k = 100, 51, -1 do t[k] = nil end end
    if i == 250 then for k = 1, 200 do t[k] = k * 3 end end
    if i == 300 then t = { "a", "b" } end
    local v = t[(i % 100) + 1]
    if type(v) == "number" then s = s + v elseif v ~= nil then s = s + #v end
  end
  print("shrink", s, #t)
end

-- a method replaced mid-loop (inlined calls must see the new one)
do
  local obj = { n = 0 }
  function obj:step(k) self.n = self.n + k end
  for i = 1, 300 do
    if i == 120 then function obj:step(k) self.n = self.n - k * 2 end end
    if i == 240 then obj.step = function(self, k) self.n = self.n + 0.5 end end
    obj:step(i)
  end
  print("method", obj.n)
end

-- a function value changes kind: Lua function, C function, callable table
do
  local f = function(x) return x + 1 end
  local s = 0
  for i = 1, 300 do
    if i == 100 then f = math.abs end
    if i == 200 then f = setmetatable({}, { __call = function(_, x) return x * 2 end }) end
    s = s + f(i - 150)
  end
  print("callee", s)
end

-- numbers past 2^53, infinities and NaN in a loop specialized for integers
do
  local x = 2 ^ 53 - 20
  local out = {}
  for i = 1, 60 do
    x = x + 1
    if i == 40 then x = x * 2 end
    if i == 50 then x = math.huge end
    if i == 55 then x = 0 / 0 end
    if i % 10 == 0 then out[#out + 1] = string.format("%.17g", x) end
  end
  print("range", table.concat(out, ","))
  local k = 0
  for i = 2 ^ 53 - 5, 2 ^ 53 + 5 do k = k + 1 if k > 30 then break end end
  print("forrange", k)
end

-- an error thrown from inside a hot loop, then the loop runs again
do
  local function walk(t, n)
    local s = 0
    for i = 1, n do s = s + t[i] end
    return s
  end
  local t = {}
  for i = 1, 300 do t[i] = i end
  print("err1", walk(t, 300))
  t[150] = "x"
  print("err2", errmsg(walk, t, 300))
  t[150] = 150
  print("err3", walk(t, 300))
  t[150] = nil
  print("err4", errmsg(walk, t, 300))
end

-- a string that looks like a number where the loop saw numbers
do
  local s = 0
  for i = 1, 300 do
    local v = i
    if i % 50 == 0 then v = tostring(i) end
    s = s + v
  end
  print("coerce", s, errmsg(function() local a = 0 for i = 1, 100 do a = a + (i == 80 and "q" or i) end return a end))
end
