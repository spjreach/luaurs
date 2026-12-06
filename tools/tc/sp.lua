local function A(i, j)
  local ij = i+j-1
  return 1.0 / (ij * (ij-1) * 0.5 + i)
end
local function Av(x, y, N)
  for i=1,N do
    local a = 0
    for j=1,N do a = a + x[j] * A(i, j) end
    y[i] = a
  end
end
local x, y = {}, {}
for i = 1, 100 do x[i] = 1 end
local t0 = os.clock()
for r = 1, 2000 do Av(x, y, 100) end
print(os.clock() - t0, y[1])
