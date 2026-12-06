local p = {x = 1, y = 2, vx = 0.5, vy = -0.25}
local function step(o, n)
  for i = 1, n do
    o.x = o.x + o.vx
    o.y = o.y + o.vy
    if o.x > 100 then o.vx = -o.vx end
  end
end
local t0 = os.clock()
for r = 1, 50 do step(p, 200000) end
print(os.clock() - t0, p.x)
