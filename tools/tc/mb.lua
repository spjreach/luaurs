local C = {}
local function cx(r, i) return setmetatable({re = r, im = i}, C) end
C.__add = function(a, b) return cx(a.re + b.re, a.im + b.im) end
C.__mul = function(a, b) return cx(a.re * b.re - a.im * b.im, a.re * b.im + a.im * b.re) end
local function iter(n)
  local z, c = cx(0, 0), cx(0.01, 0.02)
  for i = 1, n do z = z * z + c; if z.re > 1 then z = cx(0, 0) end end
  return z.re
end
print(iter(300))
