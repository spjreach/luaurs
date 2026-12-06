local t = {} for i = 1, 64 do t[i] = i end
local function inner(k) local s = 0 local i = 1 while i <= k do s = s + t[i]; i = i + 1 end return s end
for _, k in ipairs({8, 32}) do
  local t0 = os.clock()
  local s = 0
  for r = 1, 200000 do s = s + inner(k) end
  print(k, os.clock() - t0, s)
end
