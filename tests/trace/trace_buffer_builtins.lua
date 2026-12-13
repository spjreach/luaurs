local function copy(a, b, n, last)
    local offsets = table.create(n, 1)
    offsets[n] = last
    local result = 0
    for i = 1, n do
        local off = offsets[i]
        buffer.writeu8(a, off, i)
        buffer.writei32(a, 2, -i)
        buffer.writef64(a, 6, -i / 2)
        result = result + buffer.readu8(b, off) + buffer.readi32(b, 2) + buffer.readf64(b, 6)
    end
    return result
end

local b = buffer.create(14)
assert(copy(b, b, 180, 1) == -8145)
assert(buffer.readu8(b, 1) == 180)
assert(buffer.readi32(b, 2) == -180)
assert(buffer.readf64(b, 6) == -90)
for _, off in {-1, 14, 2^32, math.huge, 0.0 / 0.0} do
    local ok, err = pcall(copy, b, b, 180, off)
    assert(not ok and string.match(err, ": ([^:\n]+)$") == "buffer access out of bounds")
    assert(buffer.readu8(b, 1) == 179)
end

local function lastread(b, n)
    local offsets = table.create(n, 6)
    offsets[n] = 7
    local x
    for i = 1, n do
        x = buffer.readf64(b, offsets[i])
    end
    return x
end

local ok, err = pcall(lastread, b, 180)
assert(not ok and string.match(err, ": ([^:\n]+)$") == "buffer access out of bounds")

local function identity(v)
    return v
end
local function vec(x, y, z)
    local v
    for i = 1, 180 do
        v = identity(vector.create(x, y, z))
        vector.create(x, y)
    end
    return v
end
assert(vec(1 / 3, -2, 3) == vector.create(1 / 3, -2, 3))
print("buffer and vector trace ok")
