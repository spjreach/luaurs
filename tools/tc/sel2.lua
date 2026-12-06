-- select(i, ...) and select("#", ...) inlined on the frame's varargs
local function sum(...)
  local res = 0
  for i = 1, select("#", ...) do
    res += select(i, ...)
  end
  return res
end
local acc = 0
for _ = 1, 3000 do acc += sum(1, 2, 3, 4, 5) end
print(acc)
