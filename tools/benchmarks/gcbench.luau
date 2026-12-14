-- GC-heavy patterns: each case reports ms. Run on a quiet machine.
local function b(name, f)
    local t = os.clock()
    f()
    print(string.format("%-26s %8.2f", name, (os.clock() - t) * 1000))
end

local N = 1000000

b("str churn", function()
    local s
    for i = 1, N do s = "Luau_" .. tostring(i) end
    return s
end)

b("str churn, big live table", function()
    local keep = table.create(1000000, 1)
    local s
    for i = 1, N do s = "Luau_" .. tostring(i) end
    return s, keep
end)

b("small tables churn", function()
    local x
    for i = 1, N do x = { i, i + 1 } end
    return x
end)

b("closures churn", function()
    local f
    for i = 1, N do f = function() return i end end
    return f
end)

b("string.format churn", function()
    local s
    for i = 1, N // 2 do s = string.format("%d:%s", i, "x") end
    return s
end)

b("tree build (depth 18)", function()
    local function make(d)
        if d == 0 then return {} end
        return { make(d - 1), make(d - 1) }
    end
    local function check(t)
        if t[1] == nil then return 1 end
        return 1 + check(t[1]) + check(t[2])
    end
    return check(make(18))
end)

b("binary-trees style", function()
    local function make(d)
        if d == 0 then return {} end
        return { make(d - 1), make(d - 1) }
    end
    local long = make(16)
    local n = 0
    for d = 4, 16, 2 do
        local iters = 2 ^ (16 - d + 4)
        for _ = 1, iters do n += #make(d) end
    end
    return n, long
end)

b("table grow + drop x10", function()
    for _ = 1, 10 do
        local t = {}
        for i = 1, 200000 do t[i] = i end
    end
end)

b("concat buffer churn", function()
    local parts = {}
    for i = 1, 200000 do
        parts[#parts + 1] = "item" .. i
        if #parts == 100 then
            local s = table.concat(parts, ",")
            table.clear(parts)
        end
    end
end)
