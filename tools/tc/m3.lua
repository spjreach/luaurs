local t = {1,2,3,4}
local s = 0
for i = 1, 1000 do s = s + t[(i % 4) + 1] end
print(s)
