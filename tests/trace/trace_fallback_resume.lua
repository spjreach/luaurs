-- A loop whose integer-narrowed trace doesn't compile (`7 - (i - x)`: an
-- I64 op with a constant first operand) runs its fallback trace. The
-- fallback used to lose its root key, so each of its exits resumed at pc 0:
-- with tracing on the plain interpreter, the function ran again from its
-- start, forever.
local function n3(n, x0) local x = x0 for i = n, 1, -3 do x = 7 - (i - x) end return x end
print(n3(30, 1), n3(300, 1), n3(30000, 1), n3(30000, 0.25))
local function n4(n) local x = 0 for i = 1, n do x = 3 - (x - i) end return x end
print(n4(31), n4(30000))
-- the same loop called many times (exits through the fallback's snapshots
-- each time)
local s = 0
for k = 1, 200 do s = s + n3(k, k) end
print(s)
