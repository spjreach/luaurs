local C = {}
local function cx(r, i) return setmetatable({re = r, im = i}, C) end
C.__add = function(a, b) return cx(a.re + b.re, a.im + b.im) end
C.__mul = function(a, b) return cx(a.re * b.re - a.im * b.im, a.re * b.im + a.im * b.re) end
C.__sub = function(a, b) if type(b) == "number" then return cx(a.re - b, a.im) end return cx(a.re - b.re, a.im - b.im) end
C.__unm = function(a) return cx(-a.re, -a.im) end
local function iter(n)
  local z, c = cx(0, 0), cx(0.25, 0.5)
  local s = 0
  for i = 1, n do
    z = z * z + c
    if z.re * z.re + z.im * z.im > 4 then z = cx(0, 0) end
    s = s + z.re
  end
  return s
end
print(iter(100000))
