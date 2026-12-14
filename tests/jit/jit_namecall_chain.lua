-- NAMECALL on objects whose own fields collide with the method name's
-- main node (the fast path walks the chain). Output must match C++.
local proto = {}
proto.__index = proto
function proto.get(self, k) return self[k] end
function proto.sum(self) return (self.a or 0) + (self.b or 0) end
function proto.name(self) return "proto" end
local objs = {}
for n = 1, 12 do
    local o = setmetatable({}, proto)
    for j = 1, n do o["f" .. j] = j end
    o.a, o.b = n, -n
    objs[n] = o
end
-- an object that has the method as its own field (shadowing)
local own = setmetatable({a = 1, b = 2, sum = function() return "own" end}, proto)
local out = {}
for r = 1, 300 do
    local s = 0
    for _, o in objs do
        s += o:sum() + #o:name() + (o:get("f1") or 0)
    end
    out[#out + 1] = s
    if r == 150 then
        -- methods change mid-run; a field removed from an object
        function proto.sum(self) return (self.a or 0) * 2 end
        objs[3].a = nil
    end
end
print(table.concat(out, ",", 140, 160))
print(own:sum(), own:name())
own.sum = nil
print(own:sum(), own:name())
print(pcall(function() return objs[1]:missing() end))
