local arr = {} for i = 1, 100 do arr[i] = i end
local function f(t) local s = 0 for _, v in ipairs(t) do s = s + v end return s end
print(f(arr))
print(f(arr))
