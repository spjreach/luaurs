local function run(values, counts, init)
    local n = init
    for i = 1, #values do
        local v = values[i]
        local count = counts[i]
        n = integer.add(integer.mul(n, 3i), integer.bxor(v, n, 17i))
        n = integer.bxor(integer.lshift(n, count), integer.rshift(n, count), integer.rrotate(n, count))
        n = integer.sub(integer.bswap(n), integer.bnot(v))
        if integer.ult(v, 8i) then
            n = integer.max(integer.neg(n), v)
        end
    end
    return n
end

local function reference(values, counts, init, op)
    local n = init
    for i = 1, #values do
        local v, count = values[i], counts[i]
        n = op.add(op.mul(n, 3i), op.bxor(v, n, 17i))
        n = op.bxor(op.lshift(n, count), op.rshift(n, count), op.rrotate(n, count))
        n = op.sub(op.bswap(n), op.bnot(v))
        if op.ult(v, 8i) then
            n = op.max(op.neg(n), v)
        end
    end
    return n
end

local values = table.create(180, 7i)
local counts = table.create(180, 5i)
for _, count in {63i, 64i, 65i, -1i, -63i, -64i, 0x8000000000000000i, 0x7fffffffffffffffi} do
    counts[180] = count
    assert(run(values, counts, -1i) == reference(values, counts, -1i, integer))
end

local function division(divisors, x)
    local z, r, q, u
    for i = 1, #divisors do
        local y = divisors[i]
        z = integer.div(x, y)
        r = integer.rem(x, y)
        q = integer.udiv(x, y)
        u = integer.urem(x, y)
    end
    return z, r, q, u
end

local divisors = table.create(180, 2i)
local z, r, q, u = division(divisors, -11i)
assert(z == -5i and r == -1i and q == 0x7ffffffffffffffai and u == 1i)
divisors[180] = 0i
assert(not pcall(division, divisors, -11i))
divisors[180] = -1i
local min = 0x8000000000000000i
local ok, result = pcall(division, divisors, min)
local expectedOk, expected = pcall(integer.div, min, -1i)
assert(ok == expectedOk)
if ok then
    assert(result == expected)
end

local function convert(values)
    local n
    for i = 1, #values do
        n = integer.create(values[i])
    end
    return n
end
local numbers = table.create(180, 73)
assert(convert(numbers) == 73i)
for _, value in {-2^63, 2^63, 1.5, math.huge, 0.0 / 0.0} do
    numbers[180] = value
    assert(convert(numbers) == integer.create(value))
end
print("integer trace ok")
