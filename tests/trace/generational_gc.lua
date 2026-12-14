local serial = 0
local function churn(count)
    local last
    for _ = 1, count do
        serial += 1
        last = "nursery-" .. serial
    end
    assert(last == "nursery-" .. serial)
end

local slots = {false, false}
local weakMetatable = {__mode = "v"}
local weak = setmetatable({}, weakMetatable)
local function cell()
    local value
    return function(nextValue)
        if nextValue then
            value = nextValue
        end
        return value
    end
end
local closed = cell()
local thread = coroutine.create(function()
    local value = {}
    local function open()
        return value
    end
    coroutine.yield(open)
    value = {42}
    coroutine.yield()
    assert(value[1] == 42)
end)
local ok, open = coroutine.resume(thread)
assert(ok)
local keep = table.create(300000, 1)
collectgarbage("collect")
collectgarbage("collect")
churn(65536)

local function store(i)
    slots[1] = {i, "value " .. i}
    slots[2] = function() return i end
    closed({i})
    weak[i] = {i}
end

for i = 1, 64 do
    store(i)
    churn(4096)
    assert(slots[1][1] == i and slots[1][2] == "value " .. i)
    assert(slots[2]() == i and closed()[1] == i)
end

assert(coroutine.resume(thread))
churn(4096)
assert(open()[1] == 42)
assert(coroutine.resume(thread))
collectgarbage("collect")
assert(next(weak) == nil)
assert(slots[1][1] == 64 and slots[2]() == 64 and closed()[1] == 64)
assert(keep[300000] == 1)
print("OK")
