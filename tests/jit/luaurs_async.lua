-- jitflags: --fflags=LuaursAsync=true
-- async / await (built on the task library)
local log = {}
local function say(...) local t = table.pack(...) for i = 1, t.n do t[i] = tostring(t[i]) end log[#log + 1] = table.concat(t, " ") end

-- finishes at once: await returns its results
local async function add(a, b) return a + b, "sum" end
local t1 = add(2, 3)
say("type", type(t1))
say("add", await t1)

-- runs at once until it waits
local async function slow(name, n)
    say("start", name)
    task.wait()
    say("resume", name)
    return name .. n
end
local a = slow("a", 1)
local b = slow("b", 2)
say("started both")
say("got", await b, await a)

-- errors come out of await; pcall catches them
local async function bad() task.wait() error("boom", 0) end
local tb = bad()
say("pcall", pcall(function() return await tb end))
local async function badnow() error({ code = 7 }) end
local ok, e = pcall(function() return await badnow() end)
say("error object", ok, type(e), e.code)

-- awaiting a finished task again gives the same results; non-tasks pass through
say("again", await t1)
say("plain", await 5, await "s", await nil)

-- async methods and anonymous async functions, varargs
local obj = { k = 10 }
async function obj:get(x) task.wait() return self.k + x end
say("method", await obj:get(5))
local anon = async function(...) return select("#", ...), ... end
say("varargs", await anon(1, nil, 3))

-- tasks awaiting tasks, several waiters on one task
local shared = slow("shared", 0)
local async function waiter(name) return name .. ":" .. await shared end
local w1, w2 = waiter("w1"), waiter("w2")
say("waiters", await w1, await w2)

-- delays and ordering
local order = {}
local async function after(d, tag) task.wait(d) order[#order + 1] = tag return tag end
local x, y, z = after(0.02, "late"), after(0, "early"), after(0.01, "mid")
await x
say("order", table.concat(order, ","), await y, await z)

-- inside loops, results feed back in
local async function double(v) task.wait() return v * 2 end
local total = 0
for i = 1, 20 do total += await double(i) end
say("loop", total)

-- names stay usable: local await / async are ordinary variables
do
    local await = function(v) return "local await " .. v end
    say(await("x"))
    local async = 3
    say("local async", async + 1)
end

-- a task awaiting itself is an error
local selfref
local async function me() task.wait() return await selfref end
selfref = me()
say("self", pcall(function() return await selfref end))

-- task.all: every result in list order; task.race: the first to finish
local async function after2(d, v) task.wait(d) return v end
local all = task.all({ after2(0.02, "x"), after2(0, "y"), 7, after2(0.01, "z") })
say("all", #all, all[1], all[2], all[3], all[4])
say("race", task.race({ after2(0.03, "slow"), after2(0.005, "fast"), after2(0.02, "mid") }))
say("race done first", task.race({ after2(0.01, "later"), add(1, 1) }))
say("race value", task.race({ after2(0.01, "later"), "now" }))
local async function fail(d) task.wait(d) error("failed " .. d, 0) end
say("all error", pcall(task.all, { after2(0, 1), fail(0.01), fail(0.005) }))
say("race error", pcall(task.race, { after2(0.02, 1), fail(0.005) }))
say("race empty", pcall(task.race, {}))
say("all empty", #task.all({}))
-- a race loser finishing later doesn't resume the winner's thread again
local async function racer()
    local r = task.race({ after2(0.001, "a"), after2(0.004, "b") })
    task.wait(0.01)
    return r .. "+waited"
end
say("race once", await racer())
-- awaiting from inside tasks, nested
local tree
tree = async function(n) if n == 0 then task.wait() return 1 end local l, r = tree(n - 1), tree(n - 1) return await l + await r end
say("tree", await tree(5))

for _, line in ipairs(log) do print(line) end
