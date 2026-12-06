local function fixed(n)
  local s = 0
  for i = 1, n do
    for j = 1, 4 do s = s + i * j end
  end
  return s
end
print(fixed(100000))
