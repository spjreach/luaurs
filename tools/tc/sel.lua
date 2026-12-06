local function pick(i, ...) return (select(i, ...)) end
for _ = 1, 30 do pick(2, 1, 2, 3) end
print(pick(2, 7, 8, 9))
