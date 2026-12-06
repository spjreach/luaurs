-- An inlined call concatenating two values ("v" .. shared) must not use the
-- per-site concat cache against the caller's frame: the slots it names are
-- the callee's. Before the fix a cache hit read the caller's slots and wrote
-- its result over the caller's slot 0 (lost upvalue updates). Also: loads of
-- an upvalue the loop stores through another closure stay in the loop.
local shared = 1
local log = {}
local function bump() shared = (type(shared) == "number") and ("v" .. shared) or 1 end
local function use(n)
  local total = 0
  for i = 1, n do
    if type(shared) == "number" then total += shared else total += #shared end
    log[#log + 1] = type(shared) == "number" and "n" or "s"
    bump()
  end
  return total, shared
end
for k = 1, 3 do
  log = {}
  local a, b = use(30)
  print(k, a, b, table.concat(log))
end
print(use(10))
