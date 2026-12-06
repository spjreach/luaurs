-- jitflags: --coverage
-- COVERAGE: compiled with coverage on, every statement counts its hits.
-- The counters must not change what the code computes, in any mode.
local function vsum(...)
    local s = 0
    for i = 1, select("#", ...) do
        s = s + select(i, ...)
    end
    return s
end
local function loop(n)
    local acc, t = 0, {}
    for i = 1, n do
        if i % 3 == 0 then
            acc = acc + i
        else
            acc = acc - 1
        end
        t[#t + 1] = acc
    end
    local w = 0
    while w < 100 do w = w + 7 end
    repeat w = w - 3 until w < 50
    return acc, #t, w
end
print(loop(10), loop(3000))
print(vsum(1, 2, 3), vsum())
local total = 0
for k = 1, 200 do total = total + vsum(k, k, k) + (loop(k)) end
print(total)
