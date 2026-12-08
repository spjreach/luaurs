-- A builtin call whose arguments are another call's results, up to the
-- stack top (`char(floor(len / 256))`: the CALL of `char` has B = 0). When
-- the trace exits at a guard on that CALL (the function's identity, the
-- builtin declining), the exit must restore the top the arguments end at,
-- or the interpreter's CALL takes the wrong number of arguments
-- (http.lua: "invalid argument #4 to 'char'"). Side traces that start
-- inside the inlined `frame` call hit those guards.
local insert, char, floor, concat = table.insert, string.char, math.floor, table.concat
local function frame(len)
    local f = {}
    insert(f, char(129))
    if len <= 125 then
        insert(f, char(len))
    elseif len <= 65535 then
        insert(f, char(126))
        insert(f, char(floor(len / 256)))
        insert(f, char(len % 256))
    else
        insert(f, char(127))
        insert(f, char(floor(len / 16777216) % 256))
        insert(f, char(len % 256))
    end
    return concat(f)
end
local sum = 0
for i = 1, 3000 do
    local len = (i * 37) % 70000
    local s = frame(len)
    for j = 1, #s do
        sum = (sum + s:byte(j) * j) % 1000003
    end
end
assert(sum == 611096, sum)
print("OK")
