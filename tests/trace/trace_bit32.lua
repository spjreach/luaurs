local slow = {bit32.lshift, bit32.rshift, bit32.arshift, bit32.lrotate, bit32.rrotate}
local function shifts(n, v, exceptional)
    local counts = table.create(n)
    for i = 1, n - 1 do
        counts[i] = i % 32
    end
    counts[n] = exceptional
    local a, b, c, d, e
    for i = 1, n do
        local count = counts[i]
        a = bit32.lshift(v, count)
        b = bit32.rshift(v, count)
        c = bit32.arshift(v, count)
        d = bit32.lrotate(v, count)
        e = bit32.rrotate(v, count)
    end
    return a, b, c, d, e
end

for _, count in {31, 32, 33, -1, -31, -32, -2147483648, 0.0 / 0.0, math.huge, -1e100} do
    local v = 0xFEDCBA98
    local a, b, c, d, e = shifts(200, v, count)
    assert(a == slow[1](v, count))
    assert(b == slow[2](v, count))
    assert(c == slow[3](v, count))
    assert(d == slow[4](v, count))
    assert(e == slow[5](v, count))
end

local function bits(v)
    local r, any, whole
    for i = 1, 180 do
        local b = bit32.band(v, i, 0xff)
        local x = bit32.bxor(b, bit32.bnot(v), 0xffffff00)
        any = bit32.btest(x, 0xff, 0xff)
        r = bit32.replace(bit32.bor(x, 0), b, i % 32, 1)
        whole = bit32.extract(r, 0, 32)
    end
    return r, any, whole
end

for _, v in {0.0 / 0.0, math.huge, -math.huge, 1e100, -1e100, 2^63, 2^63 - 1024, -1.75} do
    local r, any, whole = bits(v)
    local b = bit32.band(v, 180, 0xff)
    local x = bit32.bxor(b, bit32.bnot(v), 0xffffff00)
    assert(r == bit32.replace(x, b, 20, 1))
    assert(whole == r and any == bit32.btest(x, 0xff))
end

local function field(v, f, w)
    local widths = table.create(180, 1)
    widths[180] = w
    local a, b
    for i = 1, #widths do
        local width = widths[i]
        a = bit32.extract(v, f, width)
        b = bit32.replace(v, a, f, width)
    end
    return a, b
end

local a, b = field(0xffffffff, 0, 32)
assert(a == 0xffffffff and b == a)
local ok, err = pcall(field, 0xffffffff, 5, 29)
assert(not ok and string.find(err, "trying to access non-existent bits", 1, true))
print("bit32 trace ok")
