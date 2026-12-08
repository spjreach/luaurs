-- x^0.5 (recorded as sqrt) and x^3 (two multiplies) in a trace, including
-- -0, infinities and NaN: same results as pow
local xs = {4, 2, 0, -0, -1, 1/0, -1/0, 0/0, 1e-300, 7.5}
local out = {}
for r = 1, 200 do
  for i = 1, #xs do
    local x = xs[i]
    local a, b = x ^ 0.5, x ^ 3
    if r == 200 then out[#out + 1] = string.format("%s %s %s", tostring(x), tostring(a), tostring(b)) end
  end
end
print(table.concat(out, "\n"))
