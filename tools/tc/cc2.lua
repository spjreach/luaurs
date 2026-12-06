local function strs(n)
  local c = 0
  for i = 1, n do
    local s = string.rep("ab", 2)
    c = c + #string.upper(s)
  end
  return c
end
print(strs(200))
