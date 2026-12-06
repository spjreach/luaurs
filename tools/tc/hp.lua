local random = math.random
local t0 = os.clock()
for r = 1, 50 do local a = {} for i = 1, 10000 do a[i] = random() end end
print("fill", os.clock() - t0)
local a = {} for i = 1, 10000 do a[i] = i end
t0 = os.clock()
local s = 0
for r = 1, 50 do for i = 1, 10000 do s = s + random() end end
print("call", os.clock() - t0)
t0 = os.clock()
for r = 1, 50 do local b = {} for i = 1, 10000 do b[i] = i end end
print("append", os.clock() - t0)
