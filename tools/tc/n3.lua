local function triangle(n)   -- n-body style pairs
  local b = {}
  for i = 1, 5 do b[i] = {x = i, v = 0} end
  for step = 1, n do
    for i = 1, 5 do
      local bi = b[i]
      for j = i + 1, 5 do
        local d = b[j].x - bi.x
        bi.v = bi.v + d * 0.001
        b[j].v = b[j].v - d * 0.001
      end
    end
    for i = 1, 5 do b[i].x = b[i].x + b[i].v end
  end
  return b[1].x, b[5].x
end
print(triangle(20000))
