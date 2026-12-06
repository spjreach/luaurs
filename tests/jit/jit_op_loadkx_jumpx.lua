-- LOADKX (a constant index past 32767) and JUMPX (a jump past 32767
-- instructions), in a function generated big enough to need both. Its
-- loop is hot, so the JITs compile it too.
local parts = { "local n, sel = ...", "local a = {}", "local acc = 0" }
local N = 34000
-- every value a distinct constant: the last ones need LOADKX
for i = 1, N do
    parts[#parts + 1] = ("a[%d] = %d.25"):format(i % 64 + 1, i)
end
-- a branch over more than 32767 instructions: JUMPX
parts[#parts + 1] = "for r = 1, n do"
parts[#parts + 1] = "  if sel == r % 3 then"
for i = 1, 12000 do
    parts[#parts + 1] = ("    acc = acc + a[%d] * %d.5"):format(i % 64 + 1, N + i)
end
parts[#parts + 1] = "  else acc = acc - r end"
parts[#parts + 1] = "end"
parts[#parts + 1] = "return acc, a[1], a[64]"
local src = table.concat(parts, "\n")
local f = assert(loadstring(src))
for sel = 0, 2 do
    print(sel, f(5, sel))
end
print(f(60, 1))
