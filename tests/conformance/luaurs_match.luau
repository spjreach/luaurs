-- Enabled by the conformance harness, like classes.luau.
local function classify(value)
    return match value
        when 1, 2, 3 then "small"
        when 4..=9 then "medium"
        when -4.5..-1 then "negative"
        when { x = n, y = 0 } if n > 10 then "big point"
        when s: string then s:upper()
        when true then "true"
        when false then "false"
        when nil then "nil"
        else "other"
    end
end

assert(classify(1) == "small" and classify(2) == "small" and classify(3) == "small")
assert(classify(4) == "medium" and classify(9) == "medium" and classify(10) == "other")
assert(classify(-4.5) == "negative" and classify(-1) == "other")
assert(classify(0/0) == "other" and classify("4") == "4")
assert(classify({x = 11, y = 0}) == "big point")
assert(classify({x = 10, y = 0}) == "other" and classify({x = 11}) == "other")
assert(classify("apple") == "APPLE")
assert(classify(true) == "true" and classify(false) == "false" and classify(nil) == "nil")

local function unpackPoint(value)
    return match value
        when { {x = x: number, y = _}, "tag", last } then x + last
        when { a, b } if a and b then a + b
    end
end
assert(unpackPoint({{x = 7, y = false}, "tag", 4}) == 11)
assert(unpackPoint({8, 3}) == 11 and unpackPoint({8}) == nil)

local function isMissing(value)
    return match value
        when {x = nil} then false
        when {nil} then true
        when _ then false
    end
end
assert(isMissing({}) and not isMissing({1}) and not isMissing(false))

local function literal(value)
    return match value when "hello", [[world]], -3 then true else false end
end
assert(literal("hello") and literal("world") and literal(-3) and not literal("HELLO"))

local function typeName(value)
    local type, typeof = false, false
    return match value
        when x: nil then "nil"
        when x: boolean then "boolean"
        when x: number then "number"
        when x: string then "string"
        when x: table then "table"
        when x: function then "function"
        when x: thread then "thread"
        when x: userdata then "userdata"
        when x: buffer then "buffer"
        when x: vector then "vector"
    end
end
assert(typeName(nil) == "nil" and typeName(false) == "boolean" and typeName(1) == "number")
assert(typeName("") == "string" and typeName({}) == "table" and typeName(typeName) == "function")
assert(typeName(coroutine.create(typeName)) == "thread" and typeName(newproxy()) == "userdata")
assert(typeName(buffer.create(1)) == "buffer" and typeName(vector.create(1, 2, 3)) == "vector")

local count = 0
local function nextValue()
    count += 1
    return 5, "discarded"
end
local function twoResults()
    return 42, 99
end
local a, b = match nextValue() when 4..6 then twoResults() end
assert(a == 42 and b == nil and count == 1)

local match = function(x) return x end
local when = match
local t = {when = 7, match = 8}
assert(match(t.when) == 7 and when(t.match) == 8)
match(t)
when(t)
match {when = 7}
when {match = 8}
local n = 100
local sum = 0
for i = 1, 240 do
    match (i % 4)
        when 0 then
            when {x = n}
            continue
        when n: number if n == 1 then
            sum += n
        when 2 then
            sum += 10
        else
            sum += 100
    end
end
assert(sum == 6660 and n == 100)
match "missing" when true then error("unreachable") end

local function hotTableRange()
    local total = 0
    for i = 1, 240 do
        total += match {x = i, y = i * 2}
            when {x = 1..=240, y = y: number} then y
            else 0
        end
    end
    return total
end
assert(hotTableRange() == 57840)

local function early(value)
    match value
        when 1 then return
        when x then return x
    end
end
assert(early(1) == nil and early(2) == 2)

local function bindings(value)
    return match value
        when {x = x, ok = true}, {y = y} then function() return x, y end
    end
end
local x, y = bindings({x = 3, ok = false, y = 4})()
assert(x == nil and y == 4)
x, y = bindings({x = 3, ok = true, y = 4})()
assert(x == 3 and y == nil)

local saved
local function reject(closure)
    saved = closure
    return false
end
local function guardCapture(value)
    return match value
        when n if reject(function() n += 1; return n end) then error("unreachable")
        when n then n * 2
    end
end
assert(guardCapture(10) == 20 and saved() == 11)

local function nested(value)
    return match match value when a then a + 1 end
        when 2 then match value when 1 then "nested" end
    end
end
assert(nested(1) == "nested")

return "OK"
