local keep = {}
for i = 1, 64 do keep[i] = 0 end
local holder = {a = 0, b = 0}
local strs = {"x", "y", "z", "w"}
local function fill(n)
  for i = 1, n do
    local t = {re = i, im = -i}
    keep[(i % 64) + 1] = t; holder.a = t
  end
end
for r = 1, 30 do fill(20000) end
print(holder.a ~= nil)
