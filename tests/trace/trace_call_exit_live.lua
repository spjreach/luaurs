-- A value whose last use is the exit of an instruction that calls out (the
-- inlined tostring giving up on a table, then exiting to the real call) must
-- survive the call: the exit stores it (here the tostring function itself).
-- Run with LUAU_TRACE_SHORTTRIP=0 too: traces are then entered on a loop's
-- last iterations, where this exit was taken (it crashed before the fix).
local function f(n)
  local out = {}
  for i = 1, n do
    local x = i
    if i % 5 == 0 then x = {i} end
    out[#out + 1] = type(x) .. ":" .. tostring(x)
  end
  -- (table addresses differ between runs: count prefixes only)
  local tables = 0
  for _, s in ipairs(out) do
    if s:sub(1, 6) == "table:" then tables += 1 end
  end
  return #out, tables, out[1], out[4]
end
for _ = 1, 4 do f(80) end
print(f(30))
