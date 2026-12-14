-- short strings: one-byte strings (fixed, cached), 2..16-byte interning
-- compares, string.sub through the direct builtin call. Results must match C++.
local s = "hello world, this is a test string \t with a tab"
local out = {}
for i = 1, #s do
    local a = s:sub(i, i)
    local b = string.char(s:byte(i))
    local c = table.concat({a})
    out[#out + 1] = (a == b and b == c) and a or "?"
end
print(table.concat(out))
-- substrings of every length are the same interned string as literals
local lits = {"h", "he", "hel", "hell", "hello", "hello ", "hello w", "hello wo", "hello wor", "hello worl", "hello world"}
for n = 1, #lits do
    local t = {}
    t[s:sub(1, n)] = n
    assert(t[lits[n]] == n, n)
    assert(s:sub(1, n) == lits[n])
end
-- strings that differ only in the last / first / middle byte
local base = "abcdefghijklmnop"
for n = 1, 16 do
    local x = base:sub(1, n)
    local y = x:sub(1, n - 1) .. "Z"
    local z = "Z" .. x:sub(2)
    assert(x ~= y and x ~= z and (n == 1 or y ~= z), n)
    out[n] = #x .. #y .. #z
end
print(table.concat(out, ",", 1, 16))
-- one-byte strings survive collections and stay unique
for _ = 1, 3 do
    local keep = {}
    for c = 0, 255 do keep[c] = string.char(c) end
    collectgarbage()
    for c = 0, 255 do assert(keep[c] == string.char(c) and #keep[c] == 1) end
end
local cnt = 0
for _ = 1, 2000 do
    for i = 1, 30 do
        if s:sub(i, i) == "l" then cnt += 1 end
    end
end
print(cnt, s:sub(-3), s:sub(5, 4) == "", #s:sub(0, 100))
