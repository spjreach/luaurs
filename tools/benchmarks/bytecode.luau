local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print('testing function calls through API')

function add(a, b)
  return a + b
end

local m = { __eq = function(a, b) return a.a == b.a end }

function create_with_tm(x)
  return setmetatable({ a = x }, m)
end

local gen = 0
function incuv()
  gen += 1
  return gen
end

pi = 3.1415926
function getpi()
  return pi
end

function largealloc()
  table.create(1000000)
end

function oops()
  return "oops"
end

function getnresults(n)
  return table.unpack(table.create(n, 1))
end

return('OK')

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print("testing asserts") -- someone has to

if pcall(assert, false) or pcall(function() assert(false) end) then
  error('catastrophic assertion failure') -- surely error() can't be broken
end

function ecall(fn, ...)
  local ok, err = pcall(fn, ...)
  assert(not ok)
  return err:sub(err:find(": ") + 2, #err)
end

-- zero-ret calls work
assert(1)
assert(true)

-- returns first arg
assert(assert(1) == 1)
assert(type(assert({})) == 'table')

-- fails correctly
assert(ecall(function() assert() end) == "missing argument #1")
assert(ecall(function() assert(nil) end) == "assertion failed!")
assert(ecall(function() assert(false) end) == "assertion failed!")

-- fails with a message
assert(ecall(function() assert(nil, "epic fail") end) == "epic fail")

-- returns all arguments for multi-arg calls
assert(select('#', assert(1, 2, 3)) == 3)
assert(table.concat(table.pack(assert(1, 2, 3)), "") == "123")

return('OK')

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print("testing assignments, logical operators, and constructors")

local unpack = table.unpack

local res, res2 = 27

a, b = 1, 2+3
assert(a==1 and b==5)
a={}
function f() return 10, 11, 12 end
a.x, b, a[1] = 1, 2, f()
assert(a.x==1 and b==2 and a[1]==10)
a[f()], b, a[f()+3] = f(), a, 'x'
assert(a[10] == 10 and b == a and a[13] == 'x')

do
  local f = function (n) local x = {}; for i=1,n do x[i]=i end;
                         return unpack(x) end;
  local a,b,c
  a,b = 0, f(1)
  assert(a == 0 and b == 1)
  A,b = 0, f(1)
  assert(A == 0 and b == 1)
  a,b,c = 0,5,f(4)
  assert(a==0 and b==5 and c==1)
  a,b,c = 0,5,f(0)
  assert(a==0 and b==5 and c==nil)
end


a, b, c, d = 1 and nil, 1 or nil, (1 and (nil or 1)), 6
assert(not a and b and c and d==6)

d = 20
a, b, c, d = f()
assert(a==10 and b==11 and c==12 and d==nil)
a,b = f(), 1, 2, 3, f()
assert(a==10 and b==1)

assert(a<b == false and a>b == true)
assert((10 and 2) == 2)
assert((10 or 2) == 10)
assert((10 or assert(nil)) == 10)
assert(not (nil and assert(nil)))
assert((nil or "alo") == "alo")
assert((nil and 10) == nil)
assert((false and 10) == false)
assert((true or 10) == true)
assert((false or 10) == 10)
assert(false ~= nil)
assert(nil ~= false)
assert(not nil == true)
assert(not not nil == false)
assert(not not 1 == true)
assert(not not a == true)
assert(not not (6 or nil) == true)
assert(not not (nil and 56) == false)
assert(not not (nil and true) == false)
print('+')

a = {}
a[true] = 20
a[false] = 10
assert(a[1<2] == 20 and a[1>2] == 10)

function f(a) return a end

local a = {}
for i=3000,-3000,-1 do a[i] = i; end
a[10e30] = "alo"; a[true] = 10; a[false] = 20
assert(a[10e30] == 'alo' and a[not 1] == 20 and a[10<20] == 10)
for i=3000,-3000,-1 do assert(a[i] == i); end
a[print] = assert
a[f] = print
a[a] = a
assert(a[a][a][a][a][print] == assert)
a[print](a[a[f]] == a[print])
a = nil

a = {10,9,8,7,6,5,4,3,2; [-3]='a', [f]=print, a='a', b='ab'}
a, a.x, a.y = a, a[-3]
assert(a[1]==10 and a[-3]==a.a and a[f]==print and a.x=='a' and not a.y)
a[1], f(a)[2], b, c = {['alo']=assert}, 10, a[1], a[f], 6, 10, 23, f(a), 2
a[1].alo(a[2]==10 and b==10 and c==print)

a[2^31] = 10; a[2^31+1] = 11; a[-2^31] = 12;
a[2^32] = 13; a[-2^32] = 14; a[2^32+1] = 15; a[10^33] = 16;

assert(a[2^31] == 10 and a[2^31+1] == 11 and a[-2^31] == 12 and
       a[2^32] == 13 and a[-2^32] == 14 and a[2^32+1] == 15 and
       a[10^33] == 16)

a = nil


do
  local a,i,j,b
  a = {'a', 'b'}; i=1; j=2; b=a
  i, a[i], a, j, a[j], a[i+j] = j, i, i, b, j, i
  assert(i == 2 and b[1] == 1 and a == 1 and j == b and b[2] == 2 and
         b[3] == 1)
end

return('OK')

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print("testing language/library basics")

function concat(head, ...)
    if select('#', ...) == 0 then
        return tostring(head)
    else
        return tostring(head) .. "," .. concat(...)
    end
end

-- constants
assert(tostring(1) == "1")
assert(tostring(-1) == "-1")
assert(tostring(1.125) == "1.125")
assert(tostring(true) == "true")
assert(tostring(nil) == "nil")

-- empty return
assert(select('#', (function() end)()) == 0)
assert(select('#', (function() return end)()) == 0)

-- locals
assert((function() local a = 1 return a end)() == 1)
assert((function() local a, b, c = 1, 2, 3 return c end)() == 3)
assert((function() local a, b, c = 1, 2 return c end)() == nil)
assert((function() local a = 1, 2 return a end)() == 1)

-- function calls
local function foo(a, b) return b end
assert(foo(1) == nil)
assert(foo(1, 2) == 2)
assert(foo(1, 2, 3) == 2)

-- pcall
assert(concat(pcall(function () end)) ==  "true")
assert(concat(pcall(function () return nil end)) ==  "true,nil")
assert(concat(pcall(function () return 1,2,3 end)) ==  "true,1,2,3")
assert(concat(pcall(function () error("oops") end)) ==  "false,basic.luau:39: oops")

-- assignments
assert((function() local a = 1 a = 2 return a end)() == 2)
assert((function() a = 1 a = 2 return a end)() == 2)
assert((function() local a = 1 a, b = 1 return a end)() == 1)
assert((function() local a = 1 a, b = 1 return b end)() == nil)
assert((function() local a = 1 b = 2 a, b = b, a return a end)() == 2)
assert((function() local a = 1 b = 2 a, b = b, a return b end)() == 1)
assert((function() _G.foo = 1 return _G['foo'] end)() == 1)
assert((function() _G['bar'] = 1 return _G.bar end)() == 1)
assert((function() local a = 1 (function () a = 2 end)() return a end)() == 2)

-- assignments with local conflicts
assert((function() local a, b = 1, {} a, b[a] = 43, -1 return a + b[1] end)() == 42)
assert((function() local a = {} local b = a a[1], a = 43, -1 return a + b[1] end)() == 42)
assert((function() local a, b = 1, {} a, b[a] = (function() return 43, -1 end)() return a + b[1] end)() == 42)
assert((function() local a = {} local b = a a[1], a = (function() return 43, -1 end)() return a + b[1] end)() == 42)

-- upvalues
assert((function() local a = 1 function foo() return a end return foo() end)() == 1)

-- check upvalue propagation - foo must have numupvalues=1
assert((function() local a = 1 function foo() return function() return a end end return foo()() end)() == 1)

-- check that function args are properly closed over
assert((function() function foo(a) return function () return a end end return foo(1)() end)() == 1)

-- this checks local aliasing - b & a should share the same local slot, but the capture must return 1 instead of 2
assert((function() function foo() local f do local a = 1 f = function () return a end end local b = 2 return f end return foo()() end)() == 1)

-- this checks local mutability - we capture a ref to 1 but must return 2
assert((function() function foo() local a = 1 local function f() return a end a = 2 return f end return foo()() end)() == 2)

-- this checks upval mutability - we change the value from a context where it's upval
assert((function() function foo() local a = 1 (function () a = 2 end)() return a end return foo() end)() == 2)

-- check self capture: does self go into any upvalues?
assert((function() local t = {f=5} function t:get() return (function() return self.f end)() end return t:get() end)() == 5)

-- check self capture & close: is self copied to upval?
assert((function() function foo() local t = {f=5} function t:get() return function() return self.f end end return t:get() end return foo()() end)() == 5)

-- if
assert((function() local a = 1 if a then a = 2 end return a end)() == 2)
assert((function() local a if a then a = 2 end return a end)() == nil)

assert((function() local a = 0 if a then a = 1 else a = 2 end return a end)() == 1)
assert((function() local a if a then a = 1 else a = 2 end return a end)() == 2)

-- binary ops
assert((function() local a = 1 a = a + 2 return a end)() == 3)
assert((function() local a = 1 a = a - 2 return a end)() == -1)
assert((function() local a = 1 a = a * 2 return a end)() == 2)
assert((function() local a = 1 a = a / 2 return a end)() == 0.5)

-- binary ops with fp specials, neg zero, large constants
-- argument is passed into anonymous function to prevent constant folding
assert((function(a) return tostring(a + 0) end)(-0) == "0")
assert((function(a) return tostring(a - 0) end)(-0) == "-0")
assert((function(a) return tostring(0 - a) end)(0) == "0")
assert((function(a) return tostring(a - a) end)(1 / 0) == "nan")
assert((function(a) return tostring(a * 0) end)(0 / 0) == "nan")
assert((function(a) return tostring(a / (2^1000)) end)(2^1000) == "1")
assert((function(a) return tostring(a / (2^-1000)) end)(2^-1000) == "1")

-- floor division should always round towards -Infinity
assert((function() local a = 1 a = a // 2 return a end)() == 0)
assert((function() local a = 3 a = a // 2 return a end)() == 1)
assert((function() local a = 3.5 a = a // 2 return a end)() == 1)
assert((function() local a = -1 a = a // 2 return a end)() == -1)
assert((function() local a = -3 a = a // 2 return a end)() == -2)
assert((function() local a = -3.5 a = a // 2 return a end)() == -2)

assert((function() local a = 5 a = a % 2 return a end)() == 1)
assert((function() local a = 3 a = a ^ 2 return a end)() == 9)
assert((function() local a = 3 a = a ^ 3 return a end)() == 27)
assert((function() local a = 9 a = a ^ 0.5 return a end)() == 3)
assert((function() local a = -2 a = a ^ 2 return a end)() == 4)
assert((function() local a = -2 a = a ^ 0.5 return tostring(a) end)() == "nan")

assert((function() local a = '1' a = a .. '2' return a end)() == "12")
assert((function() local a = '1' a = a .. '2' .. '3' return a end)() == "123")

assert(concat(pcall(function() return '1' .. nil .. '2' end)):match("^false,.*attempt to concatenate nil with string"))

assert((function() local a = 1 a = a == 2 return a end)() == false)
assert((function() local a = 1 a = a ~= 2 return a end)() == true)
assert((function() local a = 1 a = a < 2 return a end)() == true)
assert((function() local a = 1 a = a <= 2 return a end)() == true)
assert((function() local a = 1 a = a > 2 return a end)() == false)
assert((function() local a = 1 a = a >= 2 return a end)() == false)

assert((function() local a = 1 a = a and 2 return a end)() == 2)
assert((function() local a = nil a = a and 2 return a end)() == nil)
assert((function() local a = 1 a = a or 2 return a end)() == 1)
assert((function() local a = nil a = a or 2 return a end)() == 2)

assert((function() local a a = 1 local b = 2 b = a and b return b end)() == 2)
assert((function() local a a = nil local b = 2 b = a and b return b end)() == nil)
assert((function() local a a = 1 local b = 2 b = a or b return b end)() == 1)
assert((function() local a a = nil local b = 2 b = a or b return b end)() == 2)

assert((function(a) return 12 % a end)(5) == 2)

-- binary arithmetics coerces strings to numbers (sadly)
assert(1 + "2" == 3)
assert(2 * "0xa" == 20)

-- unary ops
assert((function() local a = true a = not a return a end)() == false)
assert((function() local a = false a = not a return a end)() == true)
assert((function() local a = nil a = not a return a end)() == true)

assert((function() return #_G end)() == 0)
assert((function() return #{1,2} end)() == 2)
assert((function() return #'g' end)() == 1)

assert((function() local a = 1 a = -a return a end)() == -1)

-- __len metamethod
assert((function() local ud = newproxy(true) getmetatable(ud).__len = function() return 42 end return #ud end)() == 42)
assert((function() local t = {} setmetatable(t, { __len = function() return 42 end }) return #t end)() == 42)

-- while/repeat
assert((function() local a = 10 local b = 1 while a > 1 do b = b * 2 a = a - 1 end return b end)() == 512)
assert((function() local a = 10 local b = 1 repeat b = b * 2 a = a - 1 until a == 1 return b end)() == 512)

assert((function() local a = 10 local b = 1 while true do b = b * 2 a = a - 1 if a == 1 then break end end return b end)() == 512)
assert((function() local a = 10 local b = 1 while true do b = b * 2 a = a - 1 if a == 1 then break else end end return b end)() == 512)
assert((function() local a = 10 local b = 1 repeat b = b * 2 a = a - 1 if a == 1 then break end until false return b end)() == 512)
assert((function() local a = 10 local b = 1 repeat b = b * 2 a = a - 1 if a == 1 then break else end until false return b end)() == 512)

-- this makes sure a - 4 doesn't clobber a (which would happen if the lifetime of locals inside the repeat..until block is contained within
-- the block and ends before the condition is evaluated
assert((function() repeat local a = 5 until a - 4 < 0 or a - 4 >= 0 end)() == nil)

-- numeric for
-- basic tests with positive/negative step sizes
assert((function() local a = 1 for b=1,9 do a = a * 2 end return a end)() == 512)
assert((function() local a = 1 for b=1,9,2 do a = a * 2 end return a end)() == 32)
assert((function() local a = 1 for b=1,9,-2 do a = a * 2 end return a end)() == 1)
assert((function() local a = 1 for b=9,1,-2 do a = a * 2 end return a end)() == 32)

-- make sure break works
assert((function() local a = 1 for b=1,9 do a = a * 2 if a == 128 then break end end return a end)() == 128)
assert((function() local a = 1 for b=1,9 do a = a * 2 if a == 128 then break else end end return a end)() == 128)

-- make sure internal index is protected against modification
assert((function() local a = 1 for b=9,1,-2 do a = a * 2 b = nil end return a end)() == 32)

-- make sure that when step is 0, we treat it as backward iteration (and as such, iterate zero times or indefinitely)
-- this is consistent with Lua 5.1; future Lua versions emit an error when step is 0; LuaJIT instead treats 0 as forward iteration
-- we repeat tests twice, with and without constant folding
local zero = tonumber("0")
assert((function() local c = 0 for i=1,10,0 do c += 1 if c > 10 then break end end return c end)() == 0)
assert((function() local c = 0 for i=10,1,0 do c += 1 if c > 10 then break end end return c end)() == 11)
assert((function() local c = 0 for i=1,10,zero do c += 1 if c > 10 then break end end return c end)() == 0)
assert((function() local c = 0 for i=10,1,zero do c += 1 if c > 10 then break end end return c end)() == 11)

-- make sure that when limit is nan, we iterate zero times (this is consistent with Lua 5.1; future Lua versions break this)
-- we repeat tests twice, with and without constant folding
local nan = tonumber("nan")
assert((function() local c = 0 for i=1,0/0 do c += 1 end return c end)() == 0)
assert((function() local c = 0 for i=1,0/0,-1 do c += 1 end return c end)() == 0)
assert((function() local c = 0 for i=1,nan do c += 1 end return c end)() == 0)
assert((function() local c = 0 for i=1,nan,-1 do c += 1 end return c end)() == 0)

-- make sure that when step is nan, we treat it as backward iteration and as such iterate once iff start<=limit
assert((function() local c = 0 for i=1,10,0/0 do c += 1 end return c end)() == 0)
assert((function() local c = 0 for i=10,1,0/0 do c += 1 end return c end)() == 1)
assert((function() local c = 0 for i=1,10,nan do c += 1 end return c end)() == 0)
assert((function() local c = 0 for i=10,1,nan do c += 1 end return c end)() == 1)

-- make sure that when index becomes nan mid-iteration, we correctly exit the loop (this is broken in Lua 5.1; future Lua versions fix this)
assert((function() local c = 0 for i=-math.huge,0,math.huge do c += 1 end return c end)() == 1)
assert((function() local c = 0 for i=math.huge,math.huge,-math.huge do c += 1 end return c end)() == 1)

-- generic for
-- ipairs
assert((function() local a = '' for k in ipairs({5, 6, 7}) do a = a .. k end return a end)() == "123")
assert((function() local a = '' for k,v in ipairs({5, 6, 7}) do a = a .. k end return a end)() == "123")
assert((function() local a = '' for k,v in ipairs({5, 6, 7}) do a = a .. v end return a end)() == "567")

-- ipairs with gaps
assert((function() local a = '' for k in ipairs({5, 6, 7, nil, 8}) do a = a .. k end return a end)() == "123")
assert((function() local a = '' for k,v in ipairs({5, 6, 7, nil, 8}) do a = a .. k end return a end)() == "123")
assert((function() local a = '' for k,v in ipairs({5, 6, 7, nil, 8}) do a = a .. v end return a end)() == "567")

-- manual ipairs/inext
local inext = ipairs({5,6,7})
assert(concat(inext({5,6,7}, 2)) == "3,7")

-- pairs on array
assert((function() local a = '' for k in pairs({5, 6, 7}) do a = a .. k end return a end)() == "123")
assert((function() local a = '' for k,v in pairs({5, 6, 7}) do a = a .. k end return a end)() == "123")
assert((function() local a = '' for k,v in pairs({5, 6, 7}) do a = a .. v end return a end)() == "567")

-- pairs on array with gaps
assert((function() local a = '' for k in pairs({5, 6, 7, nil, 8}) do a = a .. k end return a end)() == "1235")
assert((function() local a = '' for k,v in pairs({5, 6, 7, nil, 8}) do a = a .. k end return a end)() == "1235")
assert((function() local a = '' for k,v in pairs({5, 6, 7, nil, 8}) do a = a .. v end return a end)() == "5678")

-- pairs on table
assert((function() local a = {} for k in pairs({a=1, b=2, c=3}) do a[k] = 1 end return a.a + a.b + a.c end)() == 3)
assert((function() local a = {} for k,v in pairs({a=1, b=2, c=3}) do a[k] = 1 end return a.a + a.b + a.c end)() == 3)
assert((function() local a = {} for k,v in pairs({a=1, b=2, c=3}) do a[k] = v end return a.a + a.b + a.c end)() == 6)

-- pairs on mixed array/table + gaps in the array portion
-- note that a,b,c results in a,c,b during traversal since index is based on hash & size
assert((function() local a = {} for k,v in pairs({1, 2, 3, a=5, b=6, c=7}) do a[#a+1] = v end return table.concat(a, ',') end)() == "1,2,3,5,7,6")
assert((function() local a = {} for k,v in pairs({1, 2, 3, nil, 4, a=5, b=6, c=7}) do a[#a+1] = v end return table.concat(a, ',') end)() == "1,2,3,4,5,7,6")

-- pairs manually
assert((function() local a = '' for k in next,{5, 6, 7} do a = a .. k end return a end)() == "123")
assert((function() local a = '' for k,v in next,{5, 6, 7} do a = a .. k end return a end)() == "123")
assert((function() local a = '' for k,v in next,{5, 6, 7} do a = a .. v end return a end)() == "567")
assert((function() local a = {} for k in next,{a=1, b=2, c=3} do a[k] = 1 end return a.a + a.b + a.c end)() == 3)
assert((function() local a = {} for k,v in next,{a=1, b=2, c=3} do a[k] = 1 end return a.a + a.b + a.c end)() == 3)
assert((function() local a = {} for k,v in next,{a=1, b=2, c=3} do a[k] = v end return a.a + a.b + a.c end)() == 6)

-- too many vars
assert((function() local a = '' for k,v,p in pairs({a=1, b=2, c=3}) do a = a .. tostring(p) end return a end)() == "nilnilnil")

-- make sure break works
assert((function() local a = 1 for _ in pairs({1,2,3}) do a = a * 2 if a == 4 then break end end return a end)() == 4)
assert((function() local a = 1 for _ in pairs({1,2,3}) do a = a * 2 if a == 4 then break else end end return a end)() == 4)

-- make sure internal index is protected against modification
assert((function() local a = 1 for b in pairs({1,2,3}) do a = a * 2 b = nil end return a end)() == 8)

-- make sure custom iterators work! example is from PIL 7.1
function list_iter(t)
    local i = 0
    local n = table.getn(t)
    return function()
        i = i + 1
        if i <= n then return t[i] end
    end
end

assert((function() local a = '' for e in list_iter({4,2,1}) do a = a .. e end return a end)() == "421")

-- make sure multret works in context of pairs() - this is a very painful to handle combination due to complex internal details
assert((function() local function f() return {5,6,7},8,9,0 end local a = '' for k,v in ipairs(f()) do a = a .. v end return a end)() == "567")

-- table literals
-- basic tests
assert((function() local t = {} return #t end)() == 0)

assert((function() local t = {1, 2} return #t end)() == 2)
assert((function() local t = {1, 2} return t[1] + t[2] end)() == 3)

assert((function() local t = {data = 4} return t.data end)() == 4)
assert((function() local t = {[1+2] = 4} return t[3] end)() == 4)

assert((function() local t = {data = 4, [1+2] = 5} return t.data + t[3] end)() == 9)

assert((function() local t = {[1] = 1, [2] = 2} return t[1] + t[2] end)() == 3)

-- since table ctor is chunked in groups of 16, we should be careful with edge cases around that
assert((function() return table.concat({}, ',') end)() == "")
assert((function() return table.concat({1}, ',') end)() == "1")
assert((function() return table.concat({1,2}, ',') end)() == "1,2")
assert((function() return table.concat({1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15}, ',') end)() ==
    "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15")
assert((function() return table.concat({1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16}, ',') end)() == "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16")
assert((function() return table.concat({1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17}, ',') end)() == "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17")

-- some scripts rely on exact table traversal order; while it's evil to do so, let's check that it works
assert((function()
    local kSelectedBiomes = {
        ['Mountains'] = true,
        ['Canyons'] = true,
        ['Dunes'] = true,
        ['Arctic'] = true,
        ['Lavaflow'] = true,
        ['Hills'] = true,
        ['Plains'] = true,
        ['Marsh'] = true,
        ['Water'] = true,
    }
    local result = ""
    for k in pairs(kSelectedBiomes) do result = result .. k end
    return result
end)() == "ArcticDunesCanyonsWaterMountainsHillsLavaflowPlainsMarsh")

-- table literals may contain duplicate fields; the language doesn't specify assignment order but we currently assign left to right
assert((function() local t = {data = 4, data = nil, data = 42} return t.data end)() == 42)
assert((function() local t = {data = 4, data = nil, data = 42, data = nil} return t.data end)() == nil)

-- multiple returns
-- local=
assert((function() function foo() return 2, 3, 4 end local a, b, c = foo() return ''..a..b..c end)() == "234")
assert((function() function foo() return 2, 3, 4 end local a, b, c = 1, foo() return ''..a..b..c end)() == "123")
assert((function() function foo() return 2 end local a, b, c = 1, foo() return ''..a..b..tostring(c) end)() == "12nil")

-- assignments
assert((function() function foo() return 2, 3 end a, b, c, d = 1, foo() return ''..a..b..c..tostring(d) end)() == "123nil")
assert((function() function foo() return 2, 3 end local a, b, c, d a, b, c, d = 1, foo() return ''..a..b..c..tostring(d) end)() == "123nil")

-- varargs
-- local=
assert((function() function foo(...) local a, b, c = ... return a + b + c end return foo(1, 2, 3) end)() == 6)
assert((function() function foo(x, ...) local a, b, c = ... return a + b + c end return foo(1, 2, 3, 4) end)() == 9)

-- assignments
assert((function() function foo(...) a, b, c = ... return a + b + c end return foo(1, 2, 3) end)() == 6)
assert((function() function foo(x, ...) a, b, c = ... return a + b + c end return foo(1, 2, 3, 4) end)() == 9)

-- extra nils
assert((function() function foo(...) local a, b, c = ... return tostring(a) .. tostring(b) .. tostring(c) end return foo(1, 2) end)() == "12nil")

-- varargs + multiple returns
-- return
assert((function() function foo(...) return ... end return concat(foo(1, 2, 3)) end)() == "1,2,3")
assert((function() function foo(...) return ... end return foo() end)() == nil)
assert((function() function foo(a, ...) return a + 10, ... end return concat(foo(1, 2, 3)) end)() == "11,2,3")

-- call
assert((function() function foo(...) return ... end function bar(...) return foo(...) end return concat(bar(1, 2, 3)) end)() == "1,2,3")
assert((function() function foo(...) return ... end function bar(...) return foo(...) end return bar() end)() == nil)
assert((function() function foo(a, ...) return a + 10, ... end function bar(a, ...) return foo(a * 2, ...) end return concat(bar(1, 2, 3)) end)() == "12,2,3")

-- manual pack
assert((function() function pack(first, ...) if not first then return {} end local t = pack(...) table.insert(t, 1, first) return t end function foo(...) return pack(...) end return #foo(0, 1, 2) end)() == 3)

-- multret + table literals
-- basic tests
assert((function() function foo(...) return { ... } end return #(foo()) end)() == 0)
assert((function() function foo(...) return { ... } end return #(foo(1, 2, 3)) end)() == 3)
assert((function() function foo() return 1, 2, 3 end return #({foo()}) end)() == 3)

-- since table ctor is chunked in groups of 16, we should be careful with edge cases around that
assert((function() function foo() return 1, 2, 3 end return table.concat({foo()}, ',') end)() == "1,2,3")
assert((function() function foo() return 1, 2, 3 end return table.concat({1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, foo()}, ',') end)() == "1,2,3,4,5,6,7,8,9,10,11,12,13,14,1,2,3")
assert((function() function foo() return 1, 2, 3 end return table.concat({1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, foo()}, ',') end)() == "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,1,2,3")
assert((function() function foo() return 1, 2, 3 end return table.concat({1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, foo()}, ',') end)() == "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,1,2,3")
assert((function() function foo() return 1, 2, 3 end return table.concat({1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, foo()}, ',') end)() == "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,1,2,3")

-- table access
assert((function() local t = {6, 9, 7} return t[2] end)() == 9)
assert((function() local t = {6, 9, 7} return t[0] end)() == nil)
assert((function() local t = {6, 9, 7} return t[4] end)() == nil)
assert((function() local t = {6, 9, 7} return t[4.5] end)() == nil)
assert((function() local t = {6, 9, 7, [4.5]=11} return t[4.5] end)() == 11)
assert((function() local t = {6, 9, 7, a=11} return t['a'] end)() == 11)
assert((function() local t = {6, 9, 7} setmetatable(t, { __index = function(t,i) return i * 10 end }) return concat(t[2],t[5]) end)() == "9,50")

assert((function() local t = {6, 9, 7} t[2] = 10 return t[2] end)() == 10)
assert((function() local t = {6, 9, 7} t[0] = 5 return t[0] end)() == 5)
assert((function() local t = {6, 9, 7} t[4] = 10 return t[4] end)() == 10)
assert((function() local t = {6, 9, 7} t[4.5] = 10 return t[4.5] end)() == 10)
assert((function() local t = {6, 9, 7} t['a'] = 11 return t['a'] end)() == 11)
assert((function() local t = {6, 9, 7} setmetatable(t, { __newindex = function(t,i,v) rawset(t, i * 10, v) end }) t[1] = 17 t[5] = 1 return concat(t[1],t[5],t[50]) end)() == "17,nil,1")

-- userdata access
assert((function() local ud = newproxy(true) getmetatable(ud).__index = function(ud,i) return i * 10 end return ud[2] end)() == 20)
assert((function() local ud = newproxy(true) getmetatable(ud).__index = function() return function(self, i) return i * 10 end end return ud:meow(2) end)() == 20)

-- and/or
-- rhs is a constant
assert((function() local a = 1 a = a and 2 return a end)() == 2)
assert((function() local a = nil a = a and 2 return a end)() == nil)
assert((function() local a = 1 a = a or 2 return a end)() == 1)
assert((function() local a = nil a = a or 2 return a end)() == 2)

-- rhs is a local
assert((function() local a = 1 local b = 2 a = a and b return a end)() == 2)
assert((function() local a = nil local b = 2 a = a and b return a end)() == nil)
assert((function() local a = 1 local b = 2 a = a or b return a end)() == 1)
assert((function() local a = nil local b = 2 a = a or b return a end)() == 2)

-- rhs is a global (prevents optimizations)
assert((function() local a = 1 b = 2 a = a and b return a end)() == 2)
assert((function() local a = nil b = 2 a = a and b return a end)() == nil)
assert((function() local a = 1 b = 2 a = a or b return a end)() == 1)
assert((function() local a = nil b = 2 a = a or b return a end)() == 2)

-- table access: method calls + fake oop via mt
assert((function()
    local Class = {}
    Class.__index = Class

    function Class.new()
        local self = {}
        setmetatable(self, Class)

        self.field = 5

        return self
    end

    function Class:GetField()
        return self.field
    end

    local object = Class.new()
    return object:GetField()
end)() == 5)

-- table access: evil indexer
assert((function()
    local a = {5}
    local b = {6}
    local mt = { __index = function() return b[1] end }
    setmetatable(a, mt)
    b = a.hi
    return b
end)() == 6)

-- table access:  fast-path tests for array lookup
-- in-bounds array lookup shouldn't call into Lua, but if the element isn't there we'll still call the metatable
assert((function() local a = {9, [1.5] = 7} return a[1], a[2], a[1.5] end)() == 9,nil,7)
assert((function() local a = {9, [1.5] = 7} setmetatable(a, { __index = function() return 5 end }) return concat(a[1],a[2],a[1.5]) end)() == "9,5,7")
assert((function() local a = {9, nil, 11} setmetatable(a, { __index = function() return 5 end }) return concat(a[1],a[2],a[3],a[4]) end)() == "9,5,11,5")

-- namecall for userdata: technically not officially supported but hard to test in a different way!
-- warning: this test may break at any time as we may decide that we'll only use userdata-namecall on tagged user data objects
assert((function()
    local obj = newproxy(true)
    getmetatable(obj).__namecall = function(self, arg) return 42 + arg end
    return obj:Foo(10)
end)() == 52)
assert((function()
    local obj = newproxy(true)
    local t = {}
    setmetatable(t, { __call = function(self1, self2, arg) return 42 + arg end })
    getmetatable(obj).__namecall = t
    return obj:Foo(10)
end)() == 52)

-- namecall for oop to test fast paths
assert((function()
    local Class = {}
    Class.__index = Class

    function Class:new(klass, v) -- note, this isn't necessarily common but it exercises additional namecall paths
        local self = {value = v}
        setmetatable(self, Class)
        return self
    end

    function Class:get()
        return self.value
    end

    function Class:set(v)
        self.value = v
    end

    local n = Class:new(32)
    n:set(42)
    return n:get()
end)() == 42)

-- comparison
-- basic types
assert((function() a = nil return concat(a == nil, a ~= nil) end)() == "true,false")
assert((function() a = nil return concat(a == 1, a ~= 1) end)() == "false,true")
assert((function() a = 1 return concat(a == 1, a ~= 1) end)() == "true,false")
assert((function() a = 1 return concat(a == 2, a ~= 2) end)() == "false,true")
assert((function() a = true return concat(a == true, a ~= true) end)() == "true,false")
assert((function() a = true return concat(a == false, a ~= false) end)() == "false,true")
assert((function() a = 'a' return concat(a == 'a', a ~= 'a') end)() == "true,false")
assert((function() a = 'a' return concat(a == 'b', a ~= 'b') end)() == "false,true")

-- tables, reference equality (no mt)
assert((function() a = {} return concat(a == a, a ~= a) end)() == "true,false")
assert((function() a = {} b = {} return concat(a == b, a ~= b) end)() == "false,true")

-- tables, reference equality (mt without __eq)
assert((function() a = {} setmetatable(a, {}) return concat(a == a, a ~= a) end)() == "true,false")
assert((function() a = {} b = {} mt = {} setmetatable(a, mt) setmetatable(b, mt) return concat(a == b, a ~= b) end)() == "false,true")

-- tables, __eq with same mt/different mt but same function/different function
assert((function() a = {} b = {} mt = { __eq = function(l, r) return #l == #r end } setmetatable(a, mt) setmetatable(b, mt) return concat(a == b, a ~= b) end)() == "true,false")
assert((function() a = {} b = {} function eq(l, r) return #l == #r end setmetatable(a, {__eq = eq}) setmetatable(b, {__eq = eq}) return concat(a == b, a ~= b) end)() == "true,false")
assert((function() a = {} b = {} setmetatable(a, {__eq = function(l, r) return #l == #r end}) setmetatable(b, {__eq = function(l, r) return #l == #r end}) return concat(a == b, a ~= b) end)() == "false,true")

-- userdata, reference equality (no mt or mt.__eq)
assert((function() a = newproxy() return concat(a == newproxy(),a ~= newproxy()) end)() == "false,true")
assert((function() a = newproxy(true) return concat(a == newproxy(true),a ~= newproxy(true)) end)() == "false,true")

-- rawequal
assert(rawequal(true, 5) == false)
assert(rawequal(nil, nil) == true)
assert(rawequal(true, false) == false)
assert(rawequal(true, true) == true)
assert(rawequal(0, -0) == true)
assert(rawequal(1, 2) == false)
assert(rawequal("a", "a") == true)
assert(rawequal("a", "b") == false)
assert((function() a = {} b = {} mt = { __eq = function(l, r) return #l == #r end } setmetatable(a, mt) setmetatable(b, mt) return concat(a == b, rawequal(a, b)) end)() == "true,false")

-- rawequal fallback
assert(concat(pcall(rawequal, "a", "a")) == "true,true")
assert(concat(pcall(rawequal, "a", "b")) == "true,false")
assert(concat(pcall(rawequal, "a", nil)) == "true,false")
assert(pcall(rawequal, "a") == false)

-- metatable ops
local function vec3t(x, y, z)
    return setmetatable({x=x, y=y, z=z}, {
        __add = function(l, r) return vec3t(l.x + r.x, l.y + r.y, l.z + r.z) end,
        __sub = function(l, r) return vec3t(l.x - r.x, l.y - r.y, l.z - r.z) end,
        __mul = function(l, r) return type(r) == "number" and vec3t(l.x * r, l.y * r, l.z * r) or vec3t(l.x * r.x, l.y * r.y, l.z * r.z) end,
        __div = function(l, r) return type(r) == "number" and vec3t(l.x / r, l.y / r, l.z / r) or vec3t(l.x / r.x, l.y / r.y, l.z / r.z) end,
        __idiv = function(l, r) return type(r) == "number" and vec3t(l.x // r, l.y // r, l.z // r) or vec3t(l.x // r.x, l.y // r.y, l.z // r.z) end,
        __unm = function(v) return vec3t(-v.x, -v.y, -v.z) end,
        __tostring = function(v) return string.format("%g, %g, %g", v.x, v.y, v.z) end
    })
end

-- reg vs reg
assert((function() return tostring(vec3t(1,2,3) + vec3t(4,5,6)) end)() == "5, 7, 9")
assert((function() return tostring(vec3t(1,2,3) - vec3t(4,5,6)) end)() == "-3, -3, -3")
assert((function() return tostring(vec3t(1,2,3) * vec3t(4,5,6)) end)() == "4, 10, 18")
assert((function() return tostring(vec3t(1,2,3) / vec3t(2,4,8)) end)() == "0.5, 0.5, 0.375")
assert((function() return tostring(vec3t(1,2,3) // vec3t(2,4,2)) end)() == "0, 0, 1")
assert((function() return tostring(vec3t(1,2,3) // vec3t(-2,-4,-2)) end)() == "-1, -1, -2")

-- reg vs constant
assert((function() return tostring(vec3t(1,2,3) * 2) end)() == "2, 4, 6")
assert((function() return tostring(vec3t(1,2,3) / 2) end)() == "0.5, 1, 1.5")
assert((function() return tostring(vec3t(1,2,3) // 2) end)() == "0, 1, 1")

-- unary
assert((function() return tostring(-vec3t(1,2,3)) end)() == "-1, -2, -3")

-- string comparison
assert((function() function cmp(a,b) return a<b,a<=b,a>b,a>=b end return concat(cmp('a', 'b')) end)() == "true,true,false,false")
assert((function() function cmp(a,b) return a<b,a<=b,a>b,a>=b end return concat(cmp('a', 'a')) end)() == "false,true,false,true")
assert((function() function cmp(a,b) return a<b,a<=b,a>b,a>=b end return concat(cmp('a', '')) end)() == "false,false,true,true")
assert((function() function cmp(a,b) return a<b,a<=b,a>b,a>=b end return concat(cmp('', '\\0')) end)() == "true,true,false,false")
assert((function() function cmp(a,b) return a<b,a<=b,a>b,a>=b end return concat(cmp('abc', 'abd')) end)() == "true,true,false,false")
assert((function() function cmp(a,b) return a<b,a<=b,a>b,a>=b end return concat(cmp('ab\\0c', 'ab\\0d')) end)() == "true,true,false,false")
assert((function() function cmp(a,b) return a<b,a<=b,a>b,a>=b end return concat(cmp('ab\\0c', 'ab\\0')) end)() == "false,false,true,true")
assert((function() function cmp(a,b) return a<b,a<=b,a>b,a>=b end return concat(cmp('\\0a', '\\0b')) end)() == "true,true,false,false")
assert((function() function cmp(a,b) return a<b,a<=b,a>b,a>=b end return concat(cmp('a', 'a\\0')) end)() == "true,true,false,false")
assert((function() function cmp(a,b) return a<b,a<=b,a>b,a>=b end return concat(cmp('a', '\200')) end)() == "true,true,false,false")

-- array access
assert((function() local a = {4,5,6} return a[3] end)() == 6)
assert((function() local a = {4,5,nil,6} return a[3] end)() == nil)
assert((function() local a = {4,5,nil,6} setmetatable(a, { __index = function() return 42 end }) return a[4] end)() == 6)
assert((function() local a = {4,5,nil,6} setmetatable(a, { __index = function() return 42 end }) return a[3] end)() == 42)
assert((function() local a = {4,5,6} a[3] = 8 return a[3] end)() == 8)
assert((function() local a = {4,5,nil,6} a[3] = 8 return a[3] end)() == 8)
assert((function() local a = {4,5,nil,6} setmetatable(a, { __newindex = function(t,i) rawset(t,i,42) end }) a[4] = 0 return a[4] end)() == 0)
assert((function() local a = {4,5,nil,6} setmetatable(a, { __newindex = function(t,i) rawset(t,i,42) end }) a[3] = 0 return a[3] end)() == 42)

-- array index for literal
assert((function() local a = {4, 5, nil, 6} return concat(a[1], a[3], a[4], a[100]) end)() == "4,nil,6,nil")
assert((function() local a = {4, 5, nil, 6} a[1] = 42 a[3] = 0 a[100] = 75 return concat(a[1], a[3], a[75], a[100]) end)() == "42,0,nil,75")

-- load error
assert((function() return concat(loadstring('hello world')) end)() == "nil,[string \"hello world\"]:1: Incomplete statement: expected assignment or a function call")

-- many arguments & locals
function f(p1, p2, p3, p4, p5, p6, p7, p8, p9, p10,
    p11, p12, p13, p14, p15, p16, p17, p18, p19, p20,
    p21, p22, p23, p24, p25, p26, p27, p28, p29, p30,
    p31, p32, p33, p34, p35, p36, p37, p38, p39, p40,
    p41, p42, p43, p44, p45, p46, p48, p49, p50, ...)
    local a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14
end

assert(f() == nil)

-- upvalues & loops (validates timely closing)
assert((function()
    local res = {}

    for i=1,5 do
        res[#res+1] = (function() return i end)
    end

    local sum = 0
    for i,f in pairs(res) do sum = sum + f() end

    return sum
end)() == 15)

assert((function()
    local res = {}

    for i in ipairs({1,2,3,4,5}) do
        res[#res+1] =(function() return i end)
    end

    local sum = 0
    for i,f in pairs(res) do sum = sum + f() end

    return sum
end)() == 15)

assert((function()
    local res = {}

    local i = 0
    while i <= 5 do
        local j = i
        res[#res+1] = (function() return j end)
        i = i + 1
    end

    local sum = 0
    for i,f in pairs(res) do sum = sum + f() end

    return sum
end)() == 15)

assert((function()
    local res = {}

    local i = 0
    repeat
        local j = i
        res[#res+1] = (function() return j end)
        i = i + 1
    until i > 5

    local sum = 0
    for i,f in pairs(res) do sum = sum + f() end

    return sum
end)() == 15)

-- upvalues & loops & break!
assert((function()
    local res = {}

    for i=1,10 do
        res[#res+1] = (function() return i end)
        if i == 5 then
            break
        end
    end

    local sum = 0
    for i,f in pairs(res) do sum = sum + f() end

    return sum
end)() == 15)

assert((function()
    local res = {}

    for i in ipairs({1,2,3,4,5,6,7,8,9,10}) do
        res[#res+1] =(function() return i end)
        if i == 5 then
            break
        end
    end

    local sum = 0
    for i,f in pairs(res) do sum = sum + f() end

    return sum
end)() == 15)

assert((function()
    local res = {}

    local i = 0
    while i < 10 do
        local j = i
        res[#res+1] = (function() return j end)
        if i == 5 then
            break
        end
        i = i + 1
    end

    local sum = 0
    for i,f in pairs(res) do sum = sum + f() end

    return sum
end)() == 15)

assert((function()
    local res = {}

    local i = 0
    repeat
        local j = i
        res[#res+1] = (function() return j end)
        if i == 5 then
            break
        end
        i = i + 1
    until i >= 10

    local sum = 0
    for i,f in pairs(res) do sum = sum + f() end

    return sum
end)() == 15)

-- ipairs will not iterate through hash part
assert((function()
    local arr = { [1] = 1, [42] = 42, x = 10 }
    local sum = 0
    for i,v in ipairs(arr) do
    sum = sum + v
    end
    return sum
end)() == 1)

-- the reason why this test is interesting is it ensures we do correct mutability analysis for locals
local function chainTest(n)
     local first = nil
     local last = nil

     -- Build chain of n equality constraints
     for i = 0, n do
            local name = "v" .. i;
            if i == 0 then first = name end
            if i == n then last = name end
     end

     return concat(first, last)
end

assert(chainTest(100) == "v0,v100")

-- this validates import fallbacks
assert(idontexist == nil)
assert(math.idontexist == nil)
assert(pcall(function() return idontexist.a end) == false)
assert(pcall(function() return math.pow.a end) == false)
assert(pcall(function() return math.a.b end) == false)

-- make sure that NaN is preserved by the bytecode compiler
local realnan = tostring(math.abs(0)/math.abs(0))
assert(tostring(0/0*0) == realnan)
assert(tostring((-1)^(1/2)) == realnan)

-- make sure that negative zero is preserved by bytecode compiler
assert(tostring(0) == "0")
assert(tostring(-0) == "-0")

-- test newline handling in long strings
assert((function()
    local s1 = [[
]]
    local s2 = [[

]]
     local s3 = [[
foo
bar]]
     local s4 = [[
foo
bar
]]
    return concat(s1,s2,s3,s4)
end)() == ",\n,foo\nbar,foo\nbar\n")

-- fastcall
-- positive tests for all simple examples; note that in this case the call is a multret call (nresults=LUA_MULTRET)
assert((function() return math.abs(-5) end)() == 5)
assert((function() local abs = math.abs return abs(-5) end)() == 5)
assert((function() local abs = math.abs function foo() return abs(-5) end return foo() end)() == 5)

-- vararg testing - in this case nparams = LUA_MULTRET and it gets adjusted before execution
assert((function() function foo(...) return math.abs(...) end return foo(-5) end)() == 5)
assert((function() function foo(...) local abs = math.abs return abs(...) end return foo(-5) end)() == 5)
assert((function() local abs = math.abs function foo(...) return abs(...) end return foo(-5) end)() == 5)

-- NOTE: getfenv breaks fastcalls for the remainder of the source! hence why this is delayed until the end
function testgetfenv()
    getfenv()

    -- declare constant so that at O2 this test doesn't interfere with constant folding which we can't deoptimize
    local negfive negfive = -5

    -- getfenv breaks fastcalls (we assume we can't rely on knowing the semantics), but behavior shouldn't change
    assert((function() return math.abs(negfive) end)() == 5)
    assert((function() local abs = math.abs return abs(negfive) end)() == 5)
    assert((function() local abs = math.abs function foo() return abs(negfive) end return foo() end)() == 5)

    -- ... unless you actually reassign the function :D
    getfenv().math = { abs = function(n) return n*n end }
    assert((function() return math.abs(negfive) end)() == 25)
    assert((function() local abs = math.abs return abs(negfive) end)() == 25)
    assert((function() local abs = math.abs function foo() return abs(negfive) end return foo() end)() == 25)
end

-- you need to have enough arguments and arguments of the right type; if you don't, we'll fallback to the regular code. This checks coercions
-- first to make sure all fallback paths work
assert((function() return math.abs('-5') end)() == 5)
assert((function() local abs = math.abs return abs('-5') end)() == 5)
assert((function() local abs = math.abs function foo() return abs('-5') end return foo() end)() == 5)

-- if you don't have enough arguments or types are wrong, we fall back to the regular execution; this checks that the error generated is actually correct
assert(concat(pcall(function() return math.abs() end)):match("missing argument #1 to 'abs'"))
assert(concat(pcall(function() return math.abs(nil) end)):match("invalid argument #1 to 'abs'"))
assert(concat(pcall(function() return math.abs({}) end)):match("invalid argument #1 to 'abs'"))

-- very large unpack
assert(select('#', table.unpack({1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1})) == 263)

-- basic continue in for/while/repeat loops
assert((function() local a = 1 for i=1,8 do a = a + 1 if a < 5 then continue end a = a * 2 end return a end)() == 190)
assert((function() local a = 1 while a < 100 do a = a + 1 if a < 5 then continue end a = a * 2 end return a end)() == 190)
assert((function() local a = 1 repeat a = a + 1 if a < 5 then continue end a = a * 2 until a > 100 return a end)() == 190)

-- upvalues, loops, continue
assert((function()
    local res = {}

    for i=1,10 do
        res[#res+1] = (function() return i end)
        if i == 5 then
            continue
        end
        i = i * 2
    end

    local sum = 0
    for i,f in pairs(res) do sum = sum + f() end

    return sum
end)() == 105)

assert((function()
    local res = {}

    for i in ipairs({1,2,3,4,5,6,7,8,9,10}) do
        res[#res+1] =(function() return i end)
        if i == 5 then
            continue
        end
        i = i * 2
    end

    local sum = 0
    for i,f in pairs(res) do sum = sum + f() end

    return sum
end)() == 105)

assert((function()
    local res = {}

    local i = 1
    while i <= 10 do
        local j = i
        res[#res+1] = (function() return j end)
        if i == 5 then
            i = i + 1
            continue
        end
        i = i + 1
        j = j * 2
    end

    local sum = 0
    for i,f in pairs(res) do sum = sum + f() end

    return sum
end)() == 105)

assert((function()
    local res = {}

    local i = 1
    repeat
        local j = i
        res[#res+1] = (function() return j end)
        if i == 5 then
            i = i + 1
            continue
        end
        i = i + 1
        j = j * 2
    until i > 10

    local sum = 0
    for i,f in pairs(res) do sum = sum + f() end

    return sum
end)() == 105)

-- shrinking array part
assert((function()
    local t = table.create(100, 42)
    for i=1,90 do t[i] = nil end
    t[101] = 42
    local sum = 0
    for _,v in ipairs(t) do sum += v end
    for _,v in pairs(t) do sum += v end
    return sum
end)() == 462)

-- upvalues: recursive capture
assert((function() local function fact(n) return n < 1 and 1 or n * fact(n-1) end return fact(5) end)() == 120)

-- basic compound assignment
assert((function()
    local a = 1
    b = 2
    local c = { value = 3 }
    local d = { 4 }
    local e = 3
    local f = 2

    a += 5
    b -= a
    c.value *= 3
    d[1] /= b
    e %= 2
    f ^= 4

    return concat(a,b,c.value,d[1],e,f)
end)() == "6,-4,9,-1,1,16")

-- compound concat
assert((function()
    local a = 'a'

    a ..= 'b'
    a ..= 'c' .. 'd'
    a ..= 'e' .. 'f' .. a

    return a
end)() == "abcdefabcd")

-- compound assignment with side effects validates lhs is evaluated once
assert((function()
    local res = { 1, 2, 3 }
    local count = 0

    res[(function() count += 1 return count end)()] += 5
    res[(function() count += 1 return count end)()] += 6
    res[(function() count += 1 return count end)()] += 7

    return table.concat(res, ',')
end)() == "6,8,10")

-- checking for a CFG issue that was missed in IR
assert((function(b)
    local res = 0

    if b then
        for i = 1, 100 do
            res += i
        end
    else
        res += 100000
    end

    return res
end)(true) == 5050)

-- typeof and type require an argument
assert(pcall(typeof) == false)
assert(pcall(type) == false)

function nothing() end

assert(pcall(function() return typeof(nothing()) end) == false)
assert(pcall(function() return type(nothing()) end) == false)

-- typeof == type in absence of custom userdata
assert(concat(typeof(5), typeof(nil), typeof({}), typeof(newproxy())) == "number,nil,table,userdata")

-- type/typeof/newproxy interaction with metatables: __type doesn't work intentionally to avoid spoofing
assert((function()
    local ud = newproxy(true)
    getmetatable(ud).__type = "number"

    return concat(type(ud),typeof(ud))
end)() == "userdata,userdata")

testgetfenv() -- DONT MOVE THIS LINE

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print("testing bitwise operations")

local function noinline(x, ...) local s, r = pcall(function(y) return y end, x) return r end

assert(bit32.band() == bit32.bnot(0))
assert(bit32.btest() == true)
assert(bit32.bor() == 0)
assert(bit32.bxor() == 0)

assert(bit32.band() == bit32.band(0xffffffff))
assert(bit32.band(1,2) == 0)


-- out-of-range numbers
assert(bit32.band(-1) == 0xffffffff)
assert(bit32.band(2^33 - 1) == 0xffffffff)
assert(bit32.band(-2^33 - 1) == 0xffffffff)
assert(bit32.band(2^33 + 1) == 1)
assert(bit32.band(-2^33 + 1) == 1)
assert(bit32.band(-2^40) == 0)
assert(bit32.band(2^40) == 0)
assert(bit32.band(-2^40 - 2) == 0xfffffffe)
assert(bit32.band(2^40 - 4) == 0xfffffffc)

assert(bit32.band(noinline(-1)) == 0xffffffff)
assert(bit32.band(noinline(2^33 - 1)) == 0xffffffff)
assert(bit32.band(noinline(-2^33 - 1)) == 0xffffffff)
assert(bit32.band(noinline(2^33 + 1)) == 1)
assert(bit32.band(noinline(-2^33 + 1)) == 1)
assert(bit32.band(noinline(-2^40)) == 0)
assert(bit32.band(noinline(2^40)) == 0)
assert(bit32.band(noinline(-2^40 - 2)) == 0xfffffffe)
assert(bit32.band(noinline(2^40 - 4)) == 0xfffffffc)

assert(bit32.lrotate(0, -1) == 0)
assert(bit32.lrotate(0, 7) == 0)
assert(bit32.lrotate(0x12345678, 4) == 0x23456781)
assert(bit32.rrotate(0x12345678, -4) == 0x23456781)
assert(bit32.lrotate(0x12345678, -8) == 0x78123456)
assert(bit32.rrotate(0x12345678, 8) == 0x78123456)
assert(bit32.lrotate(0xaaaaaaaa, 2) == 0xaaaaaaaa)
assert(bit32.lrotate(0xaaaaaaaa, -2) == 0xaaaaaaaa)

assert(bit32.lrotate(noinline(0), -1) == 0)
assert(bit32.lrotate(noinline(0), 7) == 0)
assert(bit32.lrotate(noinline(0x12345678), 4) == 0x23456781)
assert(bit32.rrotate(noinline(0x12345678), -4) == 0x23456781)
assert(bit32.lrotate(noinline(0x12345678), -8) == 0x78123456)
assert(bit32.rrotate(noinline(0x12345678), 8) == 0x78123456)
assert(bit32.lrotate(noinline(0xaaaaaaaa), 2) == 0xaaaaaaaa)
assert(bit32.lrotate(noinline(0xaaaaaaaa), -2) == 0xaaaaaaaa)

for i = -50, 50 do
  assert(bit32.lrotate(0x89abcdef, i) == bit32.lrotate(0x89abcdef, i%32))
end

local function lrotateregression1(x: number)
  local y = bit32.bxor(x, 0x12345)
  return bit32.lrotate(y, y)
end
assert(lrotateregression1(noinline(0)) == 0x2468a0)

assert(bit32.lshift(0x12345678, 4) == 0x23456780)
assert(bit32.lshift(0x12345678, 8) == 0x34567800)
assert(bit32.lshift(0x12345678, -4) == 0x01234567)
assert(bit32.lshift(0x12345678, -8) == 0x00123456)
assert(bit32.lshift(0x12345678, 32) == 0)
assert(bit32.lshift(0x12345678, -32) == 0)
assert(bit32.rshift(0x12345678, 4) == 0x01234567)
assert(bit32.rshift(0x12345678, 8) == 0x00123456)
assert(bit32.rshift(0x12345678, 32) == 0)
assert(bit32.rshift(0x12345678, -32) == 0)
assert(bit32.arshift(0x12345678, 0) == 0x12345678)
assert(bit32.arshift(0x12345678, 1) == 0x12345678 / 2)
assert(bit32.arshift(0x12345678, -1) == 0x12345678 * 2)
assert(bit32.arshift(-1, 1) == 0xffffffff)
assert(bit32.arshift(-1, 24) == 0xffffffff)
assert(bit32.arshift(-1, 32) == 0xffffffff)
assert(bit32.arshift(-1, -1) == (-1 * 2) % 2^32)

assert(bit32.lshift(noinline(0x12345678), 4) == 0x23456780)
assert(bit32.lshift(noinline(0x12345678), 8) == 0x34567800)
assert(bit32.lshift(noinline(0x12345678), -4) == 0x01234567)
assert(bit32.lshift(noinline(0x12345678), -8) == 0x00123456)
assert(bit32.lshift(noinline(0x12345678), 32) == 0)
assert(bit32.lshift(noinline(0x12345678), -32) == 0)
assert(bit32.rshift(noinline(0x12345678), 4) == 0x01234567)
assert(bit32.rshift(noinline(0x12345678), 8) == 0x00123456)
assert(bit32.rshift(noinline(0x12345678), 32) == 0)
assert(bit32.rshift(noinline(0x12345678), -32) == 0)
assert(bit32.arshift(noinline(0x12345678), 0) == 0x12345678)
assert(bit32.arshift(noinline(0x12345678), 1) == 0x12345678 / 2)
assert(bit32.arshift(noinline(0x12345678), -1) == 0x12345678 * 2)
assert(bit32.arshift(noinline(-1), 1) == 0xffffffff)
assert(bit32.arshift(noinline(-1), 24) == 0xffffffff)
assert(bit32.arshift(noinline(-1), 32) == 0xffffffff)
assert(bit32.arshift(noinline(-1), -1) == (-1 * 2) % 2^32)

print("+")
-- some special cases
local c = {0, 1, 2, 3, 10, 0x80000000, 0xaaaaaaaa, 0x55555555,
           0xffffffff, 0x7fffffff}

for _, b in pairs(c) do
  assert(bit32.band(b) == b)
  assert(bit32.band(b, b) == b)
  assert(bit32.btest(b, b) == (b ~= 0))
  assert(bit32.band(b, b, b) == b)
  assert(bit32.btest(b, b, b) == (b ~= 0))
  assert(bit32.band(b, bit32.bnot(b)) == 0)
  assert(bit32.bor(b, bit32.bnot(b)) == bit32.bnot(0))
  assert(bit32.bor(b) == b)
  assert(bit32.bor(b, b) == b)
  assert(bit32.bor(b, b, b) == b)
  assert(bit32.bxor(b) == b)
  assert(bit32.bxor(b, b) == 0)
  assert(bit32.bxor(b, 0) == b)
  assert(bit32.bxor(b, b, b) == b)
  assert(bit32.bxor(b, b, b, b) == 0)
  assert(bit32.bnot(b) ~= b)
  assert(bit32.bnot(bit32.bnot(b)) == b)
  assert(bit32.bnot(b) == 2^32 - 1 - b)
  assert(bit32.lrotate(b, 32) == b)
  assert(bit32.rrotate(b, 32) == b)
  assert(bit32.lshift(bit32.lshift(b, -4), 4) == bit32.band(b, bit32.bnot(0xf)))
  assert(bit32.rshift(bit32.rshift(b, 4), -4) == bit32.band(b, bit32.bnot(0xf)))
  for i = -40, 40 do
    assert(bit32.lshift(b, i) == math.floor((b * 2^i) % 2^32))
  end
end

assert(not pcall(bit32.band, {}))
assert(not pcall(bit32.bnot, "a"))
assert(not pcall(bit32.lshift, 45))
assert(not pcall(bit32.lshift, 45, print))
assert(not pcall(bit32.rshift, 45, print))

print("+")


-- testing extract/replace

assert(bit32.extract(0x12345678, 0, 4) == 8)
assert(bit32.extract(0x12345678, 4, 4) == 7)
assert(bit32.extract(0xa0001111, 28, 4) == 0xa)
assert(bit32.extract(0xa0001111, 31, 1) == 1)
assert(bit32.extract(0x50000111, 31, 1) == 0)
assert(bit32.extract(0xf2345679, 0, 32) == 0xf2345679)
assert(bit32.extract(0xa0001111, 0) == 1)
assert(bit32.extract(0xa0001111, 16) == 0)
assert(bit32.extract(0xa0001111, 31) == 1)
assert(bit32.extract(42, 1, 3) == 5)

assert(bit32.extract(noinline(0x12345678), 0, 4) == 8)
assert(bit32.extract(0x12345678, noinline(0), 4) == 8)
assert(bit32.extract(0x12345678, 0, noinline(4)) == 8)
assert(bit32.extract(noinline(0x12345678), 4, 4) == 7)
assert(bit32.extract(noinline(0xa0001111), 28, 4) == 0xa)
assert(bit32.extract(noinline(0xa0001111), 31, 1) == 1)
assert(bit32.extract(noinline(0x50000111), 31, 1) == 0)
assert(bit32.extract(noinline(0xf2345679), 0, 32) == 0xf2345679)
assert(bit32.extract(noinline(0xa0001111), 0) == 1)
assert(bit32.extract(noinline(0xa0001111), 16) == 0)
assert(bit32.extract(noinline(0xa0001111), 31) == 1)
assert(bit32.extract(noinline(42), 1, 3) == 5)

local pos pos = 1
assert(bit32.extract(42, pos, 3) == 5) -- test bit32.extract builtin instead of bit32.extractk

assert(not pcall(bit32.extract, 0, -1))
assert(not pcall(bit32.extract, 0, 32))
assert(not pcall(bit32.extract, 0, 0, 33))
assert(not pcall(bit32.extract, 0, 31, 2))

assert(bit32.replace(0x12345678, 5, 28, 4) == 0x52345678)
assert(bit32.replace(0x12345678, 0x87654321, 0, 32) == 0x87654321)
assert(bit32.replace(0, 1, 2) == 2^2)
assert(bit32.replace(0, -1, 4) == 2^4)
assert(bit32.replace(-1, 0, 31) == 2^31 - 1)
assert(bit32.replace(-1, 0, 1, 2) == 2^32 - 7)

assert(bit32.replace(noinline(0x12345678), 5, 28, 4) == 0x52345678)
assert(bit32.replace(0x12345678, noinline(5), 28, 4) == 0x52345678)
assert(bit32.replace(0x12345678, 5, noinline(28), 4) == 0x52345678)
assert(bit32.replace(0x12345678, 5, 28, noinline(4)) == 0x52345678)
assert(bit32.replace(noinline(0x12345678), 0x87654321, 0, 32) == 0x87654321)
assert(bit32.replace(noinline(0), 1, 2) == 2^2)
assert(bit32.replace(noinline(0), -1, 4) == 2^4)
assert(bit32.replace(noinline(-1), 0, 31) == 2^31 - 1)
assert(bit32.replace(noinline(-1), 0, 1, 2) == 2^32 - 7)

-- testing countlz/countrc
assert(bit32.countlz(0) == 32)
assert(bit32.countlz(42) == 26)
assert(bit32.countlz(0xffffffff) == 0)
assert(bit32.countlz(0x80000000) == 0)
assert(bit32.countlz(0x7fffffff) == 1)

assert(bit32.countlz(noinline(0)) == 32)
assert(bit32.countlz(noinline(42)) == 26)
assert(bit32.countlz(noinline(0xffffffff)) == 0)
assert(bit32.countlz(noinline(0x80000000)) == 0)
assert(bit32.countlz(noinline(0x7fffffff)) == 1)

assert(bit32.countrz(0) == 32)
assert(bit32.countrz(1) == 0)
assert(bit32.countrz(42) == 1)
assert(bit32.countrz(0x80000000) == 31)
assert(bit32.countrz(0x40000000) == 30)
assert(bit32.countrz(0x7fffffff) == 0)

assert(bit32.countrz(noinline(0)) == 32)
assert(bit32.countrz(noinline(1)) == 0)
assert(bit32.countrz(noinline(42)) == 1)
assert(bit32.countrz(noinline(0x80000000)) == 31)
assert(bit32.countrz(noinline(0x40000000)) == 30)
assert(bit32.countrz(noinline(0x7fffffff)) == 0)

-- testing byteswap
assert(bit32.byteswap(0x10203040) == 0x40302010)
assert(bit32.byteswap(0) == 0)
assert(bit32.byteswap(-1) == 0xffffffff)

assert(bit32.byteswap(noinline(0x10203040)) == 0x40302010)
assert(bit32.byteswap(noinline(0)) == 0)
assert(bit32.byteswap(noinline(-1)) == 0xffffffff)

-- bit32.bor(n, 0) must clear top bits
-- we check this obscuring the constant through a global to make sure this gets evaluated fully
high32 = 0x42_1234_5678
assert(bit32.bor(high32, 0) == 0x1234_5678)

--[[
This test verifies a fix in luauF_replace() where if the 4th
parameter was not a number, but the first three are numbers, it will
cause the Luau math library to crash.
]]--

assert(bit32.replace(-1, 0, 1, "2") == 2^32 - 7)

-- many of the tests above go through fastcall path
-- to make sure the basic implementations are also correct we test some functions with string->number coercions
assert(bit32.lrotate("0x12345678", 4) == 0x23456781)
assert(bit32.rrotate("0x12345678", -4) == 0x23456781)
assert(bit32.arshift("0x12345678", 1) == 0x12345678 / 2)
assert(bit32.arshift("-1", 32) == 0xffffffff)
assert(bit32.arshift("-1", 1) == 0xffffffff)
assert(bit32.bnot("1") == 0xfffffffe)
assert(bit32.band("1", 3) == 1)
assert(bit32.band(1, "3") == 1)
assert(bit32.band(1, 3, "5") == 1)
assert(bit32.bor("1", 2) == 3)
assert(bit32.bor(1, "2") == 3)
assert(bit32.bor(1, 3, "5") == 7)
assert(bit32.bxor("1", 3) == 2)
assert(bit32.bxor(1, "3") == 2)
assert(bit32.bxor(1, 3, "5") == 7)
assert(bit32.btest(1, "3") == true)
assert(bit32.btest("1", 3) == true)
assert(bit32.countlz("42") == 26)
assert(bit32.countrz("42") == 1)
assert(bit32.extract("42", 1, 3) == 5)
assert(bit32.byteswap("0xa1b2c3d4") == 0xd4c3b2a1)

return('OK')

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print("testing byte buffer library")

function call(fn, ...)
  local ok, res = pcall(fn, ...)
  assert(ok)
  return res
end

function ecall(fn, ...)
  local ok, err = pcall(fn, ...)
  assert(not ok)
  return err:sub((err:find(": ") or -1) + 2, #err)
end

local function simple_byte_reads()
  local native_check = is_native_if_supported()
  local b = buffer.create(1024)

  assert(buffer.len(b) == 1024)

  assert(buffer.readi8(b, 5) == 0)
  buffer.writei8(b, 10, 32)
  assert(buffer.readi8(b, 10) == 32)
  buffer.writei8(b, 15, 5)
  buffer.writei8(b, 14, 4)
  buffer.writei8(b, 13, 3)
  buffer.writei8(b, 12, 2)
  buffer.writei8(b, 11, 1)
  assert(buffer.readi8(b, 11) == 1)
  assert(buffer.readi8(b, 12) == 2)
  assert(buffer.readi8(b, 13) == 3)
  assert(buffer.readi8(b, 14) == 4)
  assert(buffer.readi8(b, 15) == 5)

  local x = buffer.readi8(b, 14) + buffer.readi8(b, 13)
  assert(x == 7)

  buffer.writei8(b, 16, x)

  assert(not native_check or is_native_if_supported())
end

simple_byte_reads()

local function offset_byte_reads(start: number)
  local native_check = is_native_if_supported()
  local b = buffer.create(1024)

  buffer.writei8(b, start, 32)
  assert(buffer.readi8(b, start) == 32)
  buffer.writei8(b, start + 5, 5)
  buffer.writei8(b, start + 4, 4)
  buffer.writei8(b, start + 3, 3)
  buffer.writei8(b, start + 2, 2)
  buffer.writei8(b, start + 1, 1)
  assert(buffer.readi8(b, start + 1) == 1)
  assert(buffer.readi8(b, start + 2) == 2)
  assert(buffer.readi8(b, start + 3) == 3)
  assert(buffer.readi8(b, start + 4) == 4)
  assert(buffer.readi8(b, start + 5) == 5)

  local x = buffer.readi8(b, start + 4) + buffer.readi8(b, start + 3)
  assert(x == 7)

  assert(not native_check or is_native_if_supported())
end

offset_byte_reads(5)
offset_byte_reads(30)

local function simple_float_reinterpret()
  local native_check = is_native_if_supported()
  local b = buffer.create(1024)

  buffer.writei32(b, 10, 0x3f800000)
  local one = buffer.readf32(b, 10)
  assert(one == 1.0)

  buffer.writef32(b, 10, 2.75197)
  local magic = buffer.readi32(b, 10)
  assert(magic == 0x40302047)

  buffer.writef32(b, 10, one)
  local magic2 = buffer.readi32(b, 10)

  assert(magic2 == 0x3f800000)

  assert(not native_check or is_native_if_supported())
end

simple_float_reinterpret()

local function simple_double_reinterpret()
  local native_check = is_native_if_supported()
  local b = buffer.create(1024)

  buffer.writei32(b, 10, 0x00000000)
  buffer.writei32(b, 14, 0x3ff00000)
  local one = buffer.readf64(b, 10)
  assert(one == 1.0)

  buffer.writef64(b, 10, 1.437576533064206)
  local magic1 = buffer.readi32(b, 10)
  local magic2 = buffer.readi32(b, 14)

  assert(magic1 == 0x40302010)
  assert(magic2 == 0x3ff70050)

  buffer.writef64(b, 10, one)
  local magic3 = buffer.readi32(b, 10)
  local magic4 = buffer.readi32(b, 14)

  assert(magic3 == 0x00000000)
  assert(magic4 == 0x3ff00000)

  assert(not native_check or is_native_if_supported())
end

simple_double_reinterpret()

local function simple_string_ops()
  local native_check = is_native_if_supported()
  local b = buffer.create(1024)

  buffer.writestring(b, 15, " world")
  buffer.writestring(b, 10, "hello")
  buffer.writei8(b, 21, string.byte('!'))
  assert(buffer.readstring(b, 10, 12) == "hello world!")

  buffer.writestring(b, 10, "hellommm", 5)
  assert(buffer.readstring(b, 10, 12) == "hello world!")

  buffer.writestring(b, 10, string.rep("hellommm", 1000), 5)
  assert(buffer.readstring(b, 10, 12) == "hello world!")

  assert(not native_check or is_native_if_supported())
end

simple_string_ops()

local function simple_copy_ops()
  local native_check = is_native_if_supported()
  local b1 = buffer.create(1024)
  local b2 = buffer.create(1024)

  buffer.writestring(b1, 200, "hello")
  buffer.writestring(b1, 100, "world")

  buffer.copy(b1, 300, b1, 100, 5)

  buffer.writei8(b2, 35, string.byte(' '))
  buffer.writei8(b2, 41, string.byte('!'))

  buffer.copy(b2, 30, b1, 200, 5)
  buffer.copy(b2, 36, b1, 300, 5)

  assert(buffer.readstring(b2, 30, 12) == "hello world!")

  local b3 = buffer.create(9)
  buffer.writestring(b3, 0, "say hello")
  buffer.copy(b2, 36, b3, 4)
  assert(buffer.readstring(b2, 30, 12) == "hello hello!")

  local b4 = buffer.create(5)
  buffer.writestring(b4, 0, "world")
  buffer.copy(b2, 36, b4)
  assert(buffer.readstring(b2, 30, 12) == "hello world!")

  buffer.writestring(b1, 200, "abcdefgh");
  buffer.copy(b1, 200, b1, 202, 6)
  assert(buffer.readstring(b1, 200, 8) == "cdefghgh")
  buffer.copy(b1, 202, b1, 200, 6)
  assert(buffer.readstring(b1, 200, 8) == "cdcdefgh")

  assert(not native_check or is_native_if_supported())
end

simple_copy_ops()

-- bounds checking

local function createchecks()
  assert(ecall(function() buffer.create(-1) end) == "invalid argument #1 to 'create' (size)")
  assert(ecall(function() buffer.create(-1000000) end) == "invalid argument #1 to 'create' (size)")
end

createchecks()

local function boundchecks()
  local native_check = is_native_if_supported()
  local b = buffer.create(1024)

  assert(call(function() return buffer.readi8(b, 1023) end) == 0)
  assert(ecall(function() buffer.readi8(b, 1024) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi8(b, -1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi8(b, -100000) end) == "buffer access out of bounds")

  call(function() buffer.writei8(b, 1023, 0) end)
  assert(ecall(function() buffer.writei8(b, 1024, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei8(b, -1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei8(b, -100000, 0) end) == "buffer access out of bounds")

  -- i16
  assert(call(function() return buffer.readi16(b, 1022) end) == 0)
  assert(ecall(function() buffer.readi16(b, 1023) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi16(b, -1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi16(b, -100000) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi16(b, 0x7fffffff) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi16(b, 0x7ffffffe) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi16(b, 0x7ffffffd) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi16(b, 0x80000000) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi16(b, 0x0fffffff) end) == "buffer access out of bounds")

  call(function() buffer.writei16(b, 1022, 0) end)
  assert(ecall(function() buffer.writei16(b, 1023, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei16(b, -1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei16(b, -100000, 0) end) == "buffer access out of bounds")

  -- i32
  assert(call(function() return buffer.readi32(b, 1020) end) == 0)
  assert(ecall(function() buffer.readi32(b, 1021) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi32(b, -1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi32(b, -100000) end) == "buffer access out of bounds")

  call(function() buffer.writei32(b, 1020, 0) end)
  assert(ecall(function() buffer.writei32(b, 1021, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei32(b, -1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei32(b, -100000, 0) end) == "buffer access out of bounds")

  -- f32
  assert(call(function() return buffer.readf32(b, 1020) end) == 0)
  assert(ecall(function() buffer.readf32(b, 1021) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf32(b, -1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf32(b, -100000) end) == "buffer access out of bounds")

  call(function() buffer.writef32(b, 1020, 0) end)
  assert(ecall(function() buffer.writef32(b, 1021, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef32(b, -1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef32(b, -100000, 0) end) == "buffer access out of bounds")

  -- f64
  assert(call(function() return buffer.readf64(b, 1016) end) == 0)
  assert(ecall(function() buffer.readf64(b, 1017) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf64(b, -1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf64(b, -100000) end) == "buffer access out of bounds")

  call(function() buffer.writef64(b, 1016, 0) end)
  assert(ecall(function() buffer.writef64(b, 1017, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef64(b, -1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef64(b, -100000, 0) end) == "buffer access out of bounds")

  -- string
  assert(call(function() return buffer.readstring(b, 1016, 8) end) == "\0\0\0\0\0\0\0\0")
  assert(ecall(function() buffer.readstring(b, 1017, 8) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readstring(b, -1, -8) end) == "invalid argument #3 to 'readstring' (size)")
  assert(ecall(function() buffer.readstring(b, -100000, 8) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readstring(b, -100000, 8) end) == "buffer access out of bounds")

  call(function() buffer.writestring(b, 1016, "abcdefgh") end)
  assert(ecall(function() buffer.writestring(b, 1017, "abcdefgh") end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writestring(b, -1, "abcdefgh") end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writestring(b, -100000, "abcdefgh") end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writestring(b, 100, "abcd", -5) end) == "invalid argument #4 to 'writestring' (count)")
  assert(ecall(function() buffer.writestring(b, 100, "abcd", 50) end) == "string length overflow")

  -- copy
  assert(ecall(function() buffer.copy(b, 30, b, 200, 1000) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.copy(b, 30, b, 200, -5) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.copy(b, 30, b, 2000, 10) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.copy(b, 30, b, -1, 10) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.copy(b, 30, b, -10, 10) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.copy(b, 30, b, -100000, 10) end) == "buffer access out of bounds")

  local b2 = buffer.create(1024)
  assert(ecall(function() buffer.copy(b, -200, b, 200, 200) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.copy(b, 825, b, 200, 200) end) == "buffer access out of bounds")

  assert(not native_check or is_native_if_supported())
end

boundchecks()

local function boundchecksnonconst(size, minus1, minusbig, intmax)
  local native_check = is_native_if_supported()
  local b = buffer.create(size)

  assert(call(function() return buffer.readi8(b, size-1) end) == 0)
  assert(ecall(function() buffer.readi8(b, size) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi8(b, minus1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi8(b, minusbig) end) == "buffer access out of bounds")

  call(function() buffer.writei8(b, size-1, 0) end)
  assert(ecall(function() buffer.writei8(b, size, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei8(b, minus1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei8(b, minusbig, 0) end) == "buffer access out of bounds")

  -- i16
  assert(call(function() return buffer.readi16(b, size-2) end) == 0)
  assert(ecall(function() buffer.readi16(b, size-1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi16(b, minus1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi16(b, minusbig) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi16(b, intmax) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi16(b, intmax-1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi16(b, intmax-2) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi16(b, intmax+1) end) == "buffer access out of bounds")

  call(function() buffer.writei16(b, size-2, 0) end)
  assert(ecall(function() buffer.writei16(b, size-1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei16(b, minus1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei16(b, minusbig, 0) end) == "buffer access out of bounds")

  -- i32
  assert(call(function() return buffer.readi32(b, size-4) end) == 0)
  assert(ecall(function() buffer.readi32(b, size-3) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi32(b, minus1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi32(b, minusbig) end) == "buffer access out of bounds")

  call(function() buffer.writei32(b, size-4, 0) end)
  assert(ecall(function() buffer.writei32(b, size-3, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei32(b, minus1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei32(b, minusbig, 0) end) == "buffer access out of bounds")

  -- f32
  assert(call(function() return buffer.readf32(b, size-4) end) == 0)
  assert(ecall(function() buffer.readf32(b, size-3) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf32(b, minus1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf32(b, minusbig) end) == "buffer access out of bounds")

  call(function() buffer.writef32(b, size-4, 0) end)
  assert(ecall(function() buffer.writef32(b, size-3, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef32(b, minus1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef32(b, minusbig, 0) end) == "buffer access out of bounds")

  -- f64
  assert(call(function() return buffer.readf64(b, size-8) end) == 0)
  assert(ecall(function() buffer.readf64(b, size-7) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf64(b, minus1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf64(b, minusbig) end) == "buffer access out of bounds")

  call(function() buffer.writef64(b, size-8, 0) end)
  assert(ecall(function() buffer.writef64(b, size-7, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef64(b, minus1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef64(b, minusbig, 0) end) == "buffer access out of bounds")

  -- string
  assert(call(function() return buffer.readstring(b, size-8, 8) end) == "\0\0\0\0\0\0\0\0")
  assert(ecall(function() buffer.readstring(b, size-7, 8) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readstring(b, minus1, 8) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readstring(b, minusbig, 8) end) == "buffer access out of bounds")

  call(function() buffer.writestring(b, size-8, "abcdefgh") end)
  assert(ecall(function() buffer.writestring(b, size-7, "abcdefgh") end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writestring(b, minus1, "abcdefgh") end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writestring(b, minusbig, "abcdefgh") end) == "buffer access out of bounds")

  assert(not native_check or is_native_if_supported())
end

boundchecksnonconst(1024, -1, -100000, 0x7fffffff)

local function boundcheckssmall()
  local native_check = is_native_if_supported()
  local b = buffer.create(1)

  assert(call(function() return buffer.readi8(b, 0) end) == 0)
  assert(ecall(function() buffer.readi8(b, 1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi8(b, -1) end) == "buffer access out of bounds")

  call(function() buffer.writei8(b, 0, 0) end)
  assert(ecall(function() buffer.writei8(b, 1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei8(b, -1, 0) end) == "buffer access out of bounds")

  -- i16
  assert(ecall(function() buffer.readi16(b, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi16(b, -1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi16(b, -2) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei16(b, 0, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei16(b, -1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei16(b, -2, 0) end) == "buffer access out of bounds")

  -- i32
  assert(ecall(function() buffer.readi32(b, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi32(b, -1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi32(b, -4) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei32(b, 0, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei32(b, -1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei32(b, -4, 0) end) == "buffer access out of bounds")

  -- f32
  assert(ecall(function() buffer.readf32(b, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf32(b, -1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf32(b, -4) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef32(b, 0, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef32(b, -1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef32(b, -4, 0) end) == "buffer access out of bounds")

  -- f64
  assert(ecall(function() buffer.readf64(b, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf64(b, -1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf64(b, -8) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef64(b, 0, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef64(b, -1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef64(b, -7, 0) end) == "buffer access out of bounds")

  -- string
  assert(ecall(function() buffer.readstring(b, 0, 8) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readstring(b, -1, 8) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readstring(b, -8, 8) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writestring(b, 0, "abcdefgh") end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writestring(b, -1, "abcdefgh") end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writestring(b, -7, "abcdefgh") end) == "buffer access out of bounds")

  assert(not native_check or is_native_if_supported())
end

boundcheckssmall()

local function boundcheckssmallnonconst(zero, one, minus1, minus2, minus4, minus7, minus8)
  local native_check = is_native_if_supported()
  local b = buffer.create(1)

  assert(call(function() return buffer.readi8(b, 0) end) == 0)
  assert(ecall(function() buffer.readi8(b, one) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi8(b, minus1) end) == "buffer access out of bounds")

  call(function() buffer.writei8(b, 0, 0) end)
  assert(ecall(function() buffer.writei8(b, one, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei8(b, minus1, 0) end) == "buffer access out of bounds")

  -- i16
  assert(ecall(function() buffer.readi16(b, zero) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi16(b, minus1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi16(b, minus2) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei16(b, zero, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei16(b, minus1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei16(b, minus2, 0) end) == "buffer access out of bounds")

  -- i32
  assert(ecall(function() buffer.readi32(b, zero) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi32(b, minus1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi32(b, minus4) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei32(b, zero, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei32(b, minus1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei32(b, minus4, 0) end) == "buffer access out of bounds")

  -- f32
  assert(ecall(function() buffer.readf32(b, zero) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf32(b, minus1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf32(b, minus4) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef32(b, zero, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef32(b, minus1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef32(b, minus4, 0) end) == "buffer access out of bounds")

  -- f64
  assert(ecall(function() buffer.readf64(b, zero) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf64(b, minus1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf64(b, minus8) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef64(b, zero, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef64(b, minus1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writef64(b, minus7, 0) end) == "buffer access out of bounds")

  -- string
  assert(ecall(function() buffer.readstring(b, zero, 8) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readstring(b, minus1, 8) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readstring(b, minus8, 8) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writestring(b, zero, "abcdefgh") end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writestring(b, minus1, "abcdefgh") end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writestring(b, minus7, "abcdefgh") end) == "buffer access out of bounds")

  assert(not native_check or is_native_if_supported())
end

boundcheckssmallnonconst(0, 1, -1, -2, -4, -7, -8)

local function boundchecksempty()
  local native_check = is_native_if_supported()
  local b = buffer.create(0) -- useless, but probably more generic

  assert(ecall(function() buffer.readi8(b, 1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi8(b, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi8(b, -1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei8(b, 1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei8(b, 0, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writei8(b, -1, 0) end) == "buffer access out of bounds")

  assert(ecall(function() buffer.readi16(b, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readi32(b, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf32(b, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readf64(b, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readstring(b, 0, 1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readstring(b, 0, 8) end) == "buffer access out of bounds")

  assert(not native_check or is_native_if_supported())
end

boundchecksempty()

local function boundchecksrangemerge1(buf: buffer, a: number)
  assert(ecall(function(buf: buffer, a: number)
    return buffer.readi32(buf, a + 8) + buffer.readi32(buf, a + 4) + buffer.readi32(buf, a + 0)
  end, buf, a) == "buffer access out of bounds")
end

boundchecksrangemerge1(buffer.create(4), 0)

local function boundchecksrangemerge2(buf: buffer, a: number)
  assert(ecall(function(buf: buffer, a: number)
    return buffer.readi32(buf, a) + buffer.readi32(buf, a - 8)
  end, buf, a) == "buffer access out of bounds")
end

boundchecksrangemerge2(buffer.create(16), 4)

local function intuint()
  local native_check = is_native_if_supported()
  local b = buffer.create(32)

  buffer.writeu32(b, 0, 0xffffffff)
  assert(buffer.readi8(b, 0) == -1)
  assert(buffer.readu8(b, 0) == 255)
  assert(buffer.readi16(b, 0) == -1)
  assert(buffer.readu16(b, 0) == 65535)
  assert(buffer.readi32(b, 0) == -1)
  assert(buffer.readu32(b, 0) == 4294967295)

  buffer.writei32(b, 0, -1)
  assert(buffer.readi8(b, 0) == -1)
  assert(buffer.readu8(b, 0) == 255)
  assert(buffer.readi16(b, 0) == -1)
  assert(buffer.readu16(b, 0) == 65535)
  assert(buffer.readi32(b, 0) == -1)
  assert(buffer.readu32(b, 0) == 4294967295)

  buffer.writei16(b, 0, 65535)
  buffer.writei16(b, 2, -1)
  assert(buffer.readi8(b, 0) == -1)
  assert(buffer.readu8(b, 0) == 255)
  assert(buffer.readi16(b, 0) == -1)
  assert(buffer.readu16(b, 0) == 65535)
  assert(buffer.readi32(b, 0) == -1)
  assert(buffer.readu32(b, 0) == 4294967295)

  buffer.writeu16(b, 0, 65535)
  buffer.writeu16(b, 2, -1)
  assert(buffer.readi8(b, 0) == -1)
  assert(buffer.readu8(b, 0) == 255)
  assert(buffer.readi16(b, 0) == -1)
  assert(buffer.readu16(b, 0) == 65535)
  assert(buffer.readi32(b, 0) == -1)
  assert(buffer.readu32(b, 0) == 4294967295)

  assert(not native_check or is_native_if_supported())
end

intuint()

local function intuinttricky()
  local native_check = is_native_if_supported()
  local b = buffer.create(32)

  buffer.writeu8(b, 0, 0xffffffff)
  assert(buffer.readi8(b, 0) == -1)
  assert(buffer.readu8(b, 0) == 255)
  assert(buffer.readi16(b, 0) == 255)
  assert(buffer.readu16(b, 0) == 255)
  assert(buffer.readi32(b, 0) == 255)
  assert(buffer.readu32(b, 0) == 255)

  buffer.writeu16(b, 0, 0xffffffff)
  assert(buffer.readi8(b, 0) == -1)
  assert(buffer.readu8(b, 0) == 255)
  assert(buffer.readi16(b, 0) == -1)
  assert(buffer.readu16(b, 0) == 65535)
  assert(buffer.readi32(b, 0) == 65535)
  assert(buffer.readu32(b, 0) == 65535)

  buffer.writei32(b, 8, 0xffffffff)
  buffer.writeu32(b, 12, 0xffffffff)
  assert(buffer.readstring(b, 8, 4) == buffer.readstring(b, 12, 4))

  buffer.writei32(b, 8, -2147483648)
  buffer.writeu32(b, 12, 0x80000000)
  assert(buffer.readstring(b, 8, 4) == buffer.readstring(b, 12, 4))

  assert(not native_check or is_native_if_supported())
end

intuinttricky()

local function fromtostring()
  local b = buffer.fromstring("1234567890")
  assert(buffer.tostring(b) == "1234567890")

  buffer.writestring(b, 4, "xyz")
  assert(buffer.tostring(b) == "1234xyz890")

  local b2 = buffer.fromstring("abcd\0ef")
  assert(buffer.tostring(b2) == "abcd\0ef")
end

fromtostring()

local function fill()
  local native_check = is_native_if_supported()
  local b = buffer.create(10)

  buffer.fill(b, 0, 0x61)
  assert(buffer.tostring(b) == "aaaaaaaaaa")

  buffer.fill(b, 0, 0x62, 5)
  assert(buffer.tostring(b) == "bbbbbaaaaa")

  buffer.fill(b, 4, 0x63)
  assert(buffer.tostring(b) == "bbbbcccccc")

  buffer.fill(b, 6, 0x64, 3)
  assert(buffer.tostring(b) == "bbbbccdddc")

  buffer.fill(b, 2, 0xffffff65, 8)
  assert(buffer.tostring(b) == "bbeeeeeeee")

  -- out of bounds
  assert(ecall(function() buffer.fill(b, -10, 1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.fill(b, 11, 1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.fill(b, 0, 1, 11) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.fill(b, 5, 1, 6) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.fill(b, 5, 1, -1) end) == "buffer access out of bounds")

  assert(not native_check or is_native_if_supported())
end

fill()

local function misc(t16)
  local native_check = is_native_if_supported()
  local b = buffer.create(1000)

  assert(select('#', buffer.writei32(b, 10, 40)) == 0)
  assert(select('#', buffer.writef32(b, 20, 40.0)) == 0)

  -- some extra operation to place '#t16' into a linear block
  t16[1] = 10
  t16[15] = 20

  buffer.writei32(b, #t16, 10)
  assert(buffer.readi32(b, 16) == 10)

  buffer.writeu8(b, 100, 0xff)
  buffer.writeu8(b, 110, 0x80)
  assert(buffer.readu32(b, 100) == 255)
  assert(buffer.readu32(b, 110) == 128)
  buffer.writeu16(b, 200, 0xffff)
  buffer.writeu16(b, 210, 0x8000)
  assert(buffer.readu32(b, 200) == 65535)
  assert(buffer.readu32(b, 210) == 32768)

  assert(not native_check or is_native_if_supported())
end

misc(table.create(16, 0))

local function storeloadpreserve(n, m, f, ...)
  local native_check = is_native_if_supported()
  local b = buffer.create(1000)

  buffer.writei8(b, 0, n)
  buffer.writei8(b, 1, m)
  buffer.writef64(b, 100, buffer.readi8(b, 0))
  buffer.writef64(b, 108, buffer.readi8(b, 1))

  buffer.writeu8(b, 2, n)
  buffer.writeu8(b, 3, m)
  buffer.writef64(b, 116, buffer.readu8(b, 2))
  buffer.writef64(b, 124, buffer.readu8(b, 3))

  buffer.writei16(b, 4, n)
  buffer.writei16(b, 6, m)
  buffer.writef64(b, 132, buffer.readi16(b, 4))
  buffer.writef64(b, 140, buffer.readi16(b, 6))

  buffer.writeu16(b, 8, n)
  buffer.writeu16(b, 10, m)
  buffer.writef64(b, 148, buffer.readu16(b, 8))
  buffer.writef64(b, 156, buffer.readu16(b, 10))

  buffer.writei32(b, 12, n)
  buffer.writei32(b, 16, m)
  buffer.writef64(b, 164, buffer.readi32(b, 12))
  buffer.writef64(b, 172, buffer.readi32(b, 16))

  buffer.writeu32(b, 20, n)
  buffer.writeu32(b, 24, m)
  buffer.writef64(b, 180, buffer.readu32(b, 20))
  buffer.writef64(b, 188, buffer.readu32(b, 24))

  buffer.writef32(b, 28, f)
  buffer.writef64(b, 196, buffer.readf32(b, 28))

  buffer.writef64(b, 32, f)
  buffer.writef64(b, 204, buffer.readf64(b, 32))

  assert(buffer.readi8(b, 0) == 0x12)
  assert(buffer.readi8(b, 1) == -0x68)
  assert(buffer.readu8(b, 2) == 0x12)
  assert(buffer.readu8(b, 3) == 0x98)
  assert(buffer.readi16(b, 4) == 0x7812)
  assert(buffer.readi16(b, 6) == -0x4568)
  assert(buffer.readu16(b, 8) == 0x7812)
  assert(buffer.readu16(b, 10) == 0xba98)
  assert(buffer.readi32(b, 12) == 0x34567812)
  assert(buffer.readi32(b, 16) == -0x01234568)
  assert(buffer.readu32(b, 20) == 0x34567812)
  assert(buffer.readu32(b, 24) == 0xfedcba98)
  assert(buffer.readf32(b, 28) == math.huge)
  assert(buffer.readf64(b, 32) == 1e100)

  assert(buffer.readf64(b, 100) == 0x12)
  assert(buffer.readf64(b, 108) == -0x68)
  assert(buffer.readf64(b, 116) == 0x12)
  assert(buffer.readf64(b, 124) == 0x98)
  assert(buffer.readf64(b, 132) == 0x7812)
  assert(buffer.readf64(b, 140) == -0x4568)
  assert(buffer.readf64(b, 148) == 0x7812)
  assert(buffer.readf64(b, 156) == 0xba98)
  assert(buffer.readf64(b, 164) == 0x34567812)
  assert(buffer.readf64(b, 172) == -0x01234568)
  assert(buffer.readf64(b, 180) == 0x34567812)
  assert(buffer.readf64(b, 188) == 0xfedcba98)
  assert(buffer.readf64(b, 196) == math.huge)
  assert(buffer.readf64(b, 204) == 1e100)

  assert(not native_check or is_native_if_supported())
end

storeloadpreserve(0x1234567812, 0x12fedcba98, 1e100)

local function bitops(size, base)
  local native_check = is_native_if_supported()
  local b = buffer.create(size)

  buffer.writeu32(b, base / 8, 0x12345678)

  assert(buffer.readbits(b, base, 8) == buffer.readu8(b, base / 8))
  assert(buffer.readbits(b, base, 16) == buffer.readu16(b, base / 8))
  assert(buffer.readbits(b, base, 32) == buffer.readu32(b, base / 8))

  buffer.writebits(b, base, 32, 0)

  buffer.writebits(b, base, 1, 1)
  assert(buffer.readi8(b, base / 8) == 1)

  buffer.writebits(b, base + 1, 1, 1)
  assert(buffer.readi8(b, base / 8) == 3)

  -- construct 00000010 00000000_01000000_00010000_00001000 00001000_00010000_01000010_00100101
  buffer.writebits(b, base + 0, 1, 0b1)
  buffer.writebits(b, base + 1, 2, 0b10)
  buffer.writebits(b, base + 3, 3, 0b100)
  buffer.writebits(b, base + 6, 4, 0b1000)
  buffer.writebits(b, base + 10, 5, 0b10000)
  buffer.writebits(b, base + 15, 6, 0b100000)
  buffer.writebits(b, base + 21, 7, 0b1000000)
  buffer.writebits(b, base + 28, 8, 0b10000000)
  buffer.writebits(b, base + 36, 9, 0b100000000)
  buffer.writebits(b, base + 45, 10, 0b1000000000)
  buffer.writebits(b, base + 55, 11, 0b10000000000)

  assert(buffer.readbits(b, base + 0, 32) == 0b00001000_00010000_01000010_00100101)
  assert(buffer.readbits(b, base + 32, 32) == 0b00000000_01000000_00010000_00001000)
  
  assert(buffer.readu32(b, base / 8 + 0) == 0b00001000_00010000_01000010_00100101)
  assert(buffer.readu32(b, base / 8 + 4) == 0b00000000_01000000_00010000_00001000)

  -- slide the window to touch 5 bytes
  assert(buffer.readbits(b, base + 1, 32) == 0b00000100000010000010000100010010)
  assert(buffer.readbits(b, base + 2, 32) == 0b00000010000001000001000010001001)
  assert(buffer.readbits(b, base + 3, 32) == 0b00000001000000100000100001000100)
  assert(buffer.readbits(b, base + 4, 32) == 0b10000000100000010000010000100010)
  assert(buffer.readbits(b, base + 5, 32) == 0b01000000010000001000001000010001)
  assert(buffer.readbits(b, base + 6, 32) == 0b00100000001000000100000100001000)
  assert(buffer.readbits(b, base + 7, 32) == 0b00010000000100000010000010000100)
  assert(buffer.readbits(b, base + 8, 32) == 0b00001000000010000001000001000010)
  
  assert(buffer.readbits(b, base + 1, 15) == 0b010000100010010)
  assert(buffer.readbits(b, base + 2, 15) == 0b001000010001001)
  assert(buffer.readbits(b, base + 3, 15) == 0b000100001000100)
  assert(buffer.readbits(b, base + 4, 15) == 0b000010000100010)
  assert(buffer.readbits(b, base + 5, 15) == 0b000001000010001)
  assert(buffer.readbits(b, base + 6, 15) == 0b100000100001000)
  assert(buffer.readbits(b, base + 7, 15) == 0b010000010000100)
  assert(buffer.readbits(b, base + 8, 15) == 0b001000001000010)
  
  -- zero bit
  buffer.writebits(b, base, 0, 0b1)
  assert(buffer.readbits(b, base, 32) == 0b00001000_00010000_01000010_00100101)
  assert(buffer.readbits(b, base, 0) == 0)
  assert(buffer.readbits(b, size * 8, 0) == 0)

  -- bounds
  assert(ecall(function() buffer.readbits(b, -1, 0) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readbits(b, size * 8, 1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readbits(b, size * 8 - 1, 2) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.readbits(b, 0, 64) end) == "bit count is out of range of [0; 32]")

  assert(ecall(function() buffer.writebits(b, -1, 0, 1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writebits(b, size * 8, 1, 1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writebits(b, size * 8 - 1, 2, 1) end) == "buffer access out of bounds")
  assert(ecall(function() buffer.writebits(b, 0, 64, 1) end) == "bit count is out of range of [0; 32]")


  assert(not native_check or is_native_if_supported())

  return b
end

do
  bitops(16, 0)
  bitops(17, 8)

  -- a very large buffer and bit offsets can now be over 32 bits
  bitops(1024 * 1024 * 1024, 6 * 1024 * 1024 * 1024)
end

local function testslowcalls()
  getfenv()

  simple_byte_reads()
  offset_byte_reads(5)
  offset_byte_reads(30)
  simple_float_reinterpret()
  simple_double_reinterpret()
  simple_string_ops()
  createchecks()
  boundchecks()
  boundchecksnonconst(1024, -1, -100000, 0x7fffffff)
  boundcheckssmall()
  boundcheckssmallnonconst(0, 1, -1, -2, -4, -7, -8)
  boundchecksempty()
  intuint()
  intuinttricky()
  fromtostring()
  fill()
  misc(table.create(16, 0))
  bitops(16, 0)
end

testslowcalls()

return('OK')

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print("testing functions and calls")

-- get the opportunity to test 'type' too ;)

assert(type(1<2) == 'boolean')
assert(type(true) == 'boolean' and type(false) == 'boolean')
assert(type(nil) == 'nil' and type(-3) == 'number' and type'x' == 'string' and
       type{} == 'table' and type(type) == 'function')

assert(type(assert) == type(print))
f = nil
function f (x) return a:x (x) end
assert(type(f) == 'function')

local pack = table.pack
local unpack = table.unpack

-- testing local-function recursion
fact = false
do
  local res = 1
  local function fact (n)
    if n==0 then return res
    else return n*fact(n-1)
    end
  end
  assert(fact(5) == 120)
end
assert(fact == false)

-- testing declarations
a = {i = 10}
self = 20
function a:x (x) return x+self.i end
function a.y (x) return x+self end

assert(a:x(1)+10 == a.y(1))

a.t = {i=-100}
a["t"].x = function (self, a,b) return self.i+a+b end

assert(a.t:x(2,3) == -95)

do
  local a = {x=0}
  function a:add (x) self.x, a.y = self.x+x, 20; return self end
  assert(a:add(10):add(20):add(30).x == 60 and a.y == 20)
end

local a = {b={c={}}}

function a.b.c.f1 (x) return x+1 end
function a.b.c:f2 (x,y) self[x] = y end
assert(a.b.c.f1(4) == 5)
a.b.c:f2('k', 12); assert(a.b.c.k == 12)

print('+')

t = nil   -- 'declare' t
function f(a,b,c) local d = 'a'; t={a,b,c,d} end

f(      -- this line change must be valid
  1,2)
assert(t[1] == 1 and t[2] == 2 and t[3] == nil and t[4] == 'a')
f(1,2,   -- this one too
      3,4)
assert(t[1] == 1 and t[2] == 2 and t[3] == 3 and t[4] == 'a')

function fat(x)
  if x <= 1 then return 1
  else return x*loadstring("return fat(" .. x-1 .. ")")()
  end
end

assert(loadstring "loadstring 'assert(fat(6)==720)' () ")()
a = loadstring('return fat(5), 3')
a,b = a()
assert(a == 120 and b == 3)
print('+')

function err_on_n (n)
  if n==0 then error(); exit(1);
  else err_on_n (n-1); exit(1);
  end
end

do
  function dummy (n)
    if n > 0 then
      assert(not pcall(err_on_n, n))
      dummy(n-1)
    end
  end
end

dummy(10)

function deep (n)
  if n>0 then deep(n-1) end
end
deep(10)
deep(200)

-- testing tail call
function deep (n) if n>0 then return deep(n-1) else return 101 end end
assert(deep(10000) == 101)
a = {}
function a:deep (n) if n>0 then return self:deep(n-1) else return 101 end end
assert(a:deep(10000) == 101)

print('+')


a = nil
(function (x) a=x end)(23)
assert(a == 23 and (function (x) return x*2 end)(20) == 40)


local x,y,z,a
a = {}; lim = 2000
for i=1, lim do a[i]=i end
assert(select(lim, unpack(a)) == lim and select('#', unpack(a)) == lim)
x = unpack(a)
assert(x == 1)
x = {unpack(a)}
assert(table.getn(x) == lim and x[1] == 1 and x[lim] == lim)
x = {unpack(a, lim-2)}
assert(table.getn(x) == 3 and x[1] == lim-2 and x[3] == lim)
x = {unpack(a, 10, 6)}
assert(next(x) == nil)   -- no elements
x = {unpack(a, 11, 10)}
assert(next(x) == nil)   -- no elements
x,y = unpack(a, 10, 10)
assert(x == 10 and y == nil)
x,y,z = unpack(a, 10, 11)
assert(x == 10 and y == 11 and z == nil)
a,x = unpack{1}
assert(a==1 and x==nil)
a,x = unpack({1,2}, 1, 1)
assert(a==1 and x==nil)


-- testing closures

-- fixed-point operator
Y = function (le)
      local function a (f)
        return le(function (x) return f(f)(x) end)
      end
      return a(a)
    end


-- non-recursive factorial

F = function (f)
      return function (n)
               if n == 0 then return 1
               else return n*f(n-1) end
             end
    end

fat = Y(F)

assert(fat(0) == 1 and fat(4) == 24 and Y(F)(5)==5*Y(F)(4))

local function g (z)
  local function f (a,b,c,d)
    return function (x,y) return a+b+c+d+a+x+y+z end
  end
  return f(z,z+1,z+2,z+3)
end

f = g(10)
assert(f(9, 16) == 10+11+12+13+10+9+16+10)

Y, F, f = nil
print('+')

-- testing multiple returns

function unlpack (t, i)
  i = i or 1
  if (i <= table.getn(t)) then
    return t[i], unlpack(t, i+1)
  end
end

function equaltab (t1, t2)
  assert(table.getn(t1) == table.getn(t2))
  for i,v1 in ipairs(t1) do
    assert(v1 == t2[i])
  end
end

function f() return 1,2,30,4 end
function ret2 (a,b) return a,b end

local a,b,c,d = unlpack{1,2,3}
assert(a==1 and b==2 and c==3 and d==nil)
a = {1,2,3,4,false,10,'alo',false,assert}
equaltab(pack(unlpack(a)), a)
equaltab(pack(unlpack(a), -1), {1,-1})
a,b,c,d = ret2(f()), ret2(f())
assert(a==1 and b==1 and c==2 and d==nil)
a,b,c,d = unlpack(pack(ret2(f()), ret2(f())))
assert(a==1 and b==1 and c==2 and d==nil)
a,b,c,d = unlpack(pack(ret2(f()), (ret2(f()))))
assert(a==1 and b==1 and c==nil and d==nil)

a = ret2{ unlpack{1,2,3}, unlpack{3,2,1}, unlpack{"a", "b"}}
assert(a[1] == 1 and a[2] == 3 and a[3] == "a" and a[4] == "b")


-- testing calls with 'incorrect' arguments
rawget({}, "x", 1)
rawset({}, "x", 1, 2)
assert(math.sin(1,2) == math.sin(1))
table.sort({10,9,8,4,19,23,0,0}, function (a,b) return a<b end, "extra arg")


-- test for bug in parameter adjustment
assert((function () return nil end)(4) == nil)
assert((function () local a; return a end)(4) == nil)
assert((function (a) return a end)() == nil)

 -- test for a bug in clobbering stack variables 
 -- this call to print will clobber x and y if the call to f is not properly setup
local function clobber()
   print("abcdefg", "hijklmnop")

end

local x = { }
local y = { }

x[1] = 1234
x[2] = 4567

clobber()

assert(x[1] == 1234)
assert(x[2] == 4567)

-- C-stack overflow while handling C-stack overflow
if not limitedstack then
  local function loop ()
    assert(pcall(loop))
  end

  local err, msg = xpcall(loop, loop)
  assert(not err and string.find(msg, "error"))
end

-- testing deep nested calls with a large thread stack
if not limitedstack then
  function recurse(n, ...) return n <= 1 and (1 + #{...}) or recurse(n-1, table.unpack(table.create(4000, 1))) + 1 end

  local ok, msg = pcall(recurse, 19000)
  assert(not ok and string.find(msg, "too many results to unpack"))
end

return('OK')

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
local function checkerror(msg, f, ...)
	local s, err = pcall(f, ...)
	assert(not s and string.find(err, msg))
end

function generateClearedTable(arraySize, hashSize)
	local tb = {}
	for i = 1, arraySize do
		tb[i] = i
	end
	for i = 1, hashSize do
		tb[tostring(i)] = i
	end
	table.clear(tb)
	return tb
end

do
	checkerror("table expected", table.clear)
	checkerror("table expected", table.clear, 1, 2)

	assert(#generateClearedTable(0, 0) == 0, "table array part should stay empty")
	assert(#generateClearedTable(10, 0) == 0, "table array part should be empty (had array)")
	assert(#generateClearedTable(0, 10) == 0, "table array part should be empty (had hash)")
	assert(#generateClearedTable(10, 10) == 0, "table array part should be empty (had both)")

	assert(next(generateClearedTable(0, 0)) == nil, "table hash part should stay empty")
	assert(next(generateClearedTable(10, 0)) == nil, "table hash part should be empty (had array)")
	assert(next(generateClearedTable(0, 10)) == nil, "table hash part should be empty (had hash)")
	assert(next(generateClearedTable(10, 10)) == nil, "table hash part should be empty (had both)")

	
	for i = 1, 16 do
		local t1 = generateClearedTable(16, 0)
		local t2 = table.create(16)
		t1[i] = true
		t2[i] = true
		assert(#t1 == #t2, "table length mismatch with i=" .. i .. "(" .. #t1 .. " vs " .. #t2 .. ")")
	end

	do
		local things = {"foo", "bar", "baz", "foobar", "a", "b", "c", "d", "e", "f", "g"}
		local tb = generateClearedTable(0, 20)
		local containsAll = {}
		for _, v in ipairs(things) do
			tb[v] = true
		end
		for k, _ in pairs(tb) do
			containsAll[k] = true
		end
		for _, v in ipairs(things) do
			assert(tb[v], "key `" .. v .. "` doesn't show up in index")
			assert(containsAll[v], "key `" .. v .. "` didn't show up in iteration")
		end
	end

	do -- Check expanding the array part after clear
		local tb = generateClearedTable(10, 0)
		for i = 1, 40 do
			tb[i] = i
		end
		assert(#tb == 40, "wrong array part size after expand")
	end

	do -- Check expanding the hash part after clear
		local tb = generateClearedTable(0, 10)
		for i = 1, 40 do
			tb[tostring(i)] = i
		end
		local count = 0
		for _ in pairs(tb) do
			count = count + 1
		end
		assert(count == 40, "wrong hash part size after expand")
	end
end

return "OK"

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print "testing closures and coroutines"

local unpack = table.unpack

local A,B = 0,{g=10}
function f(x)
  local a = {}
  for i=1,1000 do
    local y = 0
    do
      a[i] = function () B.g = B.g+1; y = y+x; return y+A end
    end
  end
  local dummy = function () return a[A] end
  collectgarbage()
  A = 1; assert(dummy() == a[1]); A = 0;
  assert(a[1]() == x)
  assert(a[3]() == x)
  collectgarbage()
  assert(B.g == 12)
  return a
end

a = f(10)
-- force a GC in this level
local x = {[1] = {}}   -- to detect a GC
setmetatable(x, {__mode = 'kv'})
while x[1] do   -- repeat until GC
  local a = A..A..A..A  -- create garbage
  A = A+1
end
assert(a[1]() == 20+A)
assert(a[1]() == 30+A)
assert(a[2]() == 10+A)
collectgarbage()
assert(a[2]() == 20+A)
assert(a[2]() == 30+A)
assert(a[3]() == 20+A)
assert(a[8]() == 10+A)
assert(getmetatable(x).__mode == 'kv')
assert(B.g == 19)

-- testing closures with 'for' control variable
a = {}
for i=1,10 do
  a[i] = {set = function(x) i=x end, get = function () return i end}
  if i == 3 then break end
end
assert(a[4] == nil)
a[1].set(10)
assert(a[2].get() == 2)
a[2].set('a')
assert(a[3].get() == 3)
assert(a[2].get() == 'a')

a = {}
for i, k in pairs{'a', 'b'} do
  a[i] = {set = function(x, y) i=x; k=y end,
          get = function () return i, k end}
  if i == 2 then break end
end
a[1].set(10, 20)
local r,s = a[2].get()
assert(r == 2 and s == 'b')
r,s = a[1].get()
assert(r == 10 and s == 20)
a[2].set('a', 'b')
r,s = a[2].get()
assert(r == "a" and s == "b")


-- testing closures with 'for' control variable x break
for i=1,3 do
  f = function () return i end
  break
end
assert(f() == 1)

for k, v in pairs{"a", "b"} do
  f = function () return k, v end
  break
end
assert(({f()})[1] == 1)
assert(({f()})[2] == "a")


-- testing closure x break x return x errors

local b
function f(x)
  local first = 1
  while 1 do
    if x == 3 and not first then return end
    local a = 'xuxu'
    b = function (op, y)
          if op == 'set' then
            a = x+y
          else
            return a
          end
        end
    if x == 1 then do break end
    elseif x == 2 then return
    else if x ~= 3 then error() end
    end
    first = nil
  end
end

for i=1,3 do
  f(i)
  assert(b('get') == 'xuxu')
  b('set', 10); assert(b('get') == 10+i)
  b = nil
end

pcall(f, 4);
assert(b('get') == 'xuxu')
b('set', 10); assert(b('get') == 14)


local w
-- testing multi-level closure
function f(x)
  return function (y)
    return function (z) return w+x+y+z end
  end
end

y = f(10)
w = 1.345
assert(y(20)(30) == 60+w)

-- testing closures x repeat-until

local a = {}
local i = 1
repeat
  local x = i
  a[i] = function () i = x+1; return x end
until i > 10 or a[i]() ~= x
assert(i == 11 and a[1]() == 1 and a[3]() == 3 and i == 4)

print'+'


-- test for correctly closing upvalues in tail calls of vararg functions
local function t ()
  local function c(a,b) assert(a=="test" and b=="OK") end
  local function v(f, ...) c("test", f() ~= 1 and "FAILED" or "OK") end
  local x = 1
  return v(function() return x end)
end
t()


-- coroutine tests

local f

-- assert(coroutine.running() == nil)


-- tests for global environment
local _G = getfenv()

local function foo (a)
  setfenv(0, a)
  coroutine.yield(getfenv())
  assert(getfenv(0) == a)
  assert(getfenv(1) == _G)
  assert(getfenv(loadstring"") == a)
  return getfenv()
end

f = coroutine.wrap(foo)
local a = {}
assert(f(a) == _G)
local a,b = pcall(f)
assert(a and b == _G)


-- tests for multiple yield/resume arguments

local function eqtab (t1, t2)
  assert(table.getn(t1) == table.getn(t2))
  for i,v in ipairs(t1) do
    assert(t2[i] == v)
  end
end

_G.x = nil   -- declare x
function foo (a, ...)
  assert(coroutine.running() == f)
  assert(coroutine.status(f) == "running")
  local arg = {...}
  for i=1,table.getn(arg) do
    _G.x = {coroutine.yield(unpack(arg[i]))}
  end
  return unpack(a)
end

f = coroutine.create(foo)
assert(type(f) == "thread" and coroutine.status(f) == "suspended")
assert(string.find(tostring(f), "thread"))
local s,a,b,c,d
s,a,b,c,d = coroutine.resume(f, {1,2,3}, {}, {1}, {'a', 'b', 'c'})
assert(s and a == nil and coroutine.status(f) == "suspended")
s,a,b,c,d = coroutine.resume(f)
eqtab(_G.x, {})
assert(s and a == 1 and b == nil)
s,a,b,c,d = coroutine.resume(f, 1, 2, 3)
eqtab(_G.x, {1, 2, 3})
assert(s and a == 'a' and b == 'b' and c == 'c' and d == nil)
s,a,b,c,d = coroutine.resume(f, "xuxu")
eqtab(_G.x, {"xuxu"})
assert(s and a == 1 and b == 2 and c == 3 and d == nil)
assert(coroutine.status(f) == "dead")
s, a = coroutine.resume(f, "xuxu")
assert(not s and string.find(a, "dead") and coroutine.status(f) == "dead")


-- yields in tail calls
local function foo (i) return coroutine.yield(i) end
f = coroutine.wrap(function ()
  for i=1,10 do
    assert(foo(i) == _G.x)
  end
  return 'a'
end)
for i=1,10 do _G.x = i; assert(f(i) == i) end
_G.x = 'xuxu'; assert(f('xuxu') == 'a')

-- recursive
function pf (n, i)
  coroutine.yield(n)
  pf(n*i, i+1)
end

f = coroutine.wrap(pf)
local s=1
for i=1,10 do
  assert(f(1, 1) == s)
  s = s*i
end

-- sieve
function gen (n)
  return coroutine.wrap(function ()
    for i=2,n do coroutine.yield(i) end
  end)
end


function filter (p, g)
  return coroutine.wrap(function ()
    while 1 do
      local n = g()
      if n == nil then return end
      if n%p ~= 0 then coroutine.yield(n) end
    end
  end)
end

local x = gen(100)
local a = {}
while 1 do
  local n = x()
  if n == nil then break end
  table.insert(a, n)
  x = filter(n, x)
end

assert(table.getn(a) == 25 and a[table.getn(a)] == 97)


-- errors in coroutines
function foo ()
  -- assert(debug.getinfo(1).currentline == debug.getinfo(foo).linedefined + 1)
  -- assert(debug.getinfo(2).currentline == debug.getinfo(goo).linedefined)
  coroutine.yield(3)
  error("foo")
end

local fooerr = "closure.luau:284: foo"

function goo() foo() end
x = coroutine.wrap(goo)
assert(x() == 3)
local a,b = pcall(x)
assert(not a and b == fooerr)

x = coroutine.create(goo)
a,b = coroutine.resume(x)
assert(a and b == 3)
a,b = coroutine.resume(x)
assert(not a and b == fooerr and coroutine.status(x) == "dead")
a,b = coroutine.resume(x)
assert(not a and string.find(b, "dead") and coroutine.status(x) == "dead")


-- co-routines x for loop
function all (a, n, k)
  if k == 0 then coroutine.yield(a)
  else
    for i=1,n do
      a[k] = i
      all(a, n, k-1)
    end
  end
end

local a = 0
for t in coroutine.wrap(function () all({}, 5, 4) end) do
  a = a+1
end
assert(a == 5^4)


-- access to locals of collected coroutines
local C = {}; setmetatable(C, {__mode = "kv"})
local x = coroutine.wrap (function ()
            local a = 10
            local function f () a = a+10; return a end
            while true do
              a = a+1
              coroutine.yield(f)
            end
          end)

C[1] = x;

local f = x()
assert(f() == 21 and x()() == 32 and x() == f)
x = nil
collectgarbage()
-- assert(C[1] == nil)
assert(f() == 43 and f() == 53)


-- old bug: attempt to resume itself

function co_func (current_co)
  assert(coroutine.running() == current_co)
  assert(coroutine.resume(current_co) == false)
  assert(coroutine.resume(current_co) == false)
  return 10
end

local co = coroutine.create(co_func)
local a,b = coroutine.resume(co, co)
assert(a == true and b == 10)
assert(coroutine.resume(co, co) == false)
assert(coroutine.resume(co, co) == false)

-- access to locals of erroneous coroutines
local x = coroutine.create (function ()
            local a = 10
            _G.f = function () a=a+1; return a end
            error('x')
          end)

assert(not coroutine.resume(x))

-- overwrite previous position of local `a'
assert(not coroutine.resume(x, 1, 1, 1, 1, 1, 1, 1))
assert(_G.f() == 11)
assert(_G.f() == 12)

-- leaving a pending coroutine open
_X = coroutine.wrap(function ()
      local a = 10
      local x = function () a = a+1 end
      coroutine.yield()
    end)

_X()


-- coroutine environments
co = coroutine.create(function ()
       coroutine.yield(getfenv(0))
       return loadstring("return a")()
     end)

-- large closure size
do
  local a1, a2, a3, a4, a5, a6, a7, a8, a9, a0
  local b1, b2, b3, b4, b5, b6, b7, b8, b9, b0
  local c1, c2, c3, c4, c5, c6, c7, c8, c9, c0
  local d1, d2, d3, d4, d5, d6, d7, d8, d9, d0

  local f = function()
    return
      a1 + a2 + a3 + a4 + a5 + a6 + a7 + a8 + a9 + a0 +
      b1 + b2 + b3 + b4 + b5 + b6 + b7 + b8 + b9 + b0 +
      c1 + c2 + c3 + c4 + c5 + c6 + c7 + c8 + c9 + c0 +
      d1 + d2 + d3 + d4 + d5 + d6 + d7 + d8 + d9 + d0
  end
end

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print "testing syntax"

-- testing priorities

assert(2^3^2 == 2^(3^2));
assert(2^3*4 == (2^3)*4);
assert(2^-2 == 1/4 and -2^- -2 == - - -4);
assert(not nil and 2 and not(2>3 or 3<2));
assert(-3-1-5 == 0+0-9);
assert(-2^2 == -4 and (-2)^2 == 4 and 2*2-3-1 == 0);
assert(2*1+3/3 == 3 and 1+2 .. 3*1 == "33");
assert(not(2+1 > 3*1) and "a".."b" > "a");

assert(not ((true or false) and nil))
assert(      true or false  and nil)

local a,b = 1,nil;
assert(-(1 or 2) == -1 and (1 and 2)+(-1.25 or -4) == 0.75);
x = ((b or a)+1 == 2 and (10 or a)+1 == 11); assert(x);
x = (((2<3) or 1) == true and (2<3 and 4) == 4); assert(x);

x,y=1,2;
assert((x>y) and x or y == 2);
x,y=2,1;
assert((x>y) and x or y == 2);

assert(1234567890 == tonumber('1234567890') and 1234567890+1 == 1234567891)


-- silly loops
repeat until 1; repeat until true;
while false do end; while nil do end;

do  -- test old bug (first name could not be an `upvalue')
 local a; function f(x) x={a=1}; x={x=1}; x={G=1} end
end

function f (i)
  if type(i) ~= 'number' then return i,'jojo'; end;
  if i > 0 then return i, f(i-1); end;
end

x = {f(3), f(5), f(10);};
assert(x[1] == 3 and x[2] == 5 and x[3] == 10 and x[4] == 9 and x[12] == 1);
assert(x[nil] == nil)
x = {f'alo', f'xixi', nil};
assert(x[1] == 'alo' and x[2] == 'xixi' and x[3] == nil);
x = {f'alo'..'xixi'};
assert(x[1] == 'aloxixi')
x = {f{}}
assert(x[2] == 'jojo' and type(x[1]) == 'table')


local f = function (i)
  if i < 10 then return 'a';
  elseif i < 20 then return 'b';
  elseif i < 30 then return 'c';
  end;
end

assert(f(3) == 'a' and f(12) == 'b' and f(26) == 'c' and f(100) == nil)

for i=1,1000 do break; end;
n=100;
i=3;
t = {};
a=nil
while not a do
  a=0; for i=1,n do for i=i,1,-1 do a=a+1; t[i]=1; end; end;
end
assert(a == n*(n+1)/2 and i==3);
assert(t[1] and t[n] and not t[0] and not t[n+1])

function f(b)
  local x = 1;
  repeat
    local a;
    if b==1 then local b=1; x=10; break
    elseif b==2 then x=20; break;
    elseif b==3 then x=30;
    else local a,b,c,d=math.sin(1); x=x+1;
    end
  until x>=12;
  return x;
end;

assert(f(1) == 10 and f(2) == 20 and f(3) == 30 and f(4)==12)


local f = function (i)
  if i < 10 then return 'a'
  elseif i < 20 then return 'b'
  elseif i < 30 then return 'c'
  else return 8
  end
end

assert(f(3) == 'a' and f(12) == 'b' and f(26) == 'c' and f(100) == 8)

local a, b = nil, 23
x = {f(100)*2+3 or a, a or b+2}
assert(x[1] == 19 and x[2] == 25)
x = {f=2+3 or a, a = b+2}
assert(x.f == 5 and x.a == 25)

a={y=1}
x = {a.y}
assert(x[1] == 1)

function f(i)
  while 1 do
    if i>0 then i=i-1;
    else return; end;
  end;
end;

function g(i)
  while 1 do
    if i>0 then i=i-1
    else return end
  end
end

f(10); g(10);

do
  function f () return 1,2,3; end
  local a, b, c = f();
  assert(a==1 and b==2 and c==3)
  a, b, c = (f());
  assert(a==1 and b==nil and c==nil)
end

local a,b = 3 and f();
assert(a==1 and b==nil)

function g() f(); return; end;
assert(g() == nil)
function g() return nil or f() end
a,b = g()
assert(a==1 and b==nil)

print'+';


f = [[
return function ( a , b , c , d , e )
  local x = a >= b or c or ( d and e ) or nil
  return x
end , { a = 1 , b = 2 >= 1 , } or { 1 };
]]
f = string.gsub(f, "%s+", "\n");   -- force a SETLINE between opcodes
f,a = loadstring(f)();
assert(a.a == 1 and a.b)

function g (a,b,c,d,e)
  if not (a>=b or c or d and e or nil) then return 0; else return 1; end;
end

function h (a,b,c,d,e)
  while (a>=b or c or (d and e) or nil) do return 1; end;
  return 0;
end;

assert(f(2,1) == true and g(2,1) == 1 and h(2,1) == 1)
assert(f(1,2,'a') == 'a' and g(1,2,'a') == 1 and h(1,2,'a') == 1)
assert(f(1,2,'a')
~=          -- force SETLINE before nil
nil, "")
assert(f(1,2,'a') == 'a' and g(1,2,'a') == 1 and h(1,2,'a') == 1)
assert(f(1,2,nil,1,'x') == 'x' and g(1,2,nil,1,'x') == 1 and
                                   h(1,2,nil,1,'x') == 1)
assert(f(1,2,nil,nil,'x') == nil and g(1,2,nil,nil,'x') == 0 and
                                     h(1,2,nil,nil,'x') == 0)
assert(f(1,2,nil,1,nil) == nil and g(1,2,nil,1,nil) == 0 and
                                   h(1,2,nil,1,nil) == 0)

assert(1 and 2<3 == true and 2<3 and 'a'<'b' == true)
x = 2<3 and not 3; assert(x==false)
x = 2<1 or (2>1 and 'a'); assert(x=='a')


do
  local a; if nil then a=1; else a=2; end;    -- this nil comes as PUSHNIL 2
  assert(a==2)
end

function F(a)
  -- assert(debug.getinfo(1, "n").name == 'F')
  return a,2,3
end

a,b = F(1)~=nil; assert(a == true and b == nil);
a,b = F(nil)==nil; assert(a == true and b == nil)

----------------------------------------------------------------
-- creates all combinations of 
-- [not] ([not] arg op [not] arg)
-- and tests each one
function ID(x) return x end

function f(t, i)
  local b = t.n
  local res = (math.floor(i/c)%b)+1
  c = c*b
  return t[res]
end

local arg = {" ( 1 < 2 ) ", " ( 1 >= 2 ) ", " F ( ) ", "  nil "; n=4}

local op = {" and ", " or ", " == ", " ~= "; n=4}

local neg = {" ", " not "; n=2}

local i = 0
repeat
  c = 1
  local s = f(neg, i)..'ID('..f(neg, i)..f(arg, i)..f(op, i)..f(neg, i)..'ID('..f(arg, i)..'))'
  local s1 = string.gsub(s, 'ID', '')
  K,X,NX,WX1,WX2 = nil
  s = string.format([[
      local a = %s
      local b = not %s
      K = b
      local xxx; 
      if %s then X = a  else X = b end
      if %s then NX = b  else NX = a end
      while %s do WX1 = a; break end
      while %s do WX2 = a; break end
      repeat if (%s) then break end; assert(b)  until not(%s)
  ]], s1, s, s1, s, s1, s, s1, s, s)
  assert(loadstring(s))()
  assert(X and not NX and not WX1 == K and not WX2 == K)
  if i%4000 == 0 then print('+') end
  i = i+1
until i==c

-- validate continue upvalue close behavior
local function check_connected(writer, reader)
    writer(1)
    assert(reader() == 1)
    return true
end

repeat
    local value = nil
    local function write(n)
        value = n
    end
    continue
until check_connected(write, function() return value end)

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print "testing coroutines"

local f

local main = coroutine.running()
assert(main == nil)
-- assert(not coroutine.resume(main))
assert(coroutine.isyieldable()) -- note: we run this in context of a yieldable thread like all other Lua code
--assert(not pcall(coroutine.yield))


-- trivial errors
assert(not pcall(coroutine.resume, 0))
assert(not pcall(coroutine.status, 0))


-- tests for multiple yield/resume arguments

local function eqtab (t1, t2)
  assert(#t1 == #t2)
  for i = 1, #t1 do
    local v = t1[i]
    assert(t2[i] == v)
  end
end

_G.x = nil   -- declare x
function foo (a, ...)
  local x = coroutine.running()
  assert(x == f)
  -- next call should not corrupt coroutine (but must fail,
  -- as it attempts to resume the running coroutine)
  assert(coroutine.resume(f) == false)
  assert(coroutine.status(f) == "running")
  local arg = {...}
  assert(coroutine.isyieldable())
  for i=1,#arg do
    _G.x = {coroutine.yield(table.unpack(arg[i]))}
  end
  return table.unpack(a)
end

f = coroutine.create(foo)
assert(type(f) == "thread" and coroutine.status(f) == "suspended")
assert(string.find(tostring(f), "thread"))
local s,a,b,c,d
s,a,b,c,d = coroutine.resume(f, {1,2,3}, {}, {1}, {'a', 'b', 'c'})
assert(s and a == nil and coroutine.status(f) == "suspended")
s,a,b,c,d = coroutine.resume(f)
eqtab(_G.x, {})
assert(s and a == 1 and b == nil)
s,a,b,c,d = coroutine.resume(f, 1, 2, 3)
eqtab(_G.x, {1, 2, 3})
assert(s and a == 'a' and b == 'b' and c == 'c' and d == nil)
s,a,b,c,d = coroutine.resume(f, "xuxu")
eqtab(_G.x, {"xuxu"})
assert(s and a == 1 and b == 2 and c == 3 and d == nil)
assert(coroutine.status(f) == "dead")
s, a = coroutine.resume(f, "xuxu")
assert(not s and string.find(a, "dead") and coroutine.status(f) == "dead")


-- yields in tail calls
local function foo (i) return coroutine.yield(i) end
f = coroutine.wrap(function ()
  for i=1,10 do
    assert(foo(i) == _G.x)
  end
  return 'a'
end)
for i=1,10 do _G.x = i; assert(f(i) == i) end
_G.x = 'xuxu'; assert(f('xuxu') == 'a')

-- recursive
function pf (n, i)
  coroutine.yield(n)
  pf(n*i, i+1)
end

f = coroutine.wrap(pf)
local s=1
for i=1,10 do
  assert(f(1, 1) == s)
  s = s*i
end

-- sieve
function gen (n)
  return coroutine.wrap(function ()
    for i=2,n do coroutine.yield(i) end
  end)
end


function filter (p, g)
  return coroutine.wrap(function ()
    while 1 do
      local n = g()
      if n == nil then return end
      if math.fmod(n, p) ~= 0 then coroutine.yield(n) end
    end
  end)
end

local x = gen(80)
local a = {}
while 1 do
  local n = x()
  if n == nil then break end
  table.insert(a, n)
  x = filter(n, x)
end

assert(#a == 22 and a[#a] == 79)
x, a = nil


-- yielding across C boundaries

co = coroutine.wrap(function()
       assert(not pcall(table.sort,{1,2,3}, coroutine.yield))
       assert(coroutine.isyieldable())
       coroutine.yield(20)
       return 30
     end)

assert(co() == 20)
assert(co() == 30)

-- unyieldable C call
do
  local function f (c)
          assert(not coroutine.isyieldable())
          return c .. c
        end

  local co = coroutine.wrap(function (c)
               assert(coroutine.isyieldable())
               local s = string.gsub("a", ".", f)
               return s
             end)
  assert(co() == "aa")
end



-- errors in coroutines
function foo ()
  coroutine.yield(3)
  error(foo)
end

function goo() foo() end
x = coroutine.wrap(goo)
assert(x() == 3)
local a,b = pcall(x)
assert(not a and b == foo)

x = coroutine.create(goo)
a,b = coroutine.resume(x)
assert(a and b == 3)
a,b = coroutine.resume(x)
assert(not a and b == foo and coroutine.status(x) == "dead")
a,b = coroutine.resume(x)
assert(not a and string.find(b, "dead") and coroutine.status(x) == "dead")


-- co-routines x for loop
function all (a, n, k)
  if k == 0 then coroutine.yield(a)
  else
    for i=1,n do
      a[k] = i
      all(a, n, k-1)
    end
  end
end

local a = 0
for t in coroutine.wrap(function () all({}, 5, 4) end) do
  a = a+1
end
assert(a == 5^4)


-- access to locals of collected coroutines
local C = {}; setmetatable(C, {__mode = "kv"})
local x = coroutine.wrap (function ()
            local a = 10
            local function f () a = a+10; return a end
            while true do
              a = a+1
              coroutine.yield(f)
            end
          end)

C[1] = x;

local f = x()
assert(f() == 21 and x()() == 32 and x() == f)
x = nil
collectgarbage()
assert(C[1] == undef)
assert(f() == 43 and f() == 53)


-- old bug: attempt to resume itself

function co_func (current_co)
  assert(coroutine.running() == current_co)
  assert(coroutine.resume(current_co) == false)
  coroutine.yield(10, 20)
  assert(coroutine.resume(current_co) == false)
  coroutine.yield(23)
  return 10
end

local co = coroutine.create(co_func)
local a,b,c = coroutine.resume(co, co)
assert(a == true and b == 10 and c == 20)
a,b = coroutine.resume(co, co)
assert(a == true and b == 23)
a,b = coroutine.resume(co, co)
assert(a == true and b == 10)
assert(coroutine.resume(co, co) == false)
assert(coroutine.resume(co, co) == false)


-- attempt to resume 'normal' coroutine
local co1, co2
co1 = coroutine.create(function () return co2() end)
co2 = coroutine.wrap(function ()
        assert(coroutine.status(co1) == 'normal')
        assert(not coroutine.resume(co1))
        coroutine.yield(3)
      end)

a,b = coroutine.resume(co1)
assert(a and b == 3)
assert(coroutine.status(co1) == 'dead')

if not limitedstack then
  -- infinite recursion of coroutines
  a = function(a) coroutine.wrap(a)(a) end
  assert(not pcall(a, a))
  a = nil
end

-- access to locals of erroneous coroutines
local x = coroutine.create (function ()
            local a = 10
            _G.f = function () a=a+1; return a end
            error('x')
          end)

assert(not coroutine.resume(x))
-- overwrite previous position of local `a'
assert(not coroutine.resume(x, 1, 1, 1, 1, 1, 1, 1))
assert(_G.f() == 11)
assert(_G.f() == 12)

-- leaving a pending coroutine open
_X = coroutine.wrap(function ()
      local a = 10
      local x = function () a = a+1 end
      coroutine.yield()
    end)

_X()


if not limitedstack then
  -- bug (stack overflow)
  local j = 2^9
  local lim = 1000000    -- (C stack limit; assume 32-bit machine)
  local t = {lim - 10, lim - 5, lim - 1, lim, lim + 1}
  for i = 1, #t do
    local j = t[i]
    co = coroutine.create(function()
           local t = {}
           for i = 1, j do t[i] = i end
           return table.unpack(t)
         end)
    local r, msg = coroutine.resume(co)
    assert(not r)
  end
  co = nil
end


assert(coroutine.running() == main)

-- bug in nCcalls
local co = coroutine.wrap(function ()
  local a = {pcall(pcall,pcall,pcall,pcall,pcall,pcall,pcall,error,"hi")}
  return pcall(assert, table.unpack(a))
end)

local a = {co()}
assert(a[10] == "hi")

-- test coroutine with C functions
local co = coroutine.create(coroutine.yield)
assert(coroutine.status(co) == "suspended")
coroutine.resume(co)
assert(coroutine.status(co) == "suspended")
coroutine.resume(co)
assert(coroutine.status(co) == "dead")

-- test correct handling of coroutine.yield returns for 0-30 values
for i=0,30 do
  local T = table.create(i, 42)
  local co = coroutine.create(function() coroutine.yield(table.unpack(T)) end)
  local T2 = table.pack(coroutine.resume(co))
  assert(T2[1] == true)
  assert(1 + #T == #T2)
  assert(#T2 == 1 or T2[#T2] == 42)
end

-- test coroutine.close
do
  -- ok to close a dead coroutine
  local co = coroutine.create(type)
  assert(coroutine.resume(co, "testing 'coroutine.close'"))
  assert(coroutine.status(co) == "dead")
  local st, msg = coroutine.close(co)
  assert(st and msg == nil)
  -- also ok to close it again
  st, msg = coroutine.close(co)
  assert(st and msg == nil)

  -- cannot close the running coroutine
  coroutine.wrap(function()
    local st, msg = pcall(coroutine.close, coroutine.running())
    assert(not st and string.find(msg, "running"))
  end)()

  -- cannot close a "normal" coroutine
  coroutine.wrap(function()
    local co = coroutine.running()
    coroutine.wrap(function ()
      local st, msg = pcall(coroutine.close, co)
      assert(not st and string.find(msg, "normal"))
    end)()
  end)()

  -- closing a coroutine after an error
  local co = coroutine.create(error)
  local obj = {42}
  local st, msg = coroutine.resume(co, obj)
  assert(not st and msg == obj)
  st, msg = coroutine.close(co)
  assert(not st and msg == obj)
  -- after closing, no more errors
  st, msg = coroutine.close(co)
  assert(st and msg == nil)

  -- closing a coroutine that has outstanding upvalues
  local f
  local co = coroutine.create(function()
    local a = 42
    f = function() return a end
    coroutine.yield()
    a = 20
  end)
  coroutine.resume(co)
  assert(f() == 42)
  st, msg = coroutine.close(co)
  assert(st and msg == nil)
  assert(f() == 42)

  -- closing a coroutine with a large stack
  co = coroutine.create(function()
    local function f(depth) return if depth > 0 then f(depth - 1) + depth else 0 end
    coroutine.yield(f(100))
  end)
  assert(coroutine.resume(co))
  st, msg = coroutine.close(co)
  assert(st and msg == nil)
end

-- xpcall is non-yieldable
do
  local co = coroutine.wrap(xpcall)

  co(0, coroutine.yield, 0)
  local status, err = pcall(co, 0, 0, 0)
  assert(status == false)
  assert(err == "cannot resume dead coroutine")
end

-- xpcall continuation is non-yieldable
do
  local function test()
      coroutine.yield()
      xpcall(test, nil) -- argument error
  end

  local co = coroutine.wrap(xpcall)
  co(test, test)

  local status, result = co()
  assert(status == false)
  assert(result == "error in error handling")

  local status, result = pcall(co)
  assert(status == false)
  assert(result == "cannot resume dead coroutine")
end

-- coroutine.close errors with no error object
do
    local co = coroutine.create(function()
        error()
    end)

    local status, err = coroutine.resume(co)
    assert(not status)
    assert(err == nil)

    status, err = coroutine.close(co)
    assert(not status)
    assert(err == nil)
end

-- coroutine.finally (using coroutne.resume with multiple callbacks, checking LIFO order)
do
    local co = coroutine.create(function()
        coroutine.yield(1);
        return 2
    end)

    local fres1, fres2
    coroutine.finally(co, function(status, value)
        assert(status == "finished")
        fres1 = value
        assert(fres2 == 2)
    end)
    coroutine.finally(co, function(status, value)
        assert(status == "finished")
        fres2 = value
        assert(fres1 == nil)
    end)

    local s, r = coroutine.resume(co)
    assert(s)
    assert(r == 1)

    s, r = coroutine.resume(co)
    assert(s)
    assert(r == 2)

    assert(fres1 == 2)
    assert(fres2 == 2)
end

-- coroutine.finally (error from coroutine in a callback)
do
    local co = coroutine.create(function() error("error") end)

    local fres
    coroutine.finally(co, function(status, result)
        assert(status == "error")
        fres = result
    end)

    local s, r = coroutine.resume(co)
    assert(not s)
    assert(string.find(r, "error"))
    assert(string.find(fres, "error"))
end

-- coroutine.finally (multiple return values)
do
    local co = coroutine.create(function() return 1, "two", true end)

    local sa, sb, sc
    coroutine.finally(co, function(status, a, b, c)
        assert(status == "finished")
        sa, sb, sc = a, b, c
    end)

    local s, a, b, c = coroutine.resume(co)
    assert(s)
    assert(a == 1 and b == "two" and c == true)
    assert(sa == 1 and sb == "two" and sc == true)
end

-- coroutine.finally (callback chain is aborted by an error in first callback)
do
    local co = coroutine.create(function() return 123 end)

    local ran_first, ran_second = false, false
    coroutine.finally(co, function()
        ran_second = true
    end)
    coroutine.finally(co, function()
        ran_first = true
        error("callback error")
    end)

    local s, r = coroutine.resume(co)
    assert(not s)
    assert(string.find(r, "callback error"))
    assert(ran_first)
    assert(not ran_second)
end

-- coroutine.finally (callback error takes precedence over coroutine error)
do
    local co = coroutine.create(function() error("original error") end)

    coroutine.finally(co, function(status)
        assert(status == "error")
        error("callback error")
    end)

    local s, r = coroutine.resume(co)
    assert(not s)
    assert(string.find(r, "callback error"))
end

-- coroutine.finally (cannot register on completed coroutine)
do
    local co_finished = coroutine.create(function() end)
    coroutine.resume(co_finished)
    assert(coroutine.status(co_finished) == "dead")

    local co_errored = coroutine.create(function() error("x") end)
    coroutine.resume(co_errored)
    assert(coroutine.status(co_errored) == "dead")

    local s, r = pcall(coroutine.finally, co_finished, function() end)
    assert(not s)
    assert(r == "cannot register a finalizer on dead coroutine")

    s, r = pcall(coroutine.finally, co_errored, function() end)
    assert(not s)
    assert(r == "cannot register a finalizer on dead coroutine")
end

-- coroutine.finally (nil callback is an error)
do
    local co = coroutine.create(function() end)

    local s, r = pcall(coroutine.finally, co, nil)
    assert(not s)
    assert(r == "missing argument #2")
end

-- coroutine.finally (wrapped coroutine cannot run finalizers)
do
    local co
    local wrapped = coroutine.wrap(function()
        co = coroutine.running()
        coroutine.yield()
        return 42
    end)

    wrapped()

    coroutine.finally(co, function() assert(false) end)

    local s, r = pcall(wrapped)
    assert(not s)
    assert(r == "cannot run finalizers from a wrapped coroutine")
end

-- coroutine.finally (cannot register on completed coroutine during dispatch)
do
    local co = coroutine.create(function() end)

    coroutine.finally(co, function()
        local s, r = pcall(coroutine.finally, co, function() end)
        assert(not s)
        assert(r == "cannot register a finalizer on dead coroutine")
    end)

    coroutine.resume(co)
end

-- coroutine.finally (callback is allowed to yield, from both resume and close)
do
    -- outer coroutine because callback yield would have yielded the test
    local outer = coroutine.create(function()
        local co = coroutine.create(function() return 123 end)

        coroutine.finally(co, function(status, value)
            assert(status == "finished" and value == 123)
            coroutine.yield("callback yield result")
        end)

        s, r = coroutine.resume(co)
        assert(s)
        assert(r == 123)

        local co2 = coroutine.create(function() end)
        coroutine.finally(co2, function(status)
            assert(status == "cancelled")
            coroutine.yield("cancelled yield result")
        end)
        s, r = coroutine.close(co2)
        assert(s)
        assert(r == nil)
    end)

    local s, r = coroutine.resume(outer)
    assert(s)
    assert(r == "callback yield result")

    s, r = coroutine.resume(outer)
    assert(s)
    assert(r == "cancelled yield result")

    coroutine.resume(outer)
    assert(coroutine.status(outer) == "dead")
end

-- coroutine.finally (close fires callbacks with a special value)
do
    local co = coroutine.create(function() return 123 end)

    local fres1, fres2
    coroutine.finally(co, function(status, ...)
        assert(status == "cancelled")
        fres1 = select("#", ...)
        assert(fres2 == 0)
    end)
    coroutine.finally(co, function(status, ...)
        assert(status == "cancelled")
        fres2 = select("#", ...)
        assert(fres1 == nil)
    end)

    s, r = coroutine.close(co)
    assert(s)
    assert(r == nil)
    assert(fres1 == 0)
    assert(fres2 == 0)
end

-- coroutine.finally (close, but callback errors)
do
    local co = coroutine.create(function() coroutine.yield(123) end)
    local s, r = coroutine.resume(co)
    assert(s)
    assert(r == 123)

    coroutine.finally(co, function(status)
        error("callback error")
    end)

    s, r = coroutine.close(co)
    assert(not s)
    assert(string.find(r, "callback error"))
end

-- coroutine.finally (close does not cause callback re-run)
do
    local called = 0

    local co_ok = coroutine.create(function() return 123 end)
    coroutine.finally(co_ok, function(status) assert(status == "finished") called += 1 end)
    coroutine.resume(co_ok)
    assert(called == 1)

    local s, r = coroutine.close(co_ok)
    assert(s)
    assert(not r)
    assert(called == 1)

    local co_err = coroutine.create(function() error("error") end)
    coroutine.finally(co_err, function(status) assert(status == "error") called += 1 end)
    coroutine.resume(co_err)
    assert(called == 2)

    s, r = coroutine.close(co_err)
    assert(not s)
    assert(string.find(r, "error"))
    assert(called == 2)
end

-- coroutine.finally (close ignores extra arguments)
do
    local co = coroutine.create(function() coroutine.yield() end)
    assert(coroutine.resume(co))

    local called = false
    coroutine.finally(co, function(status, ...)
        assert(status == "cancelled")
        assert(select("#", ...) == 0)
        called = true
    end)

    local s, r = coroutine.close(co, "extra", nil, 123)
    assert(s)
    assert(r == nil)
    assert(called)
end

-- coroutine.finally (no hard limit on list size)
do
    local co = coroutine.create(function()
        return 2
    end)

    local count = 0
    for i = 1,30000 do
        coroutine.finally(co, function(status, value)
            assert(status == "finished")
            count += 1
        end)
    end

    local s, r = coroutine.resume(co)
    assert(s)
    assert(r == 2)
    assert(count == 30000)
end

-- coroutine.finally (finally can be called on the running coroutine)
do
    local closed = false
    local parent = coroutine.create(function()
        local child = coroutine.create(function()
            coroutine.yield(1)
            error("unreachable")
        end)

        coroutine.finally(coroutine.running(), function()
            closed = true
            coroutine.close(child)
        end)

        local s, r = coroutine.resume(child)
        assert(s)
        assert(r == 1)
        coroutine.yield(2)
    end)

    local s, r = coroutine.resume(parent)
    assert(s)
    assert(r == 2)
    coroutine.close(parent)

    assert(closed)
end

-- coroutine.finally (Promise-like abstraction built using it)
do
    local Promise = {}

    function Promise.new(work)
        local self = {handlers = {}, co = coroutine.create(work)}

        coroutine.finally(self.co, function(status, ...)
            self.status, self.result = status, {...}
            for _, cb in ipairs(self.handlers) do
                cb(status, ...)
            end
        end)

        function self:andThen(cb)
            if self.status then
                cb(self.status, table.unpack(self.result))
            else
                table.insert(self.handlers, cb)
            end
            return self
        end

        return self
    end

    function Promise.all(promises)
        return Promise.new(function()
            local results = {}
            local remaining = #promises
            local caller = coroutine.running()

            for i, p in ipairs(promises) do
                p:andThen(function(status, ...)
                    results[i] = {status, ...}
                    remaining -= 1
                    if remaining == 0 and coroutine.status(caller) == "suspended" then
                        coroutine.resume(caller, results)
                    end
                end)
            end

            if remaining == 0 then
                return results
            end

            return coroutine.yield()
        end)
    end

    local outcomes = {}
    local function record(k)
        return function(s, ...)
            outcomes[k] = {s, ...}
        end
    end

    -- success: eager and late handlers both see 'finished' with return values
    local ok = Promise.new(function() return 123 end):andThen(record("ok"))
    coroutine.resume(ok.co)
    ok:andThen(record("ok_late"))
    assert(outcomes.ok[1] == "finished" and outcomes.ok[2] == 123)
    assert(outcomes.ok_late[1] == "finished" and outcomes.ok_late[2] == 123)

    -- error: handler sees 'error' with the raised message
    local err = Promise.new(function() error("failed") end):andThen(record("err"))
    coroutine.resume(err.co)
    assert(outcomes.err[1] == "error" and string.find(outcomes.err[2], "failed"))

    -- cancellation: close on a yielded coroutine surfaces 'cancelled'
    local canc = Promise.new(function() coroutine.yield() end):andThen(record("canc"))
    coroutine.resume(canc.co)
    coroutine.close(canc.co)
    assert(outcomes.canc[1] == "cancelled")

    -- Promise.all: aggregate a batch of promises across every completion mode
    local p1 = Promise.new(function() return "one" end)
    local p2 = Promise.new(function() error("two") end)
    local p3 = Promise.new(function() coroutine.yield() end)

    local batch = Promise.all({p1, p2, p3}):andThen(record("batch"))
    coroutine.resume(batch.co)

    coroutine.resume(p1.co)
    coroutine.resume(p2.co)
    coroutine.resume(p3.co)
    coroutine.close(p3.co)

    assert(outcomes.batch[1] == "finished")
    local all = outcomes.batch[2]
    assert(all[1][1] == "finished" and all[1][2] == "one")
    assert(all[2][1] == "error" and string.find(all[2][2], "two"))
    assert(all[3][1] == "cancelled")
end

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print "testing coroutines with host finalizer API"

do
    local co = coroutine.create(function() return 123, "yay" end)

    local finalized = {}
    coroutine.finally(co, function(status, value, message)
        assert(coroutine.running() ~= co)
        assert(status == "finished")
        assert(value == 123)
        assert(message == "yay")
        table.insert(finalized, "first")
    end)
    coroutine.finally(co, function(status, value, message)
        assert(status == "finished")
        assert(value == 123)
        assert(message == "yay")
        table.insert(finalized, "second")
    end)

    local s, r1, r2 = hostresume(co)
    assert(s)
    assert(r1 == 123 and r2 == "yay")
    assert(finalized[1] == "second")
    assert(finalized[2] == "first")
end

do
    local co = coroutine.create(function() error("coroutine error") end)

    local finalized = false
    coroutine.finally(co, function(status, message)
        assert(status == "error")
        assert(string.find(message, "coroutine error"))
        finalized = true
    end)

    local s, r = hostresume(co)
    assert(not s)
    assert(string.find(r, "coroutine error"))
    assert(finalized)
end

do
    local count = 0
    local co = coroutine.create(function() coroutine.yield() end)

    coroutine.finally(co, function(status)
        assert(status == "finished")
        count += 1
    end)

    hostresume(co)
    assert(count == 0)

    local s, r = hostresume(co)
    assert(s)
    assert(r == nil)
    assert(count == 1)
end

do
    local co = coroutine.create(function() return 123 end)

    local ran_first, ran_second = false, false
    coroutine.finally(co, function()
        ran_first = true
    end)
    coroutine.finally(co, function()
        ran_second = true
        error("callback error")
    end)

    local s, r = hostresume(co)
    assert(not s)
    assert(string.find(r, "callback error"))
    assert(ran_second)
    assert(not ran_first)
end

do
    local co = coroutine.create(function()
        coroutine.yield("ignored")
        error("unreachable")
    end)

    local called = false
    coroutine.finally(co, function(status, ...)
        assert(status == "cancelled")
        assert(select("#", ...) == 0)
        assert(coroutine.status(co) == "dead")
        called = true
    end)

    hostresume(co)

    local s, r = hostcancel(co)
    assert(s)
    assert(r == nil)
    assert(called)
end

do
    local co = coroutine.create(function() error("unreachable") end)

    local called = false
    coroutine.finally(co, function(status, ...)
        assert(status == "cancelled")
        assert(select("#", ...) == 0)
        assert(coroutine.status(co) == "dead")
        called = true
    end)

    local s, r = hostcancel(co)
    assert(s)
    assert(r == nil)
    assert(called)
end

do
    local co = coroutine.create(function() end)

    local ran_first, ran_second = false, false
    coroutine.finally(co, function()
        ran_first = true
    end)
    coroutine.finally(co, function(status, ...)
        assert(status == "cancelled")
        assert(select("#", ...) == 0)
        ran_second = true
        error("cancel callback error")
    end)

    local s, r = hostcancel(co)
    assert(not s)
    assert(string.find(r, "cancel callback error"))
    assert(ran_second)
    assert(not ran_first)
end

-- finalizer function can only be called once
do
    local co = coroutine.create(function()
        return 2
    end)

    local checked
    coroutine.finally(co, function(status, value)
        local finalizer = debug.info(2, "f")
        local s, r = pcall(finalizer)
        assert(not s)
        assert(r == "finalizer function has already been called")
        checked = true
    end)

    local s, r = hostresume(co)
    assert(s)
    assert(r == 2)

    assert(checked)
end

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print("testing coverage")

function foo()
	local x = 1
	local y = 2
	assert(x + y)
end

function bar()
	local function one(x)
		return x
	end

	local two = function(x)
		return x
	end

	one(1)
end

function validate(stats, hits, misses)
	local checked = {}

	for _,l in ipairs(hits) do
		if not (stats[l] and stats[l] > 0) then
			return false, string.format("expected line %d to be hit", l)
		end
		checked[l] = true
	end

	for _,l in ipairs(misses) do
		if not (stats[l] and stats[l] == 0) then
			return false, string.format("expected line %d to be missed", l)
		end
		checked[l] = true
	end

	for k,v in pairs(stats) do
		if type(k) == "number" and not checked[k] then
			return false, string.format("expected line %d to be absent", k)
		end
	end

	return true
end

foo()
c = getcoverage(foo)
assert(#c == 1)
assert(c[1].name == "foo")
assert(c[1].linedefined == 4)
assert(c[1].depth == 0)
assert(validate(c[1], {5, 6, 7}, {}))

bar()
c = getcoverage(bar)
assert(#c == 3)
assert(c[1].name == "bar")
assert(c[1].linedefined == 10)
assert(c[1].depth == 0)
assert(validate(c[1], {11, 15, 19}, {}))
assert(c[2].name == "one")
assert(c[2].linedefined == 11)
assert(c[2].depth == 1)
assert(validate(c[2], {12}, {}))
assert(c[3].name == nil)
assert(c[3].linedefined == 15)
assert(c[3].depth == 1)
assert(validate(c[3], {}, {16}))

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print('testing yields from C functions')

function ecall(fn, ...)
    local ok, err = pcall(fn, ...)
    print(ok, err)
    assert(not ok)
    return err:sub(err:find(": ") + 2, #err)
end

function resume(co, ...)
    local ok, result = coroutine.resume(co)
    print(ok, result)
    assert(ok)
    return result
end

function eresume(co, ...)
    local ok, err = coroutine.resume(co)
    print(ok, err)
    assert(not ok)
    return err:sub(err:find(": ") + 2, #err)
end

-- Regular yield from a C function
do
    local co = coroutine.wrap(singleYield)
    assert(co() == 2)
    assert(co() == 4)
end

-- Multiple yields from a C function
do
    local co = coroutine.wrap(multipleYields)
    assert(co(10) == 11)
    assert(co() == 12)
    assert(co() == 13)
    assert(co() == 14)
end

-- Multiple yields from a C function (unused extra arguments)
do
    local co = coroutine.wrap(multipleYields)
    assert(co(10, -1) == 11)
    assert(co(-1, -2) == 12)
    assert(co(-1, -2) == 13)
    assert(co(-1, -2) == 14)
end

-- Multiple yields from nested yieldable C functions
do
    local co = coroutine.wrap(multipleYieldsWithNestedCall)
    assert(co(10, true) == 105)
    assert(co() == 115)
    assert(co() == 210)
    assert(co() == 220)
end

-- Multiple yields from nested yieldable C functions (unused extra arguments)
do
    local co = coroutine.wrap(multipleYieldsWithNestedCall)
    assert(co(10, true, -1) == 105)
    assert(co(-1, -2) == 115)
    assert(co(-1, -2) == 210)
    assert(co(-1, -2) == 220)
end

do
    local co = coroutine.wrap(multipleYieldsWithNestedCall)
    assert(co(10, false) == 110)
    assert(co() == 210)
    assert(co() == 220)
end

local function nonyieldable(x, y)
    return x / y
end

local function yieldable(x, y)
    local a, b = coroutine.yield(x + y)

    for i = 1,10 do
        a, b = coroutine.yield(a * b)
    end

    coroutine.yield(a - b)
    return x / y
end

-- yieldable Luau function that acts as a pass-through
do
    local co = coroutine.create(function(x, y)
        return yieldable(x, y)
    end)

    local s, x = coroutine.resume(co, 1, 2)
    assert(s)
    assert(x == 3)

    for i = 1, 10 do
        local s, x = coroutine.resume(co, 4, 8)
        assert(s)
        assert(x == 32)
    end

    local s, x = coroutine.resume(co, 10, 5)
    assert(s)
    assert(x == 5)
    local s, x = coroutine.resume(co)
    assert(s)
    assert(x == 0.5)
end

-- yieldable C function that acts as a pass-through (regular)
local function passthroughcheck(f)
    local x = f(nonyieldable, 1, 2)
    assert(x == 0.5)
end

passthroughcheck(passthroughCall)
passthroughcheck(passthroughCallMoreResults)
passthroughcheck(passthroughCallArgReuse)
passthroughcheck(passthroughCallVaradic)
passthroughcheck(passthroughCallWithState)

-- yieldable C function that acts as a pass-through (yield)
local function passthroughcheckyield(f)
    local co = coroutine.create(function(x, y)
        return f(yieldable, x, y)
    end)

    local s, x = coroutine.resume(co, 1, 2)
    assert(s)
    assert(x == 3)

    for i = 1, 10 do
        local s, x = coroutine.resume(co, 4, 8)
        assert(s)
        assert(x == 32)
    end

    local s, x = coroutine.resume(co, 10, 5)
    assert(s)
    assert(x == 5)
    local s, x = coroutine.resume(co)
    assert(s)
    assert(x == 0.5)
end

passthroughcheckyield(passthroughCall)
passthroughcheckyield(passthroughCallMoreResults)
passthroughcheckyield(passthroughCallArgReuse)
passthroughcheckyield(passthroughCallVaradic)
passthroughcheckyield(passthroughCallWithState)

-- yieldable C function that acts as a pass-through (regular, pcall to Luau)
local function nonyieldablepcall(x, y)
    local status, result = pcall(nonyieldable, x, y)
    assert(status)
    return result
end

local function passthroughcheckpcall(f)
    local x = f(nonyieldablepcall, 1, 2)
    assert(x == 0.5)
end

passthroughcheckpcall(passthroughCall)
passthroughcheckpcall(passthroughCallMoreResults)
passthroughcheckpcall(passthroughCallArgReuse)
passthroughcheckpcall(passthroughCallVaradic)
passthroughcheckpcall(passthroughCallWithState)

-- yieldable C function that acts as a pass-through (regular, pcall to C)
local function nonyieldablepcallc(x, y)
    local status, result = pcall(assert, x / y)
    assert(status)
    return result
end

local function passthroughcheckpcallc(f)
    local x = f(nonyieldablepcallc, 1, 2)
    assert(x == 0.5)
end

passthroughcheckpcallc(passthroughCall)
passthroughcheckpcallc(passthroughCallMoreResults)
passthroughcheckpcallc(passthroughCallArgReuse)
passthroughcheckpcallc(passthroughCallVaradic)
passthroughcheckpcallc(passthroughCallWithState)

-- yieldable C function that acts as a pass-through (regular, direct pcall)
local function passthroughcheckpcallcdirect(f)
    local status, x = f(pcall, function(y) return 1 / y end, 2)
    assert(status)
    assert(x == 0.5)
end

-- only variadic functions are tested here because pcall returns status as well
passthroughcheckpcallcdirect(passthroughCallVaradic)
passthroughcheckpcallcdirect(passthroughCallWithState)

-- test that error throws correctly restore C call counter
if not limitedstack then
	local function errf()
		error("boom")
	end

	for i = 1, 100 do
		local ok, err = pcall(function() passthroughCallVaradic(errf) end)
		assert(not ok)
		assert(string.find(err, "boom"), `iter {i}: expected boom, got {err}`)
	end

	local count = 0
	local function foo()
		count += 1
		pcall(1)
		coroutine.wrap(foo)()
	end
	local ok2 = pcall(foo)
	assert(not ok2)
	assert(count == 200, `expected count == 200 (MAXCCALLS), got {count}`)
end

local function ok_simple()
    return 100
end

local function err_simple()
    error("error_sync")
end

local function yield_then_ok()
    coroutine.yield(15)
    return 5
end

local function yield_then_err()
    coroutine.yield(25)
    error("error_async")
end

assert(pcallThenCall(ok_simple, ok_simple) == 100 * 100)
assert(ecall(pcallThenCall, ok_simple, err_simple) == "error_sync")

assert(pcallThenCall(err_simple, ok_simple) == -100)
assert(ecall(pcallThenCall, err_simple, err_simple) == "error_sync")

do
    local co = coroutine.create(function() return pcallThenCall(ok_simple, yield_then_ok) end)
    
    assert(resume(co) == 15)
    assert(resume(co) == 100 * 5)
end

do
    local co = coroutine.create(function() return pcallThenCall(ok_simple, yield_then_err) end)
    
    assert(resume(co) == 25)
    assert(eresume(co) == "error_async")
end

do
    local co = coroutine.create(function() return pcallThenCall(yield_then_ok, ok_simple) end)

    assert(resume(co) == 15)
    assert(resume(co) == 5 * 100)
end

do
    local co = coroutine.create(function() return pcallThenCall(yield_then_ok, err_simple) end)
    
    assert(resume(co) == 15)
    assert(eresume(co) == "error_sync")
end

do
    local co = coroutine.create(function() return pcallThenCall(yield_then_ok, yield_then_ok) end)
    
    assert(resume(co) == 15)
    assert(resume(co) == 15)
    assert(resume(co) == 5 * 5)
end

do
    local co = coroutine.create(function() return pcallThenCall(yield_then_ok, yield_then_err) end)

    assert(resume(co) == 15)
    assert(resume(co) == 25)
    assert(eresume(co) == "error_async")
end

do
    local co = coroutine.create(function() return pcallThenCall(yield_then_err, yield_then_ok) end)

    assert(resume(co) == 25)
    assert(resume(co) == 15)
    assert(resume(co) == -1 * 5)
end

do
    local co = coroutine.create(function() return pcallThenCall(err_simple, yield_then_ok) end)

    assert(resume(co) == 15)
    assert(resume(co) == -1 * 5)
end

-- extra tests where second call in continuation is also protected
do
    local co = coroutine.create(function() return pcallThenPcall(yield_then_ok, ok_simple) end)

    assert(resume(co) == 15)
    assert(resume(co) == 5 * 100)
end

assert(pcallThenPcall(ok_simple, err_simple) == 100 * -1)

do
    local co = coroutine.create(function() return pcallThenPcall(yield_then_err, yield_then_ok) end)

    assert(resume(co) == 25)
    assert(resume(co) == 15)
    assert(resume(co) == -1 * 5)
end

return "OK"

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print "testing datetime library"

local function checkerr (msg, f, ...)
  local stat, err = pcall(f, ...)
  assert(not stat and string.find(err, msg, 1, true))
end

assert(os.date("") == "")
assert(os.date("!") == "")
local x = string.rep("a", 10000)
assert(os.date(x) == x)
local t = os.time()
D = os.date("*t", t)
assert(os.date(string.rep("%d", 1000), t) ==
       string.rep(os.date("%d", t), 1000))
assert(os.date(string.rep("%", 200)) == string.rep("%", 100))
assert(os.date("", -1) == nil)

assert(os.time({ year = 1969, month = 12, day = 31, hour = 23, min = 59, sec = 59}) == nil) -- just before start
assert(os.time({ year = 1970, month = 1, day = 1, hour = 0, min = 0, sec = 0}) == 0) -- start
assert(os.time({ year = 3000, month = 12, day = 31, hour = 23, min = 59, sec = 59}) == 32535215999) -- just before Windows max range
assert(os.time({ year = 1970, month = 1, day = 1, hour = 0, min = 0, sec = -1}) == nil) -- going before using time fields

assert(os.time({ year = 2000, month = 6, day = 10, hour = 0, min = 0, sec = 0}) == 960595200)
assert(os.time({ year = 2000, month = 6, day = 10, hour = 0, min = 0, sec = -86400}) == 960508800)
assert(os.time({ year = 2000, month = 6, day = 10, hour = 0, min = 0, sec = 86400}) == 960681600)
assert(os.time({ year = 2000, month = 6, day = 10, hour = 0, min = -600, sec = 0}) == 960559200)
assert(os.time({ year = 2000, month = 6, day = 10, hour = 0, min = 600, sec = 0}) == 960631200)
assert(os.time({ year = 2000, month = 6, day = 10, hour = -600, min = 0, sec = 0}) == 958435200)
assert(os.time({ year = 2000, month = 6, day = 10, hour = 600, min = 0, sec = 0}) == 962755200)
assert(os.time({ year = 2000, month = 6, day = -100, hour = 0, min = 0, sec = 0}) == 951091200)
assert(os.time({ year = 2000, month = 6, day = 1000, hour = 0, min = 0, sec = 0}) == 1046131200)
assert(os.time({ year = 2000, month = -60, day = 10, hour = 0, min = 0, sec = 0}) == 787017600)
assert(os.time({ year = 2000, month = 60, day = 10, hour = 0, min = 0, sec = 0}) == 1102636800)

assert(os.time({ year = 2000, month = 6, day = 10, hour = 0, min = 0, sec = -86400000}) == 874195200)
assert(os.time({ year = 2000, month = 6, day = 10, hour = 0, min = 0, sec = 86400000}) == 1046995200)
assert(os.time({ year = 2000, month = 6, day = 10, hour = 0, min = -600000, sec = 0}) == 924595200)
assert(os.time({ year = 2000, month = 6, day = 10, hour = 0, min = 600000, sec = 0}) == 996595200)
assert(os.time({ year = 2100, month = 6, day = 10, hour = -600000, min = 0, sec = 0}) == 1956268800)
assert(os.time({ year = 2100, month = 6, day = 10, hour = 600000, min = 0, sec = 0}) == 6276268800)
assert(os.time({ year = 2100, month = 6, day = -10000, hour = 0, min = 0, sec = 0}) == 3251404800)
assert(os.time({ year = 2100, month = 6, day = 100000, hour = 0, min = 0, sec = 0}) == 12755404800)
assert(os.time({ year = 2100, month = -600, day = 10, hour = 0, min = 0, sec = 0}) == 2522707200)
assert(os.time({ year = 2100, month = 600, day = 10, hour = 0, min = 0, sec = 0}) == 5678380800)

local function checkDateTable (t)
  local D = os.date("!*t", t)
  assert(os.time(D) == t)
  local DC = os.date("!%Y %m %d %H %M %S %w %j"):split(" ")
  assert(D.year == tonumber(DC[1]))
  assert(D.month == tonumber(DC[2]))
  assert(D.day == tonumber(DC[3]))
  assert(D.hour == tonumber(DC[4]))
  assert(D.min == tonumber(DC[5]))
  assert(D.sec == tonumber(DC[6]))
  assert(D.wday == tonumber(DC[7]) + 1)
  assert(D.yday == tonumber(DC[8]))
end

checkDateTable(os.time())

checkerr("invalid conversion specifier", os.date, "%9")
checkerr("invalid conversion specifier", os.date, "%O")
checkerr("invalid conversion specifier", os.date, "%E")
checkerr("invalid conversion specifier", os.date, "%Ea")

checkerr("missing", os.time, {hour = 12})   -- missing date

do
  local D = os.date("*t")
  local t = os.time(D)
  if D.isdst == nil then
    print("no daylight saving information")
  else
    assert(type(D.isdst) == 'boolean')
  end
  D.isdst = nil
  local t1 = os.time(D)
  assert(t == t1)   -- if isdst is absent uses correct default
end

local D = os.date("*t")
t = os.time(D)
D.year = D.year-1;
local t1 = os.time(D)
-- allow for leap years
assert(math.abs(os.difftime(t,t1)/(24*3600) - 365) < 2)

-- should not take more than 1 second to execute these two lines
t = os.time()
t1 = os.time(os.date("!*t"))
local diff = os.difftime(t1,t)
assert(0 <= diff and diff <= 1)
diff = os.difftime(t,t1)
assert(-1 <= diff and diff <= 0)

local t1 = os.time{year=2000, month=10, day=1, hour=23, min=12}
local t2 = os.time{year=2000, month=10, day=1, hour=23, min=10, sec=19}
assert(os.difftime(t1,t2) == 60*2-19)

assert(os.time({ year = 1970, day = 1, month = 1, hour = 0}) == 0)

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print "testing debug library"

-- traceback
function foo(...)
	return debug.traceback(...)
end

function bar()
	coroutine.yield()
end

assert(foo():find("foo") > 0)
assert(foo("hello"):find("hello") > 0)
assert(foo("hello"):find("foo") > 0)
assert(foo("hello", 2):find("hello") > 0)
assert(foo("hello", 2):find("foo") == nil)

local co = coroutine.create(bar)
coroutine.resume(co)

assert(debug.traceback(co):find("bar") > 0)
assert(debug.traceback(co, "hello"):find("hello") > 0)
assert(debug.traceback(co, "hello"):find("bar") > 0)
assert(debug.traceback(co, "hello", 2):find("hello") > 0)
assert(debug.traceback(co, "hello", 2):find("bar") == nil)

-- traceback for the top frame
function halp(key, value)
	local t = {}
	t[key] = value -- line 30
	return t
end

local co2 = coroutine.create(halp)
coroutine.resume(co2, 0 / 0, 42)

assert(debug.traceback(co2) == "debug.luau:31 function halp\n")
assert(debug.info(co2, 0, "l") == 31)
assert(debug.info(co2, 0, "f") == halp)

-- info errors
function qux(...)
	local ok, err = pcall(debug.info, ...)
	assert(not ok)
	return err
end

assert(qux():find("function or level expected"))
assert(qux(1):find("string expected"))
assert(qux(-1):find("level can't be negative"))
assert(qux(1, "?"):find("invalid option"))
assert(qux(1, "nn"):find("duplicate option"))
assert(qux(co):find("function or level expected"))
assert(qux(co, 1):find("string expected"))

-- info single-arg returns
function baz(...)
	return debug.info(...)
end

assert(baz(0, "n") == "info")
assert(baz(1, "n") == "baz")
assert(baz(2, "n") == "") -- main/anonymous
assert(baz(3, "n") == nil)
assert(baz(0, "s") == "[C]")
assert(baz(1, "s") == "debug.luau")
assert(baz(0, "l") == -1)
assert(baz(1, "l") > 42)
assert(baz(0, "f") == debug.info)
assert(baz(1, "f") == baz)
assert(baz(0, "a") == 0)
assert(baz(1, "a") == 0)
assert(baz(co, 1, "n") == "bar")
assert(baz(co, 2, "n") == nil)
assert(baz(math.sqrt, "n") == "sqrt")
assert(baz(math.sqrt, "f") == math.sqrt) -- yes this is pointless

local t = { foo = function() return 1 end }
assert(baz(t.foo, "n") == "foo")

-- info multi-arg returns
function quux(...)
	return {debug.info(...)}
end

assert(#(quux(1, "nlsf")) == 4)
assert(quux(1, "nlsf")[1] == "quux")
assert(quux(1, "nlsf")[2] > 64)
assert(quux(1, "nlsf")[3] == "debug.luau")
assert(quux(1, "nlsf")[4] == quux)

-- info arity
function quuz(f)
	local a, v = debug.info(f, "a")
	return tostring(a) .. " " .. tostring(v)
end

assert(quuz(math.cos) == "0 true") -- C functions are treated as fully variadic
assert(quuz(function() end) == "0 false")
assert(quuz(function(...) end) == "0 true")
assert(quuz(function(a, b) end) == "2 false")
assert(quuz(function(a, b, ...) end) == "2 true")

-- info linedefined & line
function testlinedefined()
	local line = debug.info(1, "l")
	local linedefined = debug.info(testlinedefined, "l")
	assert(linedefined + 1 == line)
end

testlinedefined()

-- don't leave garbage on the other thread
local wrapped1 = coroutine.create(function()
	local thread = coroutine.create(function(target)
		for i = 1, 100 do pcall(debug.info, target, 0, "llf") end
		return 123
	end)

	local success, res = coroutine.resume(thread, coroutine.running())
	assert(success)
	assert(res == 123)
end)

coroutine.resume(wrapped1)

local wrapped2 = coroutine.create(function()
	local thread = coroutine.create(function(target)
		for i = 1, 100 do pcall(debug.info, target, 0, "ff") end
		return 123
	end)

	local success, res = coroutine.resume(thread, coroutine.running())
	assert(success)
	assert(res == 123)
end)

coroutine.resume(wrapped2)

local wrapped3 = coroutine.create(function()
	local thread = coroutine.create(function(target)
		for i = 1, 100 do pcall(debug.info, target, 0, "?f") end
		return 123
	end)

	local success, res = coroutine.resume(thread, coroutine.running())
	assert(success)
	assert(res == 123)
end)

coroutine.resume(wrapped3)

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print "testing debugger" -- note, this file can't run in isolation from C tests

local a = 5

function foo(b, ...)
	print("in foo", b)
	a = 6
end

breakpoint(8)

foo(50, 42)

breakpoint(16) -- next line
print("here")

function coro(arg)
	print("before coro break")
	a = arg
	print("after coro break")
	return 42
end

breakpoint(20) -- break inside coro()

a = 7

local co = coroutine.create(coro)
local _, res = coroutine.resume(co, 8) -- this breaks and resumes!
assert(res == 42)

local cof = coroutine.wrap(coro)
assert(cof(9) == 42) -- this breaks and resumes!

function corobad()
	print("before coro break")
	error("oops")
end

assert(a == 9)

breakpoint(38) -- break inside corobad()

local co = coroutine.create(corobad)
assert(coroutine.resume(co) == false) -- this breaks, resumes and dies!

function bar()
	print("in bar")
end

breakpoint(49)
breakpoint(49, false) -- validate that disabling breakpoints works

bar()

local function breakpointSetFromMetamethod()
	local a = setmetatable({}, {
		__index = function()
			breakpoint(67)
			return 2
		end
	})

	local b = a.x

	assert(b == 2)
end

breakpointSetFromMetamethod()

-- break inside function with non-monotonic line info
local function cond(a)
	if a then
		print('a')
	else
		print('not a')
	end
end

breakpoint(77)

pcall(cond, nil) -- prevent inlining

local function continueLocals()
	repeat
		local x = tostring(game)
		do continue end
		local a1, a2, a3, a4, a5, a6
	until pcall(
		function()
			print("1" .. x)
			print("2")
		end, nil
	) or true
end

breakpoint(93)

pcall(continueLocals, nil) -- prevent inlining

-- coroutine.finally (debugger can be in the coroutine and in the callback)
local function cofinallytest()
	local co = coroutine.create(function(arg)
		print(arg)
		return arg * 2
	end)

	local fres
	coroutine.finally(co, function(status, value)
		assert(status == "finished")
		fres = value
	end)

	local s, r = coroutine.resume(co, 21)
	assert(s)
	assert(r == 42)
	assert(fres == 42)
end

breakpoint(105)
breakpoint(106)
breakpoint(111)

pcall(cofinallytest, nil) -- prevent inlining

-- coroutine.finally (coverage for wrapped coroutine error after breakpoint resume)
local function cowrapfinallytest()
	local co
	local wrapped = coroutine.wrap(function(arg)
		co = coroutine.running()
		coroutine.yield()
		return arg * 2
	end)

	wrapped(21)

	coroutine.finally(co, function() assert(false) end)

	local s, r = pcall(wrapped)
	assert(not s)
	assert(r == "cannot run finalizers from a wrapped coroutine")
end

breakpoint(131)
breakpoint(132)

pcall(cowrapfinallytest, nil) -- prevent inlining

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print("testing errors")

function doit (s)
  local f, msg = loadstring(s)
  if f == nil then return msg end
  local cond, msg = pcall(f)
  return (not cond) and msg
end


function checkmessage (prog, msg)
  -- assert(string.find(doit(prog), msg, 1, true))
end

function checksyntax (prog, extra, token, line)
  local msg = doit(prog)
  token = string.gsub(token, "(%p)", "%%%1")
  local pt = string.format([[^%%[string ".*"%%]:]]) -- only check that an error happened - ignore token/line since Luau error messages differ from Lua substantially
  assert(string.find(msg, pt))
  assert(string.find(msg, msg, 1, true))
end


-- test error message with no extra info
assert(doit("error('hi', 0)") == 'hi')

-- test error message with no info
-- assert(doit("error()") == nil)


-- test common errors/errors that crashed in the past
assert(doit("unpack({}, 1, n=2^30)"))
assert(doit("a=math.sin()"))
assert(not doit("tostring(1)") and doit("tostring()"))
assert(doit("tonumber()"))
assert(doit("repeat until 1; a"))
checksyntax("break label", "", "label", 1)
assert(doit(";"))
assert(doit("a=1;;"))
assert(doit("return;;"))
assert(doit("assert(false)"))
assert(doit("assert(nil)"))
assert(doit("a=math.sin\n(3)"))
assert(doit("function a (... , ...) end"))
assert(doit("function a (, ...) end"))

checksyntax([[
  local a = {4

]], "'}' expected (to close '{' at line 1)", "<eof>", 3)


-- tests for better error messages

checkmessage("a=1; bbbb=2; a=math.sin(3)+bbbb(3)", "global 'bbbb'")
checkmessage("a=1; local a,bbbb=2,3; a = math.sin(1) and bbbb(3)",
       "local 'bbbb'")
checkmessage("a={}; do local a=1 end a:bbbb(3)", "method 'bbbb'")
checkmessage("local a={}; a.bbbb(3)", "field 'bbbb'")
assert(not string.find(doit("a={13}; local bbbb=1; a[bbbb](3)"), "'bbbb'"))
checkmessage("a={13}; local bbbb=1; a[bbbb](3)", "number")

aaa = nil
checkmessage("aaa.bbb:ddd(9)", "global 'aaa'")
checkmessage("local aaa={bbb=1}; aaa.bbb:ddd(9)", "field 'bbb'")
checkmessage("local aaa={bbb={}}; aaa.bbb:ddd(9)", "method 'ddd'")
checkmessage("local a,b,c; (function () a = b+1 end)()", "upvalue 'b'")
assert(not doit("local aaa={bbb={ddd=next}}; aaa.bbb:ddd(nil)"))

checkmessage("b=1; local aaa='a'; x=aaa+b", "local 'aaa'")
checkmessage("aaa={}; x=3/aaa", "global 'aaa'")
checkmessage("aaa='2'; b=nil;x=aaa*b", "global 'b'")
checkmessage("aaa={}; x=-aaa", "global 'aaa'")
assert(not string.find(doit("aaa={}; x=(aaa or aaa)+(aaa and aaa)"), "'aaa'"))
assert(not string.find(doit("aaa={}; (aaa or aaa)()"), "'aaa'"))

checkmessage([[aaa=9
repeat until 3==3
local x=math.sin(math.cos(3))
if math.sin(1) == x then return math.sin(1) end   -- tail call
local a,b = 1, {
  {x='a'..'b'..'c', y='b', z=x},
  {1,2,3,4,5} or 3+3<=3+3,
  3+1>3+1,
  {d = x and aaa[x or y]}}
]], "global 'aaa'")

checkmessage([[
local x,y = {},1
if math.sin(1) == 0 then return 3 end    -- return
x.a()]], "field 'a'")

checkmessage([[
prefix = nil
insert = nil
while 1 do  
  local a
  if nil then break end
  insert(prefix, a)
end]], "global 'insert'")

checkmessage([[  -- tail call
  return math.sin("a")
]], "'sin'")

checkmessage([[collectgarbage("nooption")]], "invalid option")

checkmessage([[x = print .. "a"]], "concatenate")

checkmessage("getmetatable(io.stdin).__gc()", "no value")

print'+'


-- testing line error

function lineerror (s)
  local err,msg = pcall(loadstring(s))
  local line = string.match(msg, ":(%d+):")
  return line and line+0
end

assert(lineerror("local a\n for i=1,'a' do \n print(i) \n end") == 2)
-- assert(lineerror("\n local a \n for k,v in 3 \n do \n print(k) \n end") == 3)
-- assert(lineerror("\n\n for k,v in \n 3 \n do \n print(k) \n end") == 4)
assert(lineerror("function a.x.y ()\na=a+1\nend") == 1)

local p = [[
function g() f() end
function f(x) error('a', X) end
g()
]]
X=3;assert(lineerror(p) == 3)
X=0;assert(lineerror(p) == nil)
X=1;assert(lineerror(p) == 2)
X=2;assert(lineerror(p) == 1)

lineerror = nil

do
  C = 0
  -- local l = debug.getinfo(1, "l").currentline
  function y () C=C+1; y() end

  local function checkstackmessage (m)
    return (string.find(m, "^.-:%d+: stack overflow"))
  end

  assert(checkstackmessage(doit('y()')))
  assert(checkstackmessage(doit('y()')))
  assert(checkstackmessage(doit('y()')))

  -- teste de linhas em erro
  C = 0
  local l1
  local function g()
    -- l1 = debug.getinfo(1, "l").currentline
    y()
  end
  local _, stackmsg = xpcall(g, debug.traceback)
  local stack = {}
  for line in string.gmatch(stackmsg, "[^\n]*") do
    local curr = string.match(line, ":(%d+):")
    if curr then table.insert(stack, tonumber(curr)) end
  end
end

-- C stack overflow
local ehline

local function cstackoverflows(triggerfunc)
  local count = 1
  local cso = setmetatable({}, {
    __index = function(self, i)
      count = count + 1
      return self[i]
    end,
    __newindex = function(self, i, v)
      count = count + 1
      self[i] = v
    end,
    __tostring = function(self)
      count = count + 1
      return tostring(self)
    end
  })

  local function ehassert(cond)
    if not cond then
      ehline = debug.info(2, "l")
      error()
    end
  end

  local userdata = newproxy(true)
  getmetatable(userdata).__index = print
  assert(debug.info(print, "s") == "[C]")

  return xpcall(triggerfunc, function(e)
    ehassert(string.find(e, "C stack overflow"))
    print("after __tostring C stack overflow", count) -- 198: 1 resume + 1 xpcall + 198 luaB_tostring calls (which runs our __tostring successfully 197 times, erroring on the last attempt)
    ehassert(count > 1)

    local ps, pe

    -- __tostring overflow (lua_call)
    count = 1
    ps, pe = pcall(tostring, cso)
    print("after __tostring overflow in handler", count) -- 23: xpcall error handler + pcall + 23 luaB_tostring calls
    ehassert(not ps and string.find(pe, "error in error handling"))
    ehassert(count > 1)

    -- __index overflow (callTMres)
    count = 1
    ps, pe = pcall(function() return cso[cso] end)
    print("after __index overflow in handler", count) -- 23: xpcall error handler + pcall + 23 __index calls
    ehassert(not ps and string.find(pe, "error in error handling"))
    ehassert(count > 1)

    -- __newindex overflow (callTM)
    count = 1
    ps, pe = pcall(function() cso[cso] = "kohuke" end)
    print("after __newindex overflow in handler", count) -- 23: xpcall error handler + pcall + 23 __newindex calls
    ehassert(not ps and string.find(pe, "error in error handling"))
    ehassert(count > 1)

    -- test various C __index invocations on userdata
    ehassert(pcall(function() return userdata[userdata] end)) -- LOP_GETTABLE
    ehassert(pcall(function() return userdata[1] end)) -- LOP_GETTABLEN
    ehassert(pcall(function() return userdata.StringConstant end)) -- LOP_GETTABLEKS (luau_callTM)

    -- lua_resume test
    local coro = coroutine.create(function() end)
    ps, pe = coroutine.resume(coro)
    ehassert(not ps and string.find(pe, "C stack overflow"))

    return true
  end, cso)
end

if not limitedstack then
  -- xpcall error handler on immediate path
  do
    local s, e = cstackoverflows(tostring)
    
    assert(not s)
    assert(e == true, "error in xpcall eh, line " .. tostring(ehline))
  end

  -- xpcall error handler on a resume after yielded path
  do
    local wrap = coroutine.wrap(function()
      return cstackoverflows(function(x)
        coroutine.yield()
        return tostring(x)
      end)
    end)

    wrap()

    local s, e = wrap()
    assert(not s)
    assert(e == true, "error in xpcall eh, line " .. tostring(ehline))
  end
end

--[[
local i=1
while stack[i] ~= l1 do
  assert(stack[i] == l)
  i = i+1
end
assert(i > 15)
]]--

-- error in error handling
local res, msg = xpcall(error, error)
assert(not res and type(msg) == 'string')

local function f (x)
  if x==0 then error('a\n')
  else
    local aux = function () return f(x-1) end
    local a,b = xpcall(aux, aux)
    return a,b
  end
end

do
  f(3)
end

-- non string messages
function f() error{msg='x'} end
res, msg = xpcall(f, function (r) return {msg=r.msg..'y'} end)
assert(msg.msg == 'xy')

print('+')
checksyntax("syntax error", "", "error", 1)
checksyntax("1.000", "", "1.000", 1)
checksyntax("[[a]]", "", "[[a]]", 1)
checksyntax("'aa'", "", "'aa'", 1)

-- test 255 as first char in a chunk
checksyntax("\255a = 1", "", "\255", 1)

doit('I = loadstring("a=9+"); a=3')
assert(a==3 and I == nil)
print('+')

lim = 1000
if rawget(_G, "_soft") then lim = 100 end
for i=1,lim do
  doit('a = ')
  doit('a = 4+nil')
end


-- testing syntax limits
local syntaxdepth = if limitedstack then 200 else 500
local function testrep (init, rep)
  local s = "local a; "..init .. string.rep(rep, syntaxdepth)
  local a,b = loadstring(s)
  assert(not a) -- and string.find(b, "syntax levels"))
end
testrep("a=", "{")
testrep("a=", "(")
testrep("", "a(")
testrep("", "do ")
testrep("", "while a do ")
testrep("", "if a then else ")
testrep("", "function foo () ")
testrep("a=", "a..")
testrep("a=", "a^")


-- testing other limits
-- upvalues
local  s = "function foo ()\n  local "
for j = 1,70 do
  s = s.."a"..j..", "
end
s = s.."b\n"
for j = 1,70 do
  s = s.."function foo"..j.." ()\n a"..j.."=3\n"
end
local a,b = loadstring(s)
assert(not a)
-- assert(string.find(b, "line 3"))

-- local variables
s = "\nfunction foo ()\n  local "
for j = 1,300 do
  s = s.."a"..j..", " 
end
s = s.."b\n"
local a,b = loadstring(s)
assert(not a)
--assert(string.find(b, "line 2"))

-- The xpcall is intentionally going to cause an exception
-- followed by a forced exception in the error handler.
-- If the secondary handler isn't trapped, it will cause
-- the unit test to fail. If the xpcall captures the
-- second fault, it's a success.

a, b = xpcall(
		function() 
			return game[{}]
		end, 
		function() 
			return game.CoreGui.Name
		end)
assert(not a)
print(b)

coroutine.wrap(function()
  assert(not pcall(debug.getinfo, coroutine.running(), 0, ">"))
end)()

-- loadstring chunk truncation
local a,b = loadstring("nope", "@short")
assert(not a and b:match('[^ ]+') == "short:1:")

local a,b = loadstring("nope", "@" .. string.rep("thisisaverylongstringitssolongthatitwontfitintotheinternalbufferprovidedtovariousdebugfacilities", 10))
assert(not a and b:match('[^ ]+') == "...wontfitintotheinternalbufferprovidedtovariousdebugfacilitiesthisisaverylongstringitssolongthatitwontfitintotheinternalbufferprovidedtovariousdebugfacilitiesthisisaverylongstringitssolongthatitwontfitintotheinternalbufferprovidedtovariousdebugfacilities:1:")

local a,b = loadstring("nope", "=short")
assert(not a and b:match('[^ ]+') == "short:1:")

local a,b = loadstring("nope", "=" .. string.rep("thisisaverylongstringitssolongthatitwontfitintotheinternalbufferprovidedtovariousdebugfacilities", 10))
assert(not a and b:match('[^ ]+') == "thisisaverylongstringitssolongthatitwontfitintotheinternalbufferprovidedtovariousdebugfacilitiesthisisaverylongstringitssolongthatitwontfitintotheinternalbufferprovidedtovariousdebugfacilitiesthisisaverylongstringitssolongthatitwontfitintotheinternalbuffe:1:")

function ecall(fn, ...)
  local ok, err = pcall(fn, ...)
  assert(not ok)
  return err:sub((err:find(": ") or -1) + 2, #err)
end

-- arith errors
assert(ecall(function() return nil + 5 end) == "attempt to perform arithmetic (add) on nil and number")
assert(ecall(function() return "a" + "b" end) == "attempt to perform arithmetic (add) on string")
assert(ecall(function() return 1 > nil end) == "attempt to compare nil < number") -- note reversed order (by design)
assert(ecall(function() return "a" <= 5 end) == "attempt to compare string <= number")

-- table errors
assert(ecall(function() local t = {} t[nil] = 2 end) == "table index is nil")
assert(ecall(function() local t = {} t[0/0] = 2 end) == "table index is NaN")

assert(ecall(function() local t = {} rawset(t, nil, 2) end) == "table index is nil")
assert(ecall(function() local t = {} rawset(t, 0/0, 2) end) == "table index is NaN")

assert(ecall(function() local t = {} t[nil] = nil end) == "table index is nil")
assert(ecall(function() local t = {} t[0/0] = nil end) == "table index is NaN")

assert(ecall(function() local t = {} rawset(t, nil, nil) end) == "table index is nil")
assert(ecall(function() local t = {} rawset(t, 0/0, nil) end) == "table index is NaN")

-- for loop type errors
assert(ecall(function() for i='a',2 do end end) == "invalid 'for' initial value (number expected, got string)")
assert(ecall(function() for i=1,'a' do end end) == "invalid 'for' limit (number expected, got string)")
assert(ecall(function() for i=1,2,'a' do end end) == "invalid 'for' step (number expected, got string)")

-- method call errors
assert(ecall(function() ({}):foo() end) == "attempt to call missing method 'foo' of table")
assert(ecall(function() (""):foo() end) == "attempt to call missing method 'foo' of string")
assert(ecall(function() (42):foo() end) == "attempt to index number with 'foo'")
assert(ecall(function() ({foo=42}):foo() end) == "attempt to call a number value")
assert(ecall(function() local ud = newproxy(true) getmetatable(ud).__index = {} ud:foo() end) == "attempt to call missing method 'foo' of userdata")
assert(ecall(function() local ud = newproxy(true) getmetatable(ud).__index = function() end ud:foo() end) == "attempt to call missing method 'foo' of userdata")
assert(ecall(function() local ud = newproxy(true) getmetatable(ud).__index = function() error("nope") end ud:foo() end) == "nope")

return('OK')

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print('testing metatables')

local unpack = table.unpack

assert(getmetatable{} == nil)
assert(getmetatable(4) == nil)
assert(getmetatable(nil) == nil)
a={}; setmetatable(a, {__metatable = "xuxu",
                    __tostring=function(x) return x.name end})
assert(getmetatable(a) == "xuxu")
ud=newproxy(true); getmetatable(ud).__metatable = "xuxu"
assert(getmetatable(ud) == "xuxu")

assert(pcall(getmetatable) == false)
assert(pcall(function() return getmetatable() end) == false)
assert(select(2, pcall(getmetatable, {})) == nil)
assert(select(2, pcall(getmetatable, ud)) == "xuxu")

local res,err = pcall(tostring, a)
assert(not res and err == "'__tostring' must return a string")
-- cannot change a protected metatable
assert(pcall(setmetatable, a, {}) == false)
a.name = "gororoba"
assert(tostring(a) == "gororoba")

local a, t = {10,20,30; x="10", y="20"}, {}
assert(setmetatable(a,t) == a)
assert(getmetatable(a) == t)
assert(setmetatable(a,nil) == a)
assert(getmetatable(a) == nil)
assert(setmetatable(a,t) == a)


function f (t, i, e)
  assert(not e)
  local p = rawget(t, "parent")
  return (p and p[i]+3), "dummy return"
end

t.__index = f

a.parent = {z=25, x=12, [4] = 24}
assert(a[1] == 10 and a.z == 28 and a[4] == 27 and a.x == "10")

collectgarbage()

a = setmetatable({}, t)
function f(t, i, v) rawset(t, i, v-3) end
t.__newindex = f
a[1] = 30; a.x = "101"; a[5] = 200
assert(a[1] == 27 and a.x == 98 and a[5] == 197)


local c = {}
a = setmetatable({}, t)
t.__newindex = c
a[1] = 10; a[2] = 20; a[3] = 90
assert(c[1] == 10 and c[2] == 20 and c[3] == 90)


do
  local a;
  a = setmetatable({}, {__index = setmetatable({},
                     {__index = setmetatable({},
                     {__index = function (_,n) return a[n-3]+4, "lixo" end})})})
  a[0] = 20
  for i=0,10 do
    assert(a[i*3] == 20 + i*4)
  end
end


do  -- newindex
  local foi
  local a = {}
  for i=1,10 do a[i] = 0; a['a'..i] = 0; end
  setmetatable(a, {__newindex = function (t,k,v) foi=true; rawset(t,k,v) end})
  foi = false; a[1]=0; assert(not foi)
  foi = false; a['a1']=0; assert(not foi)
  foi = false; a['a11']=0; assert(foi)
  foi = false; a[11]=0; assert(foi)
  foi = false; a[1]=nil; assert(not foi)
  foi = false; a[1]=nil; assert(foi)
end


function f (t, ...) return t, {...} end
t.__call = f

do
  local x,y = a(unpack{'a', 1})
  assert(x==a and y[1]=='a' and y[2]==1 and y[3]==nil)
  x,y = a()
  assert(x==a and y[1]==nil)
end


local b = setmetatable({}, t)
setmetatable(b,t)

function f(op)
  return function (...) cap = {[0] = op, ...} ; return (...) end
end
t.__add = f("add")
t.__sub = f("sub")
t.__mul = f("mul")
t.__div = f("div")
t.__idiv = f("idiv")
t.__mod = f("mod")
t.__unm = f("unm")
t.__pow = f("pow")

assert(b+5 == b)
assert(cap[0] == "add" and cap[1] == b and cap[2] == 5 and cap[3]==nil)
assert(b+'5' == b)
assert(cap[0] == "add" and cap[1] == b and cap[2] == '5' and cap[3]==nil)
assert(5+b == 5)
assert(cap[0] == "add" and cap[1] == 5 and cap[2] == b and cap[3]==nil)
assert('5'+b == '5')
assert(cap[0] == "add" and cap[1] == '5' and cap[2] == b and cap[3]==nil)
b=b-3; assert(getmetatable(b) == t)
assert(5-a == 5)
assert(cap[0] == "sub" and cap[1] == 5 and cap[2] == a and cap[3]==nil)
assert('5'-a == '5')
assert(cap[0] == "sub" and cap[1] == '5' and cap[2] == a and cap[3]==nil)
assert(a*a == a)
assert(cap[0] == "mul" and cap[1] == a and cap[2] == a and cap[3]==nil)
assert(a/0 == a)
assert(cap[0] == "div" and cap[1] == a and cap[2] == 0 and cap[3]==nil)
assert(a//0 == a)
assert(cap[0] == "idiv" and cap[1] == a and cap[2] == 0 and cap[3]==nil)
assert(a%2 == a)
assert(cap[0] == "mod" and cap[1] == a and cap[2] == 2 and cap[3]==nil)
assert(-a == a)
assert(cap[0] == "unm" and cap[1] == a)
assert(a^4 == a)
assert(cap[0] == "pow" and cap[1] == a and cap[2] == 4 and cap[3]==nil)
assert(a^'4' == a)
assert(cap[0] == "pow" and cap[1] == a and cap[2] == '4' and cap[3]==nil)
assert(4^a == 4)
assert(cap[0] == "pow" and cap[1] == 4 and cap[2] == a and cap[3]==nil)
assert('4'^a == '4')
assert(cap[0] == "pow" and cap[1] == '4' and cap[2] == a and cap[3]==nil)


t = {}
t.__lt = function (a,b,c)
  collectgarbage()
  assert(c == nil)
  if type(a) == 'table' then a = a.x end
  if type(b) == 'table' then b = b.x end
 return a<b, "dummy"
end

function Op(x) return setmetatable({x=x}, t) end

local function test ()
  assert(not(Op(1)<Op(1)) and (Op(1)<Op(2)) and not(Op(2)<Op(1)))
  assert(not(Op('a')<Op('a')) and (Op('a')<Op('b')) and not(Op('b')<Op('a')))
  assert((Op(1)<=Op(1)) and (Op(1)<=Op(2)) and not(Op(2)<=Op(1)))
  assert((Op('a')<=Op('a')) and (Op('a')<=Op('b')) and not(Op('b')<=Op('a')))
  assert(not(Op(1)>Op(1)) and not(Op(1)>Op(2)) and (Op(2)>Op(1)))
  assert(not(Op('a')>Op('a')) and not(Op('a')>Op('b')) and (Op('b')>Op('a')))
  assert((Op(1)>=Op(1)) and not(Op(1)>=Op(2)) and (Op(2)>=Op(1)))
  assert((Op('a')>=Op('a')) and not(Op('a')>=Op('b')) and (Op('b')>=Op('a')))
end

test()

t.__le = function (a,b,c)
  assert(c == nil)
  if type(a) == 'table' then a = a.x end
  if type(b) == 'table' then b = b.x end
 return a<=b, "dummy"
end

test()  -- retest comparisons, now using both `lt' and `le'


-- test `partial order'

local function Set(x)
  local y = {}
  for _,k in pairs(x) do y[k] = 1 end
  return setmetatable(y, t)
end

t.__lt = function (a,b)
  for k in pairs(a) do
    if not b[k] then return false end
    b[k] = nil
  end
  return next(b) ~= nil
end

t.__le = nil

assert(Set{1,2,3} < Set{1,2,3,4})
assert(not(Set{1,2,3,4} < Set{1,2,3,4}))
assert((Set{1,2,3,4} <= Set{1,2,3,4}))
assert((Set{1,2,3,4} >= Set{1,2,3,4}))
assert((Set{1,3} <= Set{3,5}))   -- wrong!! model needs a `le' method ;-)

t.__le = function (a,b)
  for k in pairs(a) do
    if not b[k] then return false end
  end
  return true
end

assert(not (Set{1,3} <= Set{3,5}))   -- now its OK!
assert(not(Set{1,3} <= Set{3,5}))
assert(not(Set{1,3} >= Set{3,5}))

t.__eq = function (a,b)
  for k in pairs(a) do
    if not b[k] then return false end
    b[k] = nil
  end
  return next(b) == nil
end

local s = Set{1,3,5}
assert(s == Set{3,5,1})
assert(not rawequal(s, Set{3,5,1}))
assert(rawequal(s, s))
assert(Set{1,3,5,1} == Set{3,5,1})
assert(Set{1,3,5} ~= Set{3,5,1,6})
t[Set{1,3,5}] = 1
assert(t[Set{1,3,5}] == nil)   -- `__eq' is not valid for table accesses


t.__concat = function (a,b,c)
  assert(c == nil)
  if type(a) == 'table' then a = a.val end
  if type(b) == 'table' then b = b.val end
  if A then return a..b
  else
    return setmetatable({val=a..b}, t)
  end
end

c = {val="c"}; setmetatable(c, t)
d = {val="d"}; setmetatable(d, t)

A = true
assert(c..d == 'cd')
assert(0 .."a".."b"..c..d.."e".."f"..(5+3).."g" == "0abcdef8g")

A = false
x = c..d
assert(getmetatable(x) == t and x.val == 'cd')
x = 0 .."a".."b"..c..d.."e".."f".."g"
assert(x.val == "0abcdefg")


-- test comparison compatibilities
local t1, t2, c, d
t1 = {};  c = {}; setmetatable(c, t1)
d = {}
t1.__eq = function () return true end
t1.__lt = function () return true end
assert(c ~= d and not pcall(function () return c < d end))
setmetatable(d, t1)
assert(c == d and c < d and not(d <= c))
t2 = {}
t2.__eq = t1.__eq
t2.__lt = t1.__lt
setmetatable(d, t2)
assert(c == d and c < d and not(d <= c))



-- test for several levels of calls
local i
local tt = {
  __call = function (t, ...)
    i = i+1
    if t.f then return t.f(...)
    else return {...}
    end
  end
}

local a = setmetatable({}, tt)
local b = setmetatable({f=a}, tt)
local c = setmetatable({f=b}, tt)

i = 0
x = c(3,4,5)
assert(i == 3 and x[1] == 3 and x[3] == 5)


print'+'

-- testing proxies
assert(getmetatable(newproxy()) == nil)
assert(getmetatable(newproxy(false)) == nil)
assert(getmetatable(newproxy(nil)) == nil)

local u = newproxy(true)

getmetatable(u).__newindex = function (u,k,v)
  getmetatable(u)[k] = v
end

getmetatable(u).__index = function (u,k)
  return getmetatable(u)[k]
end

for i=1,10 do u[i] = i end
for i=1,10 do assert(u[i] == i) end

-- local k = newproxy(u)
-- assert(getmetatable(k) == getmetatable(u))


a = {}
rawset(a, "x", 1, 2, 3)
assert(a.x == 1 and rawget(a, "x", 3) == 1)

print '+'

--[[
-- testing metatables for basic types
mt = {}
debug.setmetatable(10, mt)
assert(getmetatable(-2) == mt)
mt.__index = function (a,b) return a+b end
assert((10)[3] == 13)
assert((10)["3"] == 13)
debug.setmetatable(23, nil)
assert(getmetatable(-2) == nil)

debug.setmetatable(true, mt)
assert(getmetatable(false) == mt)
mt.__index = function (a,b) return a or b end
assert((true)[false] == true)
assert((false)[false] == false)
debug.setmetatable(false, nil)
assert(getmetatable(true) == nil)

debug.setmetatable(nil, mt)
assert(getmetatable(nil) == mt)
mt.__add = function (a,b) return (a or 0) + (b or 0) end
assert(10 + nil == 10)
assert(nil + 23 == 23)
assert(nil + nil == 0)
debug.setmetatable(nil, nil)
assert(getmetatable(nil) == nil)

debug.setmetatable(nil, {})
]]--

do
  -- == must not do ref equality for tables and userdata in presence of __eq
  local t = {}
  local u = newproxy(true)

  -- print() returns nil which is converted to false
  setmetatable(t, { __eq = print })
  getmetatable(u).__eq = print

  assert(t ~= t)
  assert(u ~= u)
end

do
  -- verify that internal mt flags are set correctly after two table assignments
  local mt = {
    {}, -- mixed metatable
    __index = {X = true},
  }
  local t = setmetatable({}, mt)
  assert(t.X) -- fails if table flags are set incorrectly
end

do
  -- verify __len behavior & error handling
  local t = {1}

  setmetatable(t, {})
  assert(#t == 1)

  setmetatable(t, { __len = rawlen })
  assert(#t == 1)

  setmetatable(t, { __len = function() return 42 end })
  assert(#t == 42)

  setmetatable(t, { __len = 42 })
  local ok, err = pcall(function() return #t end)
  assert(not ok and err:match("attempt to call a number value"))

  setmetatable(t, { __len = function() end })
  local ok, err = pcall(function() return #t end)
  assert(not ok and err:match("'__len' must return a number"))

  setmetatable(t, { __len = error })
  local ok, err = pcall(function() return #t end)
  assert(not ok and err == t)
end

-- verify rawlen behavior
do
  local t = {1}
  setmetatable(t, { __len = 42 })

  assert(rawlen(t) == 1)
  assert(rawlen("foo") == 3)

  local ok, err = pcall(function() return rawlen(42) end)
  assert(not ok and err:match("table or string expected"))
end

-- verify that NaN/nil keys are passed to __newindex even though table assignment with them anywhere in the chain fails
do
  assert(pcall(function() local t = {} t[nil] = 5 end) == false)
  assert(pcall(function() local t = {} setmetatable(t, { __newindex = {} }) t[nil] = 5 end) == false)
  assert(pcall(function() local t = {} setmetatable(t, { __newindex = function() end }) t[nil] = 5 end) == true)

  assert(pcall(function() local t = {} t[0/0] = 5 end) == false)
  assert(pcall(function() local t = {} setmetatable(t, { __newindex = {} }) t[0/0] = 5 end) == false)
  assert(pcall(function() local t = {} setmetatable(t, { __newindex = function() end }) t[0/0] = 5 end) == true)
end

-- verify that __newindex gets called for frozen tables but only if the assignment is to a key absent from the table
do
  local ni = {}
  local t = table.create(2)

  t[1] = 42
  -- t[2] is semantically absent with storage allocated for it

  t.a = 1
  t.b = 2
  t.b = nil -- this sets 'b' value to nil but leaves key as is to exercise more internal paths -- no observable behavior change expected between b and other absent keys

  setmetatable(t, { __newindex = function(_, k, v)
    assert(v == 42)
    table.insert(ni, k)
  end })
  table.freeze(t)

  -- "redundant" combinations are there to test all three of SETTABLEN/SETTABLEKS/SETTABLE
  assert(pcall(function() t.a = 42 end) == false)
  assert(pcall(function() t[1] = 42 end) == false)
  assert(pcall(function() local key key = "a" t[key] = 42 end) == false)
  assert(pcall(function() local key key = 1 t[key] = 42 end) == false)

  -- now repeat the same for keys absent from the table: b (semantically absent), c (physically absent), 2 (semantically absent), 3 (physically absent)
  assert(pcall(function() t.b = 42 end) == true)
  assert(pcall(function() t.c = 42 end) == true)
  assert(pcall(function() local key key = "b" t[key] = 42 end) == true)
  assert(pcall(function() local key key = "c" t[key] = 42 end) == true)
  assert(pcall(function() t[2] = 42 end) == true)
  assert(pcall(function() t[3] = 42 end) == true)
  assert(pcall(function() local key key = 2 t[key] = 42 end) == true)
  assert(pcall(function() local key key = 3 t[key] = 42 end) == true)

  -- validate the assignment sequence
  local ei = { "b", "c", "b", "c", 2, 3, 2, 3 }
  assert(#ni == #ei)
  for k,v in ni do
    assert(ei[k] == v)
  end
end

function testfenv()
  X = 20; B = 30

  local _G = getfenv()
  setfenv(1, setmetatable({}, {__index=_G}))

  X = X+10
  assert(X == 30 and _G.X == 20)
  B = false
  assert(B == false)
  B = nil
  assert(B == 30)

  assert(_G.X == 20)
  assert(_G == getfenv(0))

  assert(pcall(getfenv, 10) == false)
  assert(pcall(setfenv, setfenv, {}) == false)
end

testfenv() -- DONT MOVE THIS LINE

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print('testing lua_exception')

-- Verify that no exception is generated
function empty_function()
end

function pass_number_to_error()
    -- Verify the error value of 42 is part of the exception's string.
    error(42)
end

function pass_string_to_error()
    -- Verify the error value of "string argument" is part of the exception's string.
    error("string argument")
end

function pass_table_to_error()
    -- Pass a table to `error`. A table is used since it is won't be
    -- convertable to a string using `lua_tostring`.
    error({field="value"})
end

function infinite_recursion_error()
    -- Generate a stack overflow error
    infinite_recursion_error()
end

function large_allocation_error()
    -- Create a table that will require more memory than the test's memory
    -- allocator will allow.
    table.create(1000000)
end

return('OK')

end
local function _f(...)
-- Tests to ensure explicit type instantiations don't change runtime behavior
local function identity<T>(x: T): T
    return x
end

assert(identity<<number>>(1) == 1)

local function multipleReturns<T>(x: T): (T, T)
    return x, x
end

local a, b = multipleReturns<<number>>(1)
assert(a == 1 and b == 1)

local function typePacks<T...>(...: T...): T...
    return ...
end

local a, b = typePacks<<(string, number)>>(1, "a")
assert(a == 1 and b == "a")

local t = {}
function t:method<T>(x: T): T
    assert(self == t)
    return x
end

assert(t:method(1) == 1)

function t:methodTypePacks<T...>(...: T...): T...
    assert(self == t)
    return ...
end

local a, b = t:methodTypePacks<<(string, number)>>(1, "a")
assert(a == 1 and b == "a")

return "OK"

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print('testing garbage collection')

collectgarbage()

_G["while"] = 234

limit = 5000



contCreate = 0

print('tables')
while contCreate <= limit do
  local a = {}; a = nil
  contCreate = contCreate+1
end

a = "a"

contCreate = 0
print('strings')
while contCreate <= limit do
  a = contCreate .. "b";
  a = string.gsub(a, '(%d%d*)', string.upper)
  a = "a"
  contCreate = contCreate+1
end


contCreate = 0

a = {}

print('functions')
function a:test ()
  while contCreate <= limit do
    loadstring(string.format("function temp(a) return 'a%d' end", contCreate))()
    assert(temp() == string.format('a%d', contCreate))
    contCreate = contCreate+1
  end
end

a:test()

-- collection of functions without locals, globals, etc.
do local f = function () end end


print('long strings')
x = "01234567890123456789012345678901234567890123456789012345678901234567890123456789"
assert(string.len(x)==80)
s = ''
n = 0
k = 300
while n < k do s = s..x; n=n+1; j=tostring(n)  end
assert(string.len(s) == k*80)
s = string.sub(s, 1, 20000)
s, i = string.gsub(s, '(%d%d%d%d)', math.sin)
assert(i==20000/4)
s = nil
x = nil

assert(_G["while"] == 234)


local bytes = gcinfo()
while 1 do
  local nbytes = gcinfo()
  if nbytes < bytes then break end   -- run until gc
  bytes = nbytes
  a = {}
end


local function dosteps (siz)
  collectgarbage()
  collectgarbage("stop")
  local a = {}
  local b = nil
  for i=1,100 do
    a[i] = {{}}
    b = {}
  end
  assert(b)
  b = nil
  local x = gcinfo()
  local i = 0
  repeat
    i = i+1
  until collectgarbage("step", siz)
  assert(gcinfo() < x)
  return i
end

assert(dosteps(0) > 10)
assert(dosteps(6) < dosteps(2))
assert(dosteps(10000) == 1)
-- assert(collectgarbage("step", 1000000) == true)
-- assert(collectgarbage("step", 1000000))


do
  local x = gcinfo()
  collectgarbage()
  collectgarbage("stop")
  local a = nil
  repeat
    a = {}
  until gcinfo() > 1000
  assert(a)
  a = nil
  collectgarbage("restart")
  repeat
    a = {}
  until gcinfo() < 1000
  assert(a)
  a = nil
end

lim = 15
a = {}
-- fill a with `collectable' indices
for i=1,lim do a[{}] = i end
b = {}
for k,v in pairs(a) do b[k]=v end
-- remove all indices and collect them
for n in pairs(b) do
  a[n] = nil
  assert(type(n) == 'table' and next(n) == nil)
  collectgarbage()
end
b = nil
collectgarbage()
for n in pairs(a) do error("cannot be here") end
for i=1,lim do a[i] = i end
for i=1,lim do assert(a[i] == i) end


print('weak tables')
a = {}; setmetatable(a, {__mode = 'k'});
-- fill a with some `collectable' indices
for i=1,lim do a[{}] = i end
-- and some non-collectable ones
for i=1,lim do local t={}; a[t]=t end
for i=1,lim do a[i] = i end
for i=1,lim do local s=string.rep('@', i); a[s] = s..'#' end
collectgarbage()
local i = 0
for k,v in pairs(a) do assert(k==v or k..'#'==v); i=i+1 end
assert(i == 3*lim)

a = {}; setmetatable(a, {__mode = 'v'});
a[1] = string.rep('b', 21)
collectgarbage()
assert(a[1])   -- strings are *values*
a[1] = nil
-- fill a with some `collectable' values (in both parts of the table)
for i=1,lim do a[i] = {} end
for i=1,lim do a[i..'x'] = {} end
-- and some non-collectable ones
for i=1,lim do local t={}; a[t]=t end
for i=1,lim do a[i+lim]=i..'x' end
collectgarbage()
local i = 0
for k,v in pairs(a) do assert(k==v or k-lim..'x' == v); i=i+1 end
assert(i == 2*lim)

a = {}; setmetatable(a, {__mode = 'vk'});
local x, y, z = {}, {}, {}
-- keep only some items
a[1], a[2], a[3] = x, y, z
a[string.rep('$', 11)] = string.rep('$', 11)
-- fill a with some `collectable' values
function filltables()
    for i=4,lim do a[i] = {} end
    for i=1,lim do a[{}] = i end
    for i=1,lim do local t={}; a[t]=t; end
end
filltables()
collectgarbage()
assert(next(a) ~= nil)
local i = 0
for k,v in pairs(a) do
  assert((k == 1 and v == x) or
         (k == 2 and v == y) or
         (k == 3 and v == z) or k==v);
  i = i+1
end
assert(i == 4)
x,y,z=nil
collectgarbage()
assert(next(a) == string.rep('$', 11))

-- shrinking tables reduce their capacity; confirming the shrinking is difficult but we can at least test the surface level behavior
a = {}; setmetatable(a, {__mode = 'ks'})
for i=1,lim do a[{}] = i end
collectgarbage()
assert(next(a) == nil)

-- shrinking a table should be robust against an OOM
do
    local count = 100000
    local extra = 1000
    a = {}
    setmetatable(a, {__mode = 'ks'})

    -- items to be collected
    for i = 1,count do a[{}] = i end

    -- items that will still be reachable
    for i = 1,extra do a[tostring(i)] = {} end

    setblockallocations(true)
    collectgarbage()
    setblockallocations(false)

    for k,v in a do assert(type(k) == "string") end
end

-- shrinking strings should be robust against an OOM
do
    local count = 100000
    a = {}

    for i = 1,count do a[tostring(count)] = i end
    table.clear(a);

    setblockallocations(true)
    collectgarbage()
    setblockallocations(false)
end

-- shrinking thread stacks should be robust against an OOM
do
    function recurse(n, ...) return n <= 1 and (1 + #{...}) or recurse(n-1, table.unpack(table.create(4000, 1))) + 1 end
    recurse(100)

    setblockallocations(true)
    collectgarbage()
    setblockallocations(false)
end

-- explicit GC does not have effect during bytecode load
do
  collectgarbage("restart")

  for i = 1,3 do
    local called = false
    gcimport = setmetatable({}, {__index = function(t, k)
      if i == 2 then collectgarbage("restart") end
      if i == 3 then
          for k = 1,10000 do coroutine.create(function() end) end
      else
          collectgarbage("collect")
      end

      called = true
      return k
    end})

    local f = loadstring("local s = 'some' .. tostring(1); return gcimport.value, s")
    assert(called)

    local a, b = f()
    assert(a == "value" and b == "some1")
    gcimport = nil
  end
end

-- testing userdata
collectgarbage("stop")   -- stop collection
local u = newproxy(true)
local s = 0
local a = {[u] = 0}; setmetatable(a, {__mode = 'vk'})
for i=1,10 do a[newproxy(true)] = i end
-- for k in pairs(a) do assert(getmetatable(k) == getmetatable(u)) end
local a1 = {}; for k,v in pairs(a) do a1[k] = v end
for k,v in pairs(a1) do a[v] = k end
for i=1,10 do assert(a[i]) end
getmetatable(u).a = a1
getmetatable(u).u = u
do
  getmetatable(u).__gc = function (o)
    assert(false) -- __gc is not called in Luau
  end
end
a1, u = nil
assert(next(a) ~= nil)
collectgarbage()
collectgarbage()
assert(next(a) == nil)  -- finalized keys are removed in two cycles

-- __gc x weak tables
local u = newproxy(true)
setmetatable(getmetatable(u), {__mode = "v"})
getmetatable(u).__gc = function (o) os.exit(1) end  -- cannot happen
collectgarbage()

local u = newproxy(true)
local m = getmetatable(u)
m.x = {[{0}] = 1; [0] = {1}}; setmetatable(m.x, {__mode = "kv"});
m.__gc = function (o)
  assert(false) -- __gc is not called in Luau
end
u, m = nil
collectgarbage()

-- errors during collection
u = newproxy(true)
getmetatable(u).__gc = function () error "!!!" end
u = nil
-- assert(not pcall(collectgarbage))
collectgarbage()


if not rawget(_G, "_soft") then
  print("deep structures")
  local a = {}
  for i = 1,200000 do
    a = {next = a}
  end
  collectgarbage()
end

-- create many threads with self-references and open upvalues
do
  local thread_id = 0
  local threads = {}

  function fn(thread)
      local x = {}
      threads[thread_id] = function()
                               thread = x
                           end
      coroutine.yield()
  end

  while thread_id < 1000 do
      local thread = coroutine.create(fn)
      coroutine.resume(thread, thread)
      thread_id = thread_id + 1
  end

  collectgarbage()

  -- ensure that we no longer have a lot of reachable threads for subsequent tests
  threads = {}
end

-- create a userdata to be collected when state is closed
do
  local newproxy,assert,type,print,getmetatable =
        newproxy,assert,type,print,getmetatable
  local u = newproxy(true)
  local tt = getmetatable(u)
  ___Glob = {u}   -- avoid udata being collected before program end
  tt.__gc = function (o)
    assert(getmetatable(o) == tt)
    -- create new objects during GC
    local a = 'xuxu'..(10+3)..'joao', {}
    ___Glob = o  -- resurrect object!
    newproxy(o)  -- creates a new one with same metatable
    print(">>> closing state " .. "<<<\n")
  end
end

-- create several udata to raise errors when collected while closing state
do
  local u = newproxy(true)
  getmetatable(u).__gc = function (o) return o + 1 end
  table.insert(___Glob, u)  -- preserve udata until the end
  for i = 1,10 do table.insert(___Glob, newproxy(true)) end
end

-- create threads that die together with their unmarked upvalues
do
  local t = {}

  for i = 1,100 do
    local c = coroutine.wrap(function()
      local uv = {i + 1}
      local function f()
        return uv[1] * 10
      end
      coroutine.yield(uv[1])
      uv = {i + 2}
      coroutine.yield(f())
    end)

    assert(c() == i + 1)
    table.insert(t, c)
  end

  for i = 1,100 do
    t[i] = nil
  end

  collectgarbage()
end

-- create a lot of threads with upvalues to force a case where full gc happens after we've marked some upvalues
do
  local t = {}
  for i = 1,100 do
    local c = coroutine.wrap(function()
      local uv = {i + 1}
      local function f()
        return uv[1] * 10
      end
      coroutine.yield(uv[1])
      uv = {i + 2}
      coroutine.yield(f())
    end)

    assert(c() == i + 1)
    table.insert(t, c)
  end

  t = {}

  collectgarbage()
end

return('OK')

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print("testing if-else expressions")

function True()
  return true
end

function False()
  return false
end

function EvalElseifChain(condition1, condition2, condition3)
  return if condition1 then 10 elseif condition2 then 20 elseif condition3 then 30 else 40
end

function EvalElse_IfChain(condition1, condition2, condition3)
  return if condition1 then 10 else if condition2 then 20 else if condition3 then 30 else 40
end

function CheckForConditionalEvaluation(condition)
    local counter = 0

    local function AddToCounter(count)
      counter += count
      return counter
    end

    local result = if condition then AddToCounter(7) else AddToCounter(17)
    if condition then
      assert(result == 7)
    else
      assert(result == 17)
    end
    -- ensure the counter value matches the result of the clause that was evaluated
    assert(counter == result)
end
  
-- Test expression using only constants
assert(if true then true else false)
assert(if false then false else true)
assert(if nil then false else true)
assert((7 + if true then 10 else 20) == 17)

-- Test expression using non-constant condition
assert(if True() then true else false)
assert(if False() then false else true)

-- Test evaluation of a "chain" of if/elseif/else in an expression
assert(EvalElseifChain(false, false, false) == 40)
assert(EvalElseifChain(false, false, true) == 30)
assert(EvalElseifChain(false, true, false) == 20)
assert(EvalElseifChain(false, true, true) == 20)
assert(EvalElseifChain(true, false, false) == 10)
assert(EvalElseifChain(true, false, true) == 10)
assert(EvalElseifChain(true, true, false) == 10)
assert(EvalElseifChain(true, true, true) == 10)

-- Test evaluation of a "chain" of if/"else if"/else in an expression
assert(EvalElse_IfChain(false, false, false) == 40)
assert(EvalElse_IfChain(false, false, true) == 30)
assert(EvalElse_IfChain(false, true, false) == 20)
assert(EvalElse_IfChain(false, true, true) == 20)
assert(EvalElse_IfChain(true, false, false) == 10)
assert(EvalElse_IfChain(true, false, true) == 10)
assert(EvalElse_IfChain(true, true, false) == 10)
assert(EvalElse_IfChain(true, true, true) == 10)

-- Test nesting of if-else expressions inside the condition of an if-else expression
assert((if (if True() then false else true) then 10 else 20) == 20)
assert((if if True() then false else true then 10 else 20) == 20)


-- Ensure that if/else expressions are conditionally evaluated
-- i.e. verify the evaluated expression doesn't evaluate the true and false expressions and
-- merely select the proper value.
CheckForConditionalEvaluation(true)
CheckForConditionalEvaluation(false)

return('OK')

end
local function _f(...)
-- tests for if-local syntax

-- basic truthy path
do
    if local x = 42 then
        assert(x == 42)
    else
        assert(false)
    end
end

-- falsy path (nil)
do
    local entered = false
    if local x = nil then
        entered = true
    end
    assert(not entered)
end

-- falsy path (false)
do
    local entered = false
    if local x = false then
        entered = true
    end
    assert(not entered)
end

-- else branch taken when falsy
do
    local result = "none"
    if local x = nil then
        result = "then"
    else
        result = "else"
    end
    assert(result == "else")
end

-- variable scoping: not visible after end
do
    local x = "outer"
    if local x = "inner" then
        assert(x == "inner")
    end
    assert(x == "outer")
end

-- variable scoping: not visible in else
do
    local x = "outer"
    if local x = nil then
        assert(false)
    else
        assert(x == "outer")
    end
end

-- elseif with independent bindings
do
    local result = ""
    if local x = nil then
        result = "first"
    elseif local y = "hello" then
        assert(y == "hello")
        result = "second"
    else
        result = "else"
    end
    assert(result == "second")
end

-- elseif falls through correctly
do
    local result = ""
    if local x = nil then
        result = "first"
    elseif local y = false then
        result = "second"
    else
        result = "else"
    end
    assert(result == "else")
end

-- if const basic
do
    if const x = 100 then
        assert(x == 100)
    end
end

-- truthy values: numbers, strings, tables
do
    if local x = 0 then
        assert(x == 0)
    else
        assert(false)
    end

    if local x = "" then
        assert(x == "")
    else
        assert(false)
    end

    local t = {}
    if local x = t then
        assert(x == t)
    else
        assert(false)
    end
end

-- function return value
do
    local function maybeGet(flag)
        if flag then
            return "found"
        end
        return nil
    end

    if local val = maybeGet(true) then
        assert(val == "found")
    end

    local entered = false
    if local val = maybeGet(false) then
        entered = true
    end
    assert(not entered)
end

-- nested if-local
do
    local function getUser()
        return { email = "test@example.com" }
    end

    if local user = getUser() then
        if local email = user.email then
            assert(email == "test@example.com")
        end
    end
end

-- shadowing outer variable
do
    local x = 10
    if local x = 20 then
        assert(x == 20)
    end
    assert(x == 10)
end

-- upvalue capture from then-block
do
    local captured
    if local x = "hello" then
        captured = function() return x end
    end
    assert(captured() == "hello")
end

-- pcall success: binds the success boolean (true), takes then-branch
do
    if local ok = pcall(function() end) then
        assert(ok == true)
    else
        assert(false)
    end
end

-- pcall failure: binds the success boolean (false), takes else-branch
do
    local result = "none"
    if local ok = pcall(function() error("boom") end) then
        result = "then"
    else
        result = "else"
    end
    assert(result == "else")
end

-- xpcall success: binds the success boolean (true)
do
    if local ok = xpcall(function() return 5 end, function() return "handled" end) then
        assert(ok == true)
    else
        assert(false)
    end
end

-- xpcall failure: handler runs, success boolean is false, takes else-branch
do
    local handlerRan = false
    local result = "none"
    if local ok = xpcall(function() error("boom") end, function() handlerRan = true return "handled" end) then
        result = "then"
    else
        result = "else"
    end
    assert(result == "else")
    assert(handlerRan)
end

-- multiple return values: the condition is a single-value binding, so only the first is kept
do
    local function multi()
        return 1, 2, 3
    end
    if local a = multi() then
        assert(a == 1)
    else
        assert(false)
    end
end

-- multiple return values whose first value is falsy: else-branch taken
do
    local function multiFalsy()
        return nil, "err"
    end
    local result = "none"
    if local a = multiFalsy() then
        result = "then"
    else
        result = "else"
    end
    assert(result == "else")
end

-- multireturn truncation is observable: a trailing truthy value must not keep the then-branch alive
do
    local function falseThenTrue()
        return false, true
    end
    local entered = false
    if local a = falseThenTrue() then
        entered = true
    end
    assert(not entered)
end

-- if const: falsy path takes else branch
do
    local result = "none"
    if const x = nil then
        result = "then"
    else
        result = "else"
    end
    assert(result == "else")
end

-- if const: variable scoped to then-block only
do
    local x = "outer"
    if const x = "inner" then
        assert(x == "inner")
    end
    assert(x == "outer")
end

-- elseif const with independent binding
do
    local result = ""
    if local x = nil then
        result = "first"
    elseif const y = "hey" then
        assert(y == "hey")
        result = "second"
    end
    assert(result == "second")
end

-- initializer is evaluated exactly once
do
    local calls = 0
    local function sideEffect()
        calls += 1
        return calls
    end
    if local x = sideEffect() then
        assert(x == 1)
    end
    assert(calls == 1)
end

-- initializer evaluated once even when falsy (else branch taken)
do
    local calls = 0
    local function sideEffectNil()
        calls += 1
        return nil
    end
    local entered = false
    if local x = sideEffectNil() then
        entered = true
    end
    assert(not entered)
    assert(calls == 1)
end

-- break out of a loop from an if-local then-block
do
    local seen = {}
    for i = 1, 5 do
        if local x = i then
            table.insert(seen, x)
            if x == 3 then
                break
            end
        end
    end
    assert(#seen == 3)
    assert(seen[3] == 3)
end

-- continue in a loop from an if-local then-block
do
    local sum = 0
    for i = 1, 5 do
        if local even = (i % 2 == 0) then
            continue
        end
        sum += i
    end
    assert(sum == 1 + 3 + 5)
end

-- nested if-local, inner binding shadows nothing and is independent
do
    local function getUser()
        return { token = { id = 42 } }
    end
    local found
    if local user = getUser() then
        if local token = user.token then
            found = token.id
        end
    end
    assert(found == 42)
end

-- each loop iteration gets a fresh binding captured independently
do
    local closures = {}
    for i = 1, 3 do
        if local x = i then
            closures[i] = function() return x end
        end
    end
    assert(closures[1]() == 1)
    assert(closures[2]() == 2)
    assert(closures[3]() == 3)
end

-- return from within the then-block
do
    local function f(v)
        if local x = v then
            return x
        end
        return "fallthrough"
    end
    assert(f(7) == 7)
    assert(f(nil) == "fallthrough")
end

-- if-local expression form

-- basic truthy path: binds x and yields the then-expression
do
    local y = if local x = 42 then x else 0
    assert(y == 42)
end

-- falsy path (nil): yields the else-expression
do
    local y = if local x = nil then x else "default"
    assert(y == "default")
end

-- falsy path (false): yields the else-expression
do
    local y = if local x = false then x else "default"
    assert(y == "default")
end

-- binding is usable in the then-expression
do
    local user = { name = "alice" }
    local name = if local u = user then u.name else "anonymous"
    assert(name == "alice")
end

-- elseif-local chain: each binding is scoped to its own then-expression
do
    local admins = { [1] = { title = "root" } }
    local guests = { [2] = { name = "bob" } }

    local label1 = if local a = admins[1] then a.title elseif local g = guests[2] then g.name else "unknown"
    assert(label1 == "root")

    local label2 = if local a = admins[99] then a.title elseif local g = guests[2] then g.name else "unknown"
    assert(label2 == "bob")

    local label3 = if local a = admins[99] then a.title elseif local g = guests[99] then g.name else "unknown"
    assert(label3 == "unknown")
end

-- if const expression
do
    local y = if const x = 100 then x else 0
    assert(y == 100)
end

-- initializer evaluated exactly once
do
    local calls = 0
    local function sideEffect()
        calls += 1
        return calls
    end
    local y = if local x = sideEffect() then x else -1
    assert(y == 1)
    assert(calls == 1)
end

-- initializer evaluated once even when falsy (else-expression yielded)
do
    local calls = 0
    local function sideEffectNil()
        calls += 1
        return nil
    end
    local y = if local x = sideEffectNil() then x else "else"
    assert(y == "else")
    assert(calls == 1)
end

-- nested if-local expression in the then-branch
do
    local outer = { inner = 7 }
    local y = if local o = outer then (if local i = o.inner then i else -1) else -2
    assert(y == 7)
end

-- multiple return values: only the first is bound and tested
do
    local function multi()
        return 5, 6, 7
    end
    local y = if local a = multi() then a else -1
    assert(y == 5)
end

-- multireturn whose first value is falsy: else-expression yielded
do
    local function multiFalsy()
        return nil, "err"
    end
    local y = if local a = multiFalsy() then a else "else"
    assert(y == "else")
end

-- multireturn truncation is observable: a trailing truthy value must not keep the then-branch alive
do
    local function falseThenTrue()
        return false, true
    end
    local y = if local a = falseThenTrue() then "then" else "else"
    assert(y == "else")
end

-- upvalue capture of the binding from within the then-expression
do
    local capture = if local x = "hello" then (function() return x end) else (function() return "none" end)
    assert(capture() == "hello")
end

-- binding is not in scope in the else-expression (uses outer x)
do
    local x = "outer"
    local y = if local x = nil then x else x
    assert(y == "outer")
end

-- constant-true condition still binds and yields the then-expression
do
    local y = if local x = 123 then x * 2 else 0
    assert(y == 246)
end

-- constant-false condition yields the else-expression
do
    local y = if local x = false then 1 else 2
    assert(y == 2)
end

-- each iteration captures a fresh binding
do
    local closures = {}
    for i = 1, 3 do
        closures[i] = if local x = i then (function() return x end) else (function() return 0 end)
    end
    assert(closures[1]() == 1)
    assert(closures[2]() == 2)
    assert(closures[3]() == 3)
end

-- backwards compatibility for context-sensitive const
do
    local const = 3
    if const then
        assert(const == 3)
    end

    assert(if const then const == 3 else false)
end

return "OK"

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print("testing integers")

local function noinline(x: integer): integer local s, r = pcall(function(y) return y end, x) return r end
local function noinlinenum(x: number): number local s, r = pcall(function(y) return y end, x) return r end

-- Integers have the 'integer' type
assert(type(123i)=="integer")

-- Integer constants
assert(123i == integer.add(100i,23i))
assert(0xf_fi == 255i)
assert(1_000i == 1000i)
assert(0xABABi == 43947i)
assert(0b1000_1000i == 136i)
assert(0xABCDEFi == 11259375i)
assert(0xfedcbai == 16702650i)
assert(-0x8000000000000000i == 0x8000000000000000i)
assert(-0xFFFFFFFFFFFFFFFFi == 1i)

-- Built-in equality operator
assert(76i==76i)
assert(76i~=32i)
assert(rawequal(76i, 76i))
assert(not rawequal(76i, 32i))
assert(not rawequal(76i, 76))

-- integer.create
assert(typeof(integer.create(4711)) == "integer")

assert(integer.create(4711) == 4711i)
assert(integer.create(-3) == -3i)
assert(integer.create(1e18) == 1000000000000000000i)
assert(integer.create(-1e18) == -1000000000000000000i)

assert(integer.create(noinlinenum(4711)) == 4711i)
assert(integer.create(noinlinenum(-3)) == -3i)
assert(integer.create(noinlinenum(1e18)) == 1000000000000000000i)
assert(integer.create(noinlinenum(-1e18)) == -1000000000000000000i)

-- isolate tests which take a VM exit in native code
function testCreateVmExit(x)
    local y = integer.create(x)
    return y
end

assert(testCreateVmExit(2.5) == nil)
assert(testCreateVmExit(1e30) == nil)
assert(testCreateVmExit(0/0) == nil)
assert(testCreateVmExit(math.huge) == nil)
assert(testCreateVmExit(-math.huge) == nil)
assert(testCreateVmExit(1.0000000005) == nil)
assert(testCreateVmExit(0.9999999995) == nil)

-- integer.fromstring
assert(integer.fromstring("30") == 30i)
assert(integer.fromstring("-4711") == -4711i)
assert(integer.fromstring("2.5") == nil)
assert(integer.fromstring("blah") == nil)
assert(integer.fromstring("  47  ") == 47i)
assert(integer.fromstring("+2") == 2i)
assert(integer.fromstring("-2") == -2i)
assert(integer.fromstring("0x123") == 291i)
assert(integer.fromstring("0X200") == 512i)
assert(integer.fromstring("0xFFFFFFFFFF") == 0xFFFFFFFFFFi)
assert(integer.fromstring("0x100000000") == 4294967296i)
assert(integer.fromstring("0x1000000000000") == 0x1000000000000i)
assert(integer.fromstring("0x20000000000001") == 0x20000000000001i)
assert(integer.fromstring("123", 4) == 27i)
assert(integer.fromstring("ZZZ", 36) == 46655i)
assert(not pcall(function() integer.fromstring("123", 1) end))
assert(not pcall(function() integer.fromstring("123", 37) end))
assert(not pcall(function() integer.fromstring("123", 0) end))

-- integer.fromstring with values beyond 32-bit range
assert(integer.fromstring("4294967296") == 4294967296i)
assert(integer.fromstring("1000000000000") == 1000000000000i)
assert(integer.fromstring("-8589934592") == -8589934592i)
assert(integer.fromstring("9223372036854775807") == 0x7FFFFFFFFFFFFFFFi)
assert(integer.fromstring("-9223372036854775808") == integer.sub(-0x7FFFFFFFFFFFFFFFi, 1i))
assert(integer.fromstring("FFFFFFFF", 16) == 4294967295i)
assert(integer.fromstring("100000000", 16) == 4294967296i)
assert(integer.fromstring("0x8000000000000000") == 0x8000000000000000i)
assert(integer.fromstring("0x7FFFFFFFFFFFFFFF") == 0x7FFFFFFFFFFFFFFFi)
assert(integer.fromstring("0xFFFFFFFFFFFFFFFF") == 0xFFFFFFFFFFFFFFFFi)
assert(integer.fromstring("-1", 2) == -1i)
assert(integer.fromstring("-11", 2) == -3i)
assert(integer.fromstring("-1", 10) == -1i)
assert(integer.fromstring("-11", 10) == -11i)
assert(integer.fromstring("-0x1", 10) == -1i)
assert(integer.fromstring("-0x11", 10) == -17i)
assert(integer.fromstring("-1", 16) == -1i)
assert(integer.fromstring("-11", 16) == -17i)
assert(integer.fromstring("8000000000000000", 16) == 0x8000000000000000i)
assert(integer.fromstring("7FFFFFFFFFFFFFFF", 16) == 0x7FFFFFFFFFFFFFFFi)
assert(integer.fromstring("FFFFFFFFFFFFFFFF", 16) == 0xFFFFFFFFFFFFFFFFi)

-- integer.neg
local x = integer.create(3411)
assert(integer.neg(x) == -3411i)
assert(integer.neg(integer.minsigned) == integer.minsigned)
assert(integer.neg(integer.maxsigned) == integer.add(integer.minsigned, 1i))

assert(integer.neg(noinline(3411i)) == -3411i)
assert(integer.neg(noinline(integer.minsigned)) == integer.minsigned)

-- integer.add
local x = integer.create(456)
local y = integer.create(123)
assert(integer.add(x, y) == 579i)
assert(integer.add(integer.maxsigned, 1i) == integer.minsigned)
assert(integer.add(integer.maxsigned, integer.maxsigned) == -2i)

assert(integer.add(noinline(456i), 123i) == 579i)
assert(integer.add(noinline(integer.maxsigned), 1i) == integer.minsigned)

-- integer.sub
local x = integer.create(999)
local y = integer.create(777)
assert(integer.sub(x, y) == 222i)
assert(integer.sub(integer.minsigned, 1i) == integer.maxsigned)
assert(integer.sub(integer.minsigned, integer.maxsigned) == 1i)

assert(integer.sub(noinline(999i), 777i) == 222i)
assert(integer.sub(noinline(integer.minsigned), 1i) == integer.maxsigned)

-- integer.mul
local x = integer.create(7)
local y = integer.create(9)
assert(integer.mul(x, y) == 63i)
assert(integer.mul(integer.maxsigned, 2i) == -2i)
assert(integer.mul(integer.minsigned, -1i) == integer.minsigned)

assert(integer.mul(noinline(7i), 9i) == 63i)
assert(integer.mul(noinline(integer.maxsigned), 2i) == -2i)

-- integer.div (truncated division)
assert(integer.div(32i, 8i) == 4i)
assert(integer.div(-7i, 3i) == -2i)

assert(integer.div(noinline(32i), 8i) == 4i)
assert(integer.div(noinline(-7i), 3i) == -2i)

local success,errmsg = pcall(function() integer.div(5i,0i) end)
assert(not success)
assert(string.find(errmsg,"division by zero"))
local success,errmsg = pcall(function() integer.div(integer.minsigned,-1i) end)
assert(not success)
assert(string.find(errmsg,"integer overflow"))

-- integer.idiv (floored signed division)
assert(integer.idiv(32i, 7i) == 4i)
assert(integer.idiv(-7i, 3i) == -3i)

assert(integer.idiv(noinline(32i), 7i) == 4i)
assert(integer.idiv(noinline(-7i), 3i) == -3i)

-- floored division must round toward -inf even when |a| < |b| (truncated quotient is 0)
assert(integer.idiv( -1i, 3i) == -1i)
assert(integer.idiv(  1i,-3i) == -1i)
assert(integer.idiv( -1i,-3i) ==  0i)
assert(integer.idiv(  1i, 3i) ==  0i)
assert(integer.idiv(noinline(-1i), 3i) == -1i)
assert(integer.idiv(noinline( 1i),-3i) == -1i)

-- consistency with mod: a == (a//b)*b + (a%b) for all sign combinations
for _, a in {-7i,-1i,1i,7i} do
    for _, b in {-3i,-2i,2i,3i} do
        assert(integer.add(integer.mul(integer.idiv(a,b), b), integer.mod(a,b)) == a)
    end
end

local success,errmsg = pcall(function() integer.idiv(5i,0i) end)
assert(not success)
assert(string.find(errmsg,"division by zero"))
local success,errmsg = pcall(function() integer.idiv(integer.minsigned,-1i) end)
assert(not success)
assert(string.find(errmsg,"integer overflow"))

-- integer.udiv (unsigned division)
assert(integer.udiv(32i, 7i) == 4i)

assert(integer.udiv(noinline(32i), 7i) == 4i)

local success,errmsg = pcall(function() integer.udiv(5i,0i) end)
assert(not success)
assert(string.find(errmsg,"division by zero"))

-- integer.urem (unsigned remainder)
assert(integer.urem(34i, 7i) == 6i)

assert(integer.urem(noinline(34i), 7i) == 6i)

local success,errmsg = pcall(function() integer.urem(5i,0i) end)
assert(not success)
assert(string.find(errmsg,"division by zero"))

-- integer.mod (floored modulus)
assert(integer.mod(7i, 3i) == 1i)
assert(integer.mod(-7i, 3i) == 2i)
assert(integer.mod(7i, -3i) == -2i)
assert(integer.mod(-7i, -3i) == -1i)

assert(integer.mod(noinline(7i), 3i) == 1i)
assert(integer.mod(noinline(-7i), 3i) == 2i)
assert(integer.mod(noinline(7i), -3i) == -2i)
assert(integer.mod(noinline(-7i), -3i) == -1i)

local success,errmsg = pcall(function() integer.mod(5i,0i) end)
assert(not success)
assert(string.find(errmsg,"division by zero"))
assert(integer.mod(integer.minsigned,-1i) == 0i)

-- integer.rem
assert(integer.rem(35i, 8i) == 3i)
assert(integer.rem(-7i, 3i) == -1i)

assert(integer.rem(noinline(35i), 8i) == 3i)
assert(integer.rem(noinline(-7i), 3i) == -1i)

local success,errmsg = pcall(function() integer.rem(5i,0i) end)
assert(not success)
assert(string.find(errmsg,"division by zero"))
assert(integer.rem(integer.minsigned,-1i) == 0i)

-- integer.min and integer.max
local x = integer.create(99)
local y = integer.create(5)
assert(integer.min(x, y) == 5i)
assert(integer.min(y, x) == 5i)
assert(integer.max(x, y) == 99i)
assert(integer.max(y, x) == 99i)
assert(integer.min(17i, 12i, 48i, 13i, -2i) == -2i)
assert(integer.max(17i, 12i, 48i, 13i, 94i) == 94i)

assert(integer.min(noinline(99i), 5i) == 5i)
assert(integer.max(noinline(99i), 5i) == 99i)
assert(integer.min(noinline(17i), 12i, 48i, 13i, -2i) == -2i)
assert(integer.max(noinline(17i), 12i, 48i, 13i, 94i) == 94i)

-- integer.clamp
local mi = integer.create(6)
local mx = integer.create(18)
local a1 = integer.create(3)
local a2 = integer.create(11)
local a3 = integer.create(47)
assert(integer.clamp(a1, mi, mx) == 6i)
assert(integer.clamp(a2, mi, mx) == 11i)
assert(integer.clamp(a3, mi, mx) == 18i)

assert(integer.clamp(noinline(3i), 6i, 18i) == 6i)
assert(integer.clamp(noinline(11i), 6i, 18i) == 11i)
assert(integer.clamp(noinline(47i), 6i, 18i) == 18i)

local success,errmsg = pcall(function() integer.clamp(10i, 20i, 5i) end)
assert(not success)
assert(string.find(errmsg, "max must be greater than or equal to min"))

-- Bitwise operations
assert(integer.band(14i, 7i) == 6i)
assert(integer.bor(48i, 24i) == 56i)
assert(integer.bnot(10000i) == -10001i)
assert(integer.bxor(7i, 10i) == 13i)
assert(integer.band(65535i, 255i, 192i) == 192i)
assert(integer.bor(1i, 2i, 4i, 8i, 13i) == 15i)
assert(integer.bxor(255i, 252i, 1i, 12i) == 14i)
assert(integer.btest(65535i, 255i, 192i))
assert(integer.band() == -1i)
assert(integer.bor() == 0i)
assert(integer.bxor() == 0i)
assert(integer.btest() == true)
assert(integer.band(42i) == 42i)
assert(integer.bor(42i) == 42i)
assert(integer.bxor(42i) == 42i)
assert(integer.btest(42i) == true)
assert(integer.btest(0i) == false)

assert(integer.band(noinline(14i), 7i) == 6i)
assert(integer.bor(noinline(48i), 24i) == 56i)
assert(integer.bnot(noinline(10000i)) == -10001i)
assert(integer.bxor(noinline(7i), 10i) == 13i)
assert(integer.band(noinline(65535i), 255i, 192i) == 192i)
assert(integer.bor(noinline(1i), 2i, 4i, 8i, 13i) == 15i)
assert(integer.bxor(noinline(255i), 252i, 1i, 12i) == 14i)
assert(integer.btest(noinline(65535i), 255i, 192i))
assert(integer.btest(noinline(42i)) == true)
assert(integer.btest(noinline(0i)) == false)

-- Comparisons
assert(integer.lt(3i,4i))
assert(not integer.lt(4i,4i))
assert(not integer.lt(5i,4i))
assert(integer.le(3i,4i))
assert(integer.le(4i,4i))
assert(not integer.le(5i,4i))
assert(integer.ult(5i,-3i))
assert(not integer.ult(-5i,6i))
assert(integer.ule(5i,-3i))
assert(integer.ule(-3i,-3i))
assert(integer.gt(4i,3i))
assert(not integer.gt(4i,4i))
assert(not integer.gt(4i,5i))
assert(integer.ge(4i,3i))
assert(integer.ge(4i,4i))
assert(not integer.ge(4i,5i))
assert(integer.ugt(-3i,5i))
assert(not integer.ugt(6i,-5i))
assert(integer.uge(-3i,5i))
assert(integer.uge(-3i,-3i))

assert(integer.lt(noinline(3i), 4i))
assert(not integer.lt(noinline(4i), 4i))
assert(not integer.lt(noinline(5i), 4i))
assert(integer.le(noinline(3i), 4i))
assert(integer.le(noinline(4i), 4i))
assert(not integer.le(noinline(5i), 4i))
assert(integer.ult(noinline(5i), -3i))
assert(not integer.ult(noinline(-5i), 6i))
assert(integer.ule(noinline(5i), -3i))
assert(integer.ule(noinline(-3i), -3i))
assert(integer.gt(noinline(4i), 3i))
assert(not integer.gt(noinline(4i), 4i))
assert(not integer.gt(noinline(4i), 5i))
assert(integer.ge(noinline(4i), 3i))
assert(integer.ge(noinline(4i), 4i))
assert(not integer.ge(noinline(4i), 5i))
assert(integer.ugt(noinline(-3i), 5i))
assert(not integer.ugt(noinline(6i), -5i))
assert(integer.uge(noinline(-3i), 5i))
assert(integer.uge(noinline(-3i), -3i))

-- Shifts
assert(integer.lshift(1i, 8i) == 256i)
assert(integer.lshift(256i, -7i) == 2i)
assert(integer.lshift(1i, 64i) == 0i)
assert(integer.lshift(256i, -64i) == 0i)
assert(integer.rshift(512i, 3i) == 64i)
assert(integer.rshift(512i, -2i) == 2048i)
assert(integer.rshift(256i, 64i) == 0i)
assert(integer.rshift(256i, -64i) == 0i)
assert(integer.arshift(512i, 3i) == 64i)
assert(integer.arshift(512i, -2i) == 2048i)
assert(integer.arshift(256i, 64i) == 0i)
assert(integer.arshift(-256i, 64i) == -1i)
assert(integer.arshift(256i, -64i) == 0i)
assert(integer.arshift(-256i, -64i) == 0i)
assert(integer.arshift(-1i, -3i) == -8i)
assert(integer.arshift(integer.minsigned, -1i) == 0i)

assert(integer.lshift(noinline(1i), 8i) == 256i)
assert(integer.lshift(noinline(256i), -7i) == 2i)
assert(integer.lshift(noinline(1i), 64i) == 0i)
assert(integer.rshift(noinline(512i), 3i) == 64i)
assert(integer.rshift(noinline(512i), -2i) == 2048i)
assert(integer.rshift(noinline(256i), 64i) == 0i)
assert(integer.arshift(noinline(512i), 3i) == 64i)
assert(integer.arshift(noinline(-256i), 64i) == -1i)
assert(integer.arshift(noinline(-1i), -3i) == -8i)

assert(integer.lshift(noinline(12345i), -256i) == 0i)
assert(integer.rshift(noinline(12345i), -256i) == 0i)
assert(integer.lshift(noinline(12345i), 256i) == 0i)
assert(integer.rshift(noinline(12345i), 256i) == 0i)
assert(integer.lshift(noinline(12345i), 0x8000000000000000i) == 0i)
assert(integer.rshift(noinline(12345i), 0x8000000000000000i) == 0i)
assert(integer.arshift(noinline(12345i), -256i) == 0i)
assert(integer.arshift(noinline(-12345i), 256i) == -1i)

-- Rotations
assert(integer.lrotate(0x6003000000000000i, 4i) == 0x0030000000000006i)
assert(integer.lrotate(0x1000200000000000i, 69i) == 0x0004000000000002i)
assert(integer.lrotate(0x842842842842i, -1i) == 0x421421421421i)
assert(integer.lrotate(1i, 0i) == 1i)
assert(integer.lrotate(1i, 64i) == 1i)
assert(integer.lrotate(1i, -64i) == 1i)
assert(integer.lrotate(1i, integer.minsigned) == 1i)
assert(integer.rrotate(0x8420i, 5i) == 0x421i)
assert(integer.rrotate(0x10i, -3i) == 0x80i)
assert(integer.rrotate(0x10i, -67i) == 0x80i)
assert(integer.rrotate(0x7FFFFFFFFFFFFFFFi, 63i) == -2i)
assert(integer.rrotate(1i, 0i) == 1i)
assert(integer.rrotate(1i, 64i) == 1i)
assert(integer.rrotate(1i, -64i) == 1i)
assert(integer.rrotate(1i, integer.minsigned) == 1i)

assert(integer.lrotate(noinline(0x6003000000000000i), 4i) == 0x0030000000000006i)
assert(integer.lrotate(noinline(0x1000200000000000i), 69i) == 0x0004000000000002i)
assert(integer.lrotate(noinline(0x842842842842i), -1i) == 0x421421421421i)
assert(integer.lrotate(noinline(1i), 0i) == 1i)
assert(integer.lrotate(noinline(1i), 64i) == 1i)
assert(integer.rrotate(noinline(0x8420i), 5i) == 0x421i)
assert(integer.rrotate(noinline(0x10i), -3i) == 0x80i)
assert(integer.rrotate(noinline(0x7FFFFFFFFFFFFFFFi), noinline(63i)) == -2i)
assert(integer.rrotate(noinline(1i), 0i) == 1i)
assert(integer.rrotate(noinline(1i), 64i) == 1i)

-- extract
assert(integer.extract(0xBADBEEFi, 0i, 16i) == 0xBEEFi)
assert(integer.extract(0xBADBEEFi, 16i, 12i) == 0xBADi)
assert(integer.extract(0xBADBEEFi, 3i) == 1i)
assert(integer.extract(0xBADBEEFi, 4i) == 0i)
assert(integer.extract(0xBADBEEFi, 0i, 64i) == 0xBADBEEFi)
assert(integer.extract(0xFFFFFFFFFFFFFFFFi, 0i, 64i) == 0xFFFFFFFFFFFFFFFFi)

assert(integer.extract(noinline(0xBADBEEFi), 0i, 16i) == 0xBEEFi)
assert(integer.extract(noinline(0xBADBEEFi), 16i, 12i) == 0xBADi)
assert(integer.extract(noinline(0xBADBEEFi), 3i) == 1i)
assert(integer.extract(noinline(0xBADBEEFi), 4i) == 0i)
assert(integer.extract(noinline(0xFFFFFFFFFFFFFFFFi), 0i, 64i) == 0xFFFFFFFFFFFFFFFFi)

local success,errmsg = pcall(function() integer.extract(0xBADBEEFi, -1i) end)
assert(not success)
assert(string.find(errmsg, "field cannot be negative"))
local success,errmsg = pcall(function() integer.extract(0xBADBEEFi, 4i, -2i) end)
assert(not success)
assert(string.find(errmsg, "width must be positive"))
local success,errmsg = pcall(function() integer.extract(0xBADBEEFi, 33i, 33i) end)
assert(not success)
assert(string.find(errmsg, "trying to access non%-existent bits"))
local success,errmsg = pcall(function() integer.extract(1i, 64i, 1i) end)
assert(not success)
assert(string.find(errmsg, "trying to access non%-existent bits"))
local success,errmsg = pcall(function() integer.extract(1i, integer.maxsigned, 1i) end)
assert(not success)
local success,errmsg = pcall(function() integer.extract(-1i, 1i, integer.maxsigned) end)
assert(not success)
assert(string.find(errmsg, "trying to access non%-existent bits"))

-- replace
assert(integer.replace(0xBADBEEFi, 0x500Di, 16i, 16i) == 0x500DBEEFi)
assert(integer.replace(0xFFFFFFFFFFFFi, 0xEEEi, 28i, 12i) == 0xFFEEEFFFFFFFi)
assert(integer.replace(0xFFFFFFFFFFFFi, 0i, 6i) == 0xFFFFFFFFFFBFi)
assert(integer.replace(0xBADBEEFi, 0x123i, 0i, 64i) == 0x123i)

assert(integer.replace(noinline(0xBADBEEFi), 0x500Di, 16i, 16i) == 0x500DBEEFi)
assert(integer.replace(noinline(0xFFFFFFFFFFFFi), 0xEEEi, 28i, 12i) == 0xFFEEEFFFFFFFi)
assert(integer.replace(noinline(0xFFFFFFFFFFFFi), 0i, 6i) == 0xFFFFFFFFFFBFi)
assert(integer.replace(noinline(0xBADBEEFi), 0x123i, 0i, 64i) == 0x123i)

local success,errmsg = pcall(function() integer.replace(1i, 2i, -3i) end)
assert(not success)
assert(string.find(errmsg, "field cannot be negative"))
local success,errmsg = pcall(function() integer.replace(1i, 2i, 3i, -4i) end)
assert(not success)
assert(string.find(errmsg, "width must be positive"))
local success,errmsg = pcall(function() integer.replace(1i, 2i, 40i, 50i) end)
assert(not success)
assert(string.find(errmsg, "trying to access non%-existent bits"))
local success,errmsg = pcall(function() integer.replace(1i, 2i, 64i, 1i) end)
assert(not success)
assert(string.find(errmsg, "trying to access non%-existent bits"))
local success,errmsg = pcall(function() integer.replace(1i, 2i, integer.maxsigned, 1i) end)
assert(not success)
local success,errmsg = pcall(function() integer.replace(0i, -1i, 63i, integer.maxsigned) end)
assert(not success)
assert(string.find(errmsg, "trying to access non%-existent bits"))

-- btest 
assert(not integer.btest(0xAAAAi, 0x5555i))
assert(integer.btest(12i, 4i))
assert(integer.btest(0x100000000i, 0x100000000i))
assert(integer.btest(0x8000000000000000i, 0x8000000000000000i))

assert(not integer.btest(noinline(0xAAAAi), 0x5555i))
assert(integer.btest(noinline(12i), 4i))
assert(integer.btest(noinline(0x100000000i), 0x100000000i))
assert(integer.btest(noinline(0x8000000000000000i), 0x8000000000000000i))

-- countrz/countlz
assert(integer.countrz(1i) == 0i)
assert(integer.countrz(8i) == 3i)
assert(integer.countrz(0x200000i) == 21i)
assert(integer.countrz(0i) == 64i)
assert(integer.countlz(1i) == 63i)
assert(integer.countlz(8i) == 60i)
assert(integer.countlz(0x200000i) == 42i)
assert(integer.countlz(0i) == 64i)

assert(integer.countrz(noinline(1i)) == 0i)
assert(integer.countrz(noinline(8i)) == 3i)
assert(integer.countrz(noinline(0x200000i)) == 21i)
assert(integer.countrz(noinline(0i)) == 64i)
assert(integer.countlz(noinline(1i)) == 63i)
assert(integer.countlz(noinline(8i)) == 60i)
assert(integer.countlz(noinline(0x200000i)) == 42i)
assert(integer.countlz(noinline(0i)) == 64i)

-- bswap
assert(integer.bswap(0x1122334455667748i) == 0x4877665544332211i)
assert(integer.bswap(0x0BADBEEFC001D00Di) == 0x0DD001C0EFBEAD0Bi)

assert(integer.bswap(noinline(0x1122334455667748i)) == 0x4877665544332211i)
assert(integer.bswap(noinline(0x0BADBEEFC001D00Di)) == 0x0DD001C0EFBEAD0Bi)

-- roundtrip regression test
local function roundtrip(i: integer)
    local d = integer.tonumber(i)
    return integer.create(d)
end

assert(roundtrip(9007199254740993i) == 9007199254740992i)
assert(roundtrip(4711i) == 4711i)

-- table indexing and hashes
local x = {}
x[3i] = 5
assert(x[3i] == 5)

-- buffers (should eventually move to buffers.luau)

local function simple_integer_ops()
  local b = buffer.create(16)

  buffer.writeinteger(b, 0, 0x123456789ABCDEF0i)
  buffer.writeinteger(b, 8, 0x1233211233211233i)

  assert(buffer.readi8(b, 0) == -16)
  assert(buffer.readi8(b, 1) == -34)
  assert(buffer.readi8(b, 2) == -68)
  assert(buffer.readi8(b, 3) == -102)
  assert(buffer.readi8(b, 4) == 120)
  assert(buffer.readi8(b, 5) == 86)
  assert(buffer.readi8(b, 6) == 52)
  assert(buffer.readi8(b, 7) == 18)
  assert(buffer.readi8(b, 8) == 0x33)
  assert(buffer.readi8(b, 9) == 0x12)
  assert(buffer.readi8(b, 10) == 0x21)
  assert(buffer.readi8(b, 11) == 0x33)
  assert(buffer.readi8(b, 12) == 0x12)
  assert(buffer.readi8(b, 13) == 0x21)
  assert(buffer.readi8(b, 14) == 0x33)
  assert(buffer.readi8(b, 15) == 0x12)

  assert(buffer.readinteger(b, 0) == 0x123456789ABCDEF0i)
  assert(buffer.readinteger(b, 8) == 0x1233211233211233i)

  assert(is_native_if_supported())
end

simple_integer_ops()

local function buffer_integer_boundary_values()
  local b = buffer.create(64)

  -- zero
  buffer.writeinteger(b, 0, 0i)
  assert(buffer.readinteger(b, 0) == 0i)

  -- max signed int64
  buffer.writeinteger(b, 8, 0x7FFFFFFFFFFFFFFFi)
  assert(buffer.readinteger(b, 8) == integer.maxsigned)

  -- min signed int64
  buffer.writeinteger(b, 16, integer.minsigned)
  assert(buffer.readinteger(b, 16) == integer.minsigned)

  -- -1 (all bits set)
  buffer.writeinteger(b, 24, -1i)
  assert(buffer.readinteger(b, 24) == -1i)
  assert(buffer.readu8(b, 24) == 0xFF)
  assert(buffer.readu8(b, 31) == 0xFF)

  -- +1
  buffer.writeinteger(b, 32, 1i)
  assert(buffer.readinteger(b, 32) == 1i)

  -- non-zero offset: verify 8-byte read/write at offset 40
  buffer.writeinteger(b, 40, 0xDEADBEEFCAFEBABEi)
  assert(buffer.readinteger(b, 40) == 0xDEADBEEFCAFEBABEi)

  -- verify adjacent writes don't clobber each other
  buffer.writeinteger(b, 0, 0x1111111111111111i)
  buffer.writeinteger(b, 8, 0x2222222222222222i)
  assert(buffer.readinteger(b, 0) == 0x1111111111111111i)
  assert(buffer.readinteger(b, 8) == 0x2222222222222222i)

  assert(is_native_if_supported())
end

buffer_integer_boundary_values()

-- stress tests for CHECK_BUFFER_LEN with constant offsets at exact boundaries
-- these exercise the native codegen constant-offset lowering path and range merging

local function buffer_integer_exact_boundary()
  -- exact-fit single access: offset + 8 == buffer.len
  local b8 = buffer.create(8)
  buffer.writeinteger(b8, 0, 0xAABBCCDDEEFF0011i)
  assert(buffer.readinteger(b8, 0) == 0xAABBCCDDEEFF0011i)

  -- exact-fit at end of buffer: 8 + 8 == 16
  local b16 = buffer.create(16)
  buffer.writeinteger(b16, 0, 0x1111111111111111i)
  buffer.writeinteger(b16, 8, 0x2222222222222222i)
  assert(buffer.readinteger(b16, 0) == 0x1111111111111111i)
  assert(buffer.readinteger(b16, 8) == 0x2222222222222222i)

  -- three adjacent writes filling buffer exactly: 0, 8, 16 in 24-byte buffer
  -- triggers range merging across all three constant offsets
  local b24 = buffer.create(24)
  buffer.writeinteger(b24, 0, 0xAAAAAAAAAAAAAAAAi)
  buffer.writeinteger(b24, 8, 0xBBBBBBBBBBBBBBBBi)
  buffer.writeinteger(b24, 16, 0xCCCCCCCCCCCCCCCCi)
  assert(buffer.readinteger(b24, 0) == 0xAAAAAAAAAAAAAAAAi)
  assert(buffer.readinteger(b24, 8) == 0xBBBBBBBBBBBBBBBBi)
  assert(buffer.readinteger(b24, 16) == 0xCCCCCCCCCCCCCCCCi)

  -- interleaved offsets to provoke negative minOffset in range merging
  -- write at 16 first, then read at 0, then write at 24
  local b32 = buffer.create(32)
  buffer.writeinteger(b32, 16, 0x3333333333333333i)
  buffer.writeinteger(b32, 0, 0x4444444444444444i)
  buffer.writeinteger(b32, 24, 0x5555555555555555i)
  buffer.writeinteger(b32, 8, 0x6666666666666666i)
  assert(buffer.readinteger(b32, 0) == 0x4444444444444444i)
  assert(buffer.readinteger(b32, 8) == 0x6666666666666666i)
  assert(buffer.readinteger(b32, 16) == 0x3333333333333333i)
  assert(buffer.readinteger(b32, 24) == 0x5555555555555555i)

  -- five adjacent writes filling 40-byte buffer exactly
  local b40 = buffer.create(40)
  buffer.writeinteger(b40, 0, 1i)
  buffer.writeinteger(b40, 8, 2i)
  buffer.writeinteger(b40, 16, 3i)
  buffer.writeinteger(b40, 24, 4i)
  buffer.writeinteger(b40, 32, 5i)
  assert(buffer.readinteger(b40, 0) == 1i)
  assert(buffer.readinteger(b40, 8) == 2i)
  assert(buffer.readinteger(b40, 16) == 3i)
  assert(buffer.readinteger(b40, 24) == 4i)
  assert(buffer.readinteger(b40, 32) == 5i)

  assert(is_native_if_supported())
end

buffer_integer_exact_boundary()

local function buffer_integer_variable_offset(start: number)
  local b = buffer.create(64)

  buffer.writeinteger(b, start, 0x0123456789ABCDEFi)
  buffer.writeinteger(b, start + 8, 0xFEDCBA9876543210i)
  buffer.writeinteger(b, start + 16, -1i)

  assert(buffer.readinteger(b, start) == 0x0123456789ABCDEFi)
  assert(buffer.readinteger(b, start + 8) == 0xFEDCBA9876543210i)
  assert(buffer.readinteger(b, start + 16) == -1i)

  -- buffer load-store propagation
  local a = buffer.readinteger(b, start)
  local c = buffer.readinteger(b, start)
  assert(a == c)

  assert(buffer.readu8(b, start) == 0xEF)
  assert(buffer.readu8(b, start + 7) == 0x01)
  assert(buffer.readu8(b, start + 8) == 0x10)
  assert(buffer.readu8(b, start + 15) == 0xFE)

  assert(is_native_if_supported())
end

buffer_integer_variable_offset(0)
buffer_integer_variable_offset(8)
buffer_integer_variable_offset(16)
buffer_integer_variable_offset(24)

-- constants

assert(integer.minsigned == integer.lshift(1i, 63i))
assert(integer.maxsigned == 0x7FFFFFFFFFFFFFFFi)

-- strings (should eventually move to strings.luau)

assert(string.format("%d", 3i) == "3")
assert(string.format("%d", -4i) == "-4")
assert(string.format("%d", 0x8000000000000000i) == "-9223372036854775808")
assert(string.format("%i", 42i) == "42")
assert(string.format("%i", -42i) == "-42")
assert(string.format("%x", 0x8000000000000000i) == "8000000000000000")
assert(string.format("%x", 0xFFFFFFFFFFFFFFFFi) == "ffffffffffffffff")
assert(string.format("%X", 0xABCDi) == "ABCD")
assert(string.format("%o", 8i) == "10")
assert(string.format("%o", 0xFFFFFFFFFFFFFFFFi) == "1777777777777777777777")
assert(string.format("%u", 0xFFFFFFFFFFFFFFFFi) == "18446744073709551615")
assert(string.format("%u", -1i) == "18446744073709551615")
assert(string.format("%u", 0x8000000000000000i) == "9223372036854775808")
assert(string.format("%*", 42i) == "42")
assert(string.format("%*", -1i) == "-1")
assert(string.format("%*", 0x8000000000000000i) == "-9223372036854775808")

-- Built-in tostring
assert(tostring(-48i) == "-48")
assert(tostring(0x8000000000000000i) == "-9223372036854775808")
assert(tostring(0xFFFFFFFFFFFFFFFFi) == "-1")

-- Unary minus can only be used on a literal directly
local intval = 123i
local ok, err = pcall(function() return -intval end)
assert(not ok)
local ok2, err2 = pcall(function() return -(123i) end)
assert(not ok2)

assert(is_native_if_supported())

return('OK')

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print("testing native integer register spills")

local function test_many_locals(
    p0: integer, p1: integer, p2: integer, p3: integer
): integer
    assert(is_native())

    -- create many live values from various operations
    local a: integer = integer.add(p0, p1)
    local b: integer = integer.sub(p0, p1)
    local c: integer = integer.bxor(p2, p3)
    local d: integer = integer.band(p0, p3)
    local e: integer = integer.bor(p1, p2)
    local f: integer = integer.add(p2, p3)
    local g: integer = integer.bxor(a, b)
    local h: integer = integer.band(c, d)
    local i: integer = integer.bor(e, f)
    local j: integer = integer.add(a, c)
    local k: integer = integer.sub(b, d)
    local l: integer = integer.bxor(e, g)
    local m: integer = integer.band(f, h)
    local n: integer = integer.bor(g, i)
    local o: integer = integer.add(h, j)
    local p: integer = integer.sub(i, k)
    local q: integer = integer.bxor(j, l)
    local r: integer = integer.band(k, m)
    local s: integer = integer.bor(l, n)
    local t: integer = integer.add(m, o)

    -- invalidates restore locations for old values.
    a = integer.add(a, t)
    b = integer.bxor(b, s)
    c = integer.band(c, r)
    d = integer.bor(d, q)
    e = integer.sub(e, p)
    f = integer.add(f, o)
    g = integer.bxor(g, n)
    h = integer.band(h, m)
    i = integer.bor(i, l)
    j = integer.add(j, k)

    k = integer.bxor(a, integer.add(b, c))
    l = integer.band(d, integer.sub(e, f))
    m = integer.bor(g, integer.bxor(h, i))
    n = integer.add(j, integer.band(k, l))
    o = integer.sub(m, integer.bor(n, a))

    return integer.bxor(
        integer.bxor(integer.bxor(a, b), integer.bxor(c, d)),
        integer.bxor(integer.bxor(e, f), integer.bxor(g, h)),
        integer.bxor(integer.bxor(i, j), integer.bxor(k, l)),
        integer.bxor(integer.bxor(m, n), integer.bxor(o, p)),
        integer.bxor(integer.bxor(q, r), integer.bxor(s, t))
    )
end

local function test_division_pressure(
    p0: integer, p1: integer, p2: integer, p3: integer
): integer
    assert(is_native())

    local a: integer = integer.add(p0, p1)
    local b: integer = integer.sub(p0, p1)
    local c: integer = integer.bxor(p2, p3)
    local d: integer = integer.band(p0, p3)
    local e: integer = integer.bor(p1, p2)
    local f: integer = integer.add(p2, p3)
    local g: integer = integer.bxor(a, b)
    local h: integer = integer.add(c, d)
    local i: integer = integer.bor(e, f)
    local j: integer = integer.bxor(g, h)
    local k: integer = integer.add(i, a)
    local l: integer = integer.bor(b, c)

    -- each div clobbers RAX+RDX, requiring spills of other live INT64 values
    local d1: integer = integer.div(a, p1)
    local d2: integer = integer.div(b, p2)
    local d3: integer = integer.rem(c, p3)
    local d4: integer = integer.mod(f, p0)
    local d5: integer = integer.udiv(integer.bor(e, 1i), p1)

    return integer.bxor(
        integer.bxor(integer.bxor(a, b), integer.bxor(c, d)),
        integer.bxor(integer.bxor(e, f), integer.bxor(g, h)),
        integer.bxor(integer.bxor(i, j), integer.bxor(k, l)),
        integer.bxor(integer.bxor(d1, d2), integer.bxor(d3, d4)),
        d5
    )
end

-- shifts require RCX
local function test_shift_pressure(
    p0: integer, p1: integer, p2: integer, p3: integer
): integer
    assert(is_native())

    local a: integer = integer.add(p0, p1)
    local b: integer = integer.sub(p0, p1)
    local c: integer = integer.bxor(p2, p3)
    local d: integer = integer.band(p0, p3)
    local e: integer = integer.bor(p1, p2)
    local f: integer = integer.add(p2, p3)
    local g: integer = integer.bxor(a, b)
    local h: integer = integer.add(c, d)
    local i: integer = integer.bor(e, f)
    local j: integer = integer.bxor(g, h)
    local k: integer = integer.add(i, a)
    local l: integer = integer.bor(b, c)

    local sh1: integer = integer.band(p0, 7i)  -- 0..7
    local sh2: integer = integer.band(p1, 15i) -- 0..15
    local sh3: integer = integer.band(p2, 31i) -- 0..31
    local sh4: integer = integer.band(p3, 63i) -- 0..63

    local s1: integer = integer.lshift(a, sh1)
    local s2: integer = integer.rshift(b, sh2)
    local s3: integer = integer.arshift(c, sh3)
    local s4: integer = integer.lrotate(d, sh4)
    local s5: integer = integer.rrotate(e, sh1)
    local s6: integer = integer.lshift(f, sh2)
    local s7: integer = integer.rshift(g, sh3)
    local s8: integer = integer.arshift(h, sh4)

    return integer.bxor(
        integer.bxor(integer.bxor(a, b), integer.bxor(c, d)),
        integer.bxor(integer.bxor(e, f), integer.bxor(g, h)),
        integer.bxor(integer.bxor(i, j), integer.bxor(k, l)),
        integer.bxor(integer.bxor(s1, s2), integer.bxor(s3, s4)),
        integer.bxor(integer.bxor(s5, s6), integer.bxor(s7, s8))
    )
end

-- regalloc may need to spill registers while in the loop
local function test_loop_spill(
    p0: integer, p1: integer, p2: integer, p3: integer,
    iters: number
): integer
    assert(is_native())

    local a: integer = integer.add(p0, p1)
    local b: integer = integer.sub(p0, p1)
    local c: integer = integer.bxor(p2, p3)
    local d: integer = integer.band(p0, p3)
    local e: integer = integer.bor(p1, p2)
    local f: integer = integer.add(p2, p3)
    local g: integer = integer.bxor(a, b)
    local h: integer = integer.add(c, d)
    local i: integer = integer.bor(e, f)
    local j: integer = integer.bxor(g, h)
    local k: integer = integer.add(i, a)
    local l: integer = integer.bor(b, c)

    for iter = 1, iters do
        -- create register pressure within the loop
        a = integer.add(a, integer.bxor(b, c))
        b = integer.sub(b, integer.band(d, e))
        c = integer.bxor(c, integer.bor(f, g))
        d = integer.add(d, integer.bxor(h, i))
        e = integer.sub(e, integer.band(j, k))
        f = integer.bor(f, integer.add(l, a))
        g = integer.band(g, integer.sub(b, c))
        h = integer.bxor(h, integer.add(d, e))
        i = integer.bor(i, integer.sub(f, g))
        j = integer.add(j, integer.bxor(h, i))
        k = integer.sub(k, integer.band(j, a))
        l = integer.bxor(l, integer.bor(k, b))
    end

    return integer.bxor(
        integer.bxor(integer.bxor(a, b), integer.bxor(c, d)),
        integer.bxor(integer.bxor(e, f), integer.bxor(g, h)),
        integer.bxor(integer.bxor(i, j), integer.bxor(k, l))
    )
end

local function test_mixed_pressure(
    p0: integer, p1: integer, p2: integer, p3: integer
): integer
    assert(is_native())

    local a: integer = integer.add(p0, p1)
    local b: integer = integer.sub(p0, p1)
    local c: integer = integer.bxor(p2, p3)
    local d: integer = integer.band(p0, p3)
    local e: integer = integer.bor(p1, p2)
    local f: integer = integer.add(p2, p3)
    local g: integer = integer.bxor(a, b)
    local h: integer = integer.add(c, d)
    local i: integer = integer.bor(e, f)
    local j: integer = integer.bxor(g, h)
    local k: integer = integer.add(i, a)
    local l: integer = integer.bor(b, c)

    local m: integer = integer.bxor(a, b, c, d, e)
    local n: integer = integer.band(f, g, h, i, j)
    local o: integer = integer.bor(k, l, a, b, c)

    local d1: integer = integer.div(integer.add(a, 100i), p1)
    local d2: integer = integer.idiv(integer.add(b, 200i), p2)

    local sh: integer = integer.band(p0, 7i)
    local s1: integer = integer.lshift(m, sh)
    local s2: integer = integer.rshift(n, sh)

    local x: integer = integer.add(d1, s1)
    local y: integer = integer.bxor(d2, s2)
    local z: integer = integer.band(x, y)

    return integer.bxor(
        integer.bxor(integer.bxor(a, b), integer.bxor(c, d)),
        integer.bxor(integer.bxor(e, f), integer.bxor(g, h)),
        integer.bxor(integer.bxor(i, j), integer.bxor(k, l)),
        integer.bxor(integer.bxor(m, n), integer.bxor(o, d1)),
        integer.bxor(integer.bxor(d2, s1), integer.bxor(s2, z))
    )
end

-- 30 live locals must require register spilling
local function test_extreme_pressure(
    p0: integer, p1: integer, p2: integer, p3: integer
): integer
    assert(is_native())

    local a: integer = integer.add(p0, p1)
    local b: integer = integer.sub(p0, p1)
    local c: integer = integer.mul(p2, 3i)
    local d: integer = integer.bxor(p0, p3)
    local e: integer = integer.band(p1, p2)
    local f: integer = integer.bor(p2, p3)
    local g: integer = integer.bnot(p0)
    local h: integer = integer.lshift(p1, 3i)
    local i: integer = integer.rshift(p2, 2i)
    local j: integer = integer.arshift(p3, 1i)
    local k: integer = integer.lrotate(p0, 7i)
    local l: integer = integer.rrotate(p1, 5i)
    local m: integer = integer.add(a, b)
    local n: integer = integer.bxor(c, d)
    local o: integer = integer.band(e, f)

    local p: integer = integer.bor(g, h)
    local q: integer = integer.add(i, j)
    local r: integer = integer.sub(k, l)
    local s: integer = integer.bxor(m, n)
    local t: integer = integer.band(o, p)
    local u: integer = integer.bor(q, r)
    local v: integer = integer.add(s, t)
    local w: integer = integer.sub(u, a)
    local x: integer = integer.bxor(v, b)
    local y: integer = integer.band(w, c)
    local z: integer = integer.bor(x, d)
    local a2: integer = integer.add(y, e)
    local b2: integer = integer.sub(z, f)
    local c2: integer = integer.bxor(a2, g)
    local d2: integer = integer.band(b2, h)

    local div1: integer = integer.div(integer.bor(a, 100i), p1)
    local div2: integer = integer.div(integer.bor(m, 200i), p2)

    local sh: integer = integer.band(p0, 3i)
    local sh1: integer = integer.lshift(n, sh)
    local sh2: integer = integer.rshift(o, sh)

    local t1: integer = integer.bxor(integer.bxor(a, b), integer.bxor(c, d))
    local t2: integer = integer.bxor(integer.bxor(e, f), integer.bxor(g, h))
    local t3: integer = integer.bxor(integer.bxor(i, j), integer.bxor(k, l))
    local t4: integer = integer.bxor(integer.bxor(m, n), integer.bxor(o, p))
    local t5: integer = integer.bxor(integer.bxor(q, r), integer.bxor(s, t))
    local t6: integer = integer.bxor(integer.bxor(u, v), integer.bxor(w, x))
    local t7: integer = integer.bxor(integer.bxor(y, z), integer.bxor(a2, b2))
    local t8: integer = integer.bxor(integer.bxor(c2, d2), integer.bxor(div1, div2))
    local t9: integer = integer.bxor(sh1, sh2)
    return integer.bxor(
        integer.bxor(t1, t2, t3, t4, t5),
        integer.bxor(t6, t7, t8, t9)
    )
end

-- values with significant upper 32 bits to detect truncation for incorrect spill widths
local V0: integer = 0x1234567890ABCDEFi
local V1: integer = 0xFEDCBA0987654321i
local V2: integer = 0x0011223344556677i
local V3: integer = 0x8899AABBCCDDEEFFi
local V4: integer = 0xA5A5A5A5_5A5A5A5Ai

local r1 = test_many_locals(V0, V1, V2, V3)
local r2 = test_division_pressure(V0, V1, V2, V3)
local r3 = test_shift_pressure(V0, V1, V2, V3)
local r4 = test_loop_spill(V0, V1, V2, V3, 2)
local r5 = test_mixed_pressure(V0, V1, V2, V3)
local r6 = test_extreme_pressure(V0, V1, V2, V3)

assert(type(r1) == "integer")
assert(type(r2) == "integer")
assert(type(r3) == "integer")
assert(type(r4) == "integer")
assert(type(r5) == "integer")
assert(type(r6) == "integer")

assert(test_many_locals(V0, V1, V2, V3) == r1)
assert(test_division_pressure(V0, V1, V2, V3) == r2)
assert(test_shift_pressure(V0, V1, V2, V3) == r3)
assert(test_loop_spill(V0, V1, V2, V3, 2) == r4)

return "OK"

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print("testing interrupts")

-- this function will be called by C code with a special interrupt handler that validates hit locations
function test()
	function foo()
		for i=1,10 do end
		return
	end

	foo()

	function bar()
		local i = 0
		while i < 10 do
			i += i + 1
		end
	end

	bar()

	function baz()
	end

	baz()
end

-- these functions will be called by C code with a special interrupt handler that terminates after a few invocations
function infloop1()
	while true do end
end

function infloop2()
	while true do continue end
end

function infloop3()
	repeat until false
end

function infloop4()
	repeat continue until false
end

function infloop5()
	for i=0,0,0 do end
end

function infloop6()
	for i=0,0,0 do continue end
end

function infloop7()
	for i=1,math.huge do end
end

function infloop8()
	for i=1,math.huge do continue end
end

function infloop9()
	-- technically not a loop, but an exponentially recursive function
	local function boom()
		boom()
		boom()
	end
	boom()
end

function infloop10()
	for l0=4096,0,0 do
		repeat
			continue
		until function<t0>() end
	end
end

local haystack = string.rep("x", 100)
local pattern = string.rep("x?", 100) .. string.rep("x", 100)

function hang1()
	string.find(haystack, pattern)
end

function hang2()
	string.match(haystack, pattern)
end

function hang3()
	string.gsub(haystack, pattern, "%0")
end

function hang4()
	for k, v in string.gmatch(haystack, pattern) do
	end
end

function hang5()
	local x = string.rep('x', 1000)
	string.match(x, string.rep('x.*', 100) .. 'y')
end

function hang6()
	-- the reason an interrupt in RETURN is needed, CALL alone is not enough
	local obj = setmetatable({}, {
		__index = function(obj, n)
			return if n < 2 then 1 else obj[n - 1] + obj[n - 2]
		end
	})

	print(obj[100])
end

function hang7()
	-- technically not a loop, but an exponentially recursive function
	function l0()
		pcall(l0)
		pcall(l0)
	end

	l0()
end

function hangpcall()
	for i = 1,100 do
		local status, msg = pcall(string.find, haystack, pattern)
		assert(status == false)
		assert(msg == "timeout")
	end
end

return "OK"

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print('testing iteration')

-- basic for loop tests
do
  local a
  for a,b in pairs{} do error("not here") end
  for i=1,0 do error("not here") end
  for i=0,1,-1 do error("not here") end
  a = nil; for i=1,1 do assert(not a); a=1 end; assert(a)
  a = nil; for i=1,1,-1 do assert(not a); a=1 end; assert(a)
  a = 0; for i=0, 1, 0.1 do a=a+1 end; assert(a==11)
end

-- precision tests for for loops
do
  local a
  --a = 0; for i=1, 0, -0.01 do a=a+1 end; assert(a==101)
  a = 0; for i=0, 0.999999999, 0.1 do a=a+1 end; assert(a==10)
  a = 0; for i=1, 1, 1 do a=a+1 end; assert(a==1)
  a = 0; for i=1e10, 1e10, -1 do a=a+1 end; assert(a==1)
  a = 0; for i=1, 0.99999, 1 do a=a+1 end; assert(a==0)
  a = 0; for i=99999, 1e5, -1 do a=a+1 end; assert(a==0)
  a = 0; for i=1, 0.99999, -1 do a=a+1 end; assert(a==1)
end


-- for loops do string->number coercion
function testLoopWithCoercions()
  local a = 0; for i="10","1","-2" do a=a+1 end; assert(a==5)
end

testLoopWithCoercions()

-- generic for with function iterators
do
  local function f (n, p)
    local t = {}; for i=1,p do t[i] = i*10 end
    return function (_,n)
             if n > 0 then
               n = n-1
               return n, unpack(t)
             end
           end, nil, n
  end

  local x = 0
  for n,a,b,c,d in f(5,3) do
    x = x+1
    assert(a == 10 and b == 20 and c == 30 and d == nil)
  end
  assert(x == 5)
end

-- generic for with __call (tables)
do
  local f = {}
  setmetatable(f, { __call = function(_, _, n) if n > 0 then return n - 1 end end })

  local x = 0
  for n in f, nil, 5 do
    x += n
  end
  assert(x == 10)
end

-- generic for with __call (userdata)
do
  local f = newproxy(true)
  getmetatable(f).__call = function(_, _, n) if n > 0 then return n - 1 end end

  local x = 0
  for n in f, nil, 5 do
    x += n
  end
  assert(x == 10)
end

-- generic for with pairs
do
  local x = 0
  for k, v in pairs({a = 1, b = 2, c = 3}) do
    x += v
  end
  assert(x == 6)
end

-- generic for with pairs with holes
do
  local x = 0
  for k, v in pairs({1, 2, 3, nil, 5}) do
    x += v
  end
  assert(x == 11)
end

-- generic for with ipairs
do
  local x = 0
  for k, v in ipairs({1, 2, 3, nil, 5}) do
    x += v
  end
  assert(x == 6)
end

-- generic for with __iter (tables)
do
  local f = {}
  setmetatable(f, { __iter = function(x)
    assert(f == x)
    return next, {1, 2, 3, 4}
  end })

  local x = 0
  for n in f do
    x += n
  end
  assert(x == 10)
end

-- generic for with __iter (userdata)
do
  local f = newproxy(true)
  getmetatable(f).__iter = function(x)
    assert(f == x)
    return next, {1, 2, 3, 4}
  end

  local x = 0
  for n in f do
    x += n
  end
  assert(x == 10)
end

-- generic for with tables (dictionary)
do
  local x = 0
  for k, v in {a = 1, b = 2, c = 3} do
    print(k, v)
    x += v
  end
  assert(x == 6)
end

-- generic for with tables (arrays)
do
  local x = ''
  for k, v in {1, 2, 3, nil, 5} do
    x ..= tostring(v)
  end
  assert(x == "1235")
end

-- generic for with tables (mixed)
do
  local x = 0
  for k, v in {1, 2, 3, nil, 5, a = 1, b = 2, c = 3} do
    x += v
  end
  assert(x == 17)
end

-- generic for over a non-iterable object
do
  local ok, err = pcall(function() for x in 42 do end end)
  assert(not ok and err:match("attempt to iterate"))
end

-- generic for over an iterable object that doesn't return a function
do
  local obj = {}
  setmetatable(obj, { __iter = function() end })

  local ok, err = pcall(function() for x in obj do end end)
  assert(not ok and err:match("attempt to call a nil value"))
end

-- it's okay to iterate through a table with a single variable
do
  local x = 0
  for k in {1, 2, 3, 4, 5} do
    x += k
  end
  assert(x == 15)
end

-- all extra variables should be set to nil during builtin traversal
do
  local x = 0
  for k,v,a,b,c,d,e in {1, 2, 3, 4, 5} do
    x += k
    assert(a == nil and b == nil and c == nil and d == nil and e == nil)
  end
  assert(x == 15)
end

-- yielding generalized iteration: basic iterator that yields
do
  local function yielding_iter(state, index)
    if index >= state then
      return nil
    end
    coroutine.yield()
    return index + 1, index + 1
  end

  local co = coroutine.create(function()
    local sum = 0
    for i, v in yielding_iter, 4, 0 do
      sum += v
    end
    return sum
  end)

  for i = 1, 4 do
    local ok, val = coroutine.resume(co)
    assert(ok and val == nil) -- yield produces no values
  end

  local ok, val = coroutine.resume(co)
  assert(ok and val == 10)
end

-- yielding generalized iteration: multiple return values
do
  local function yielding_pairs(t)
    local keys = {}
    for k in pairs(t) do
      table.insert(keys, k)
    end
    table.sort(keys)
    local i = 0
    return function()
      i += 1
      if i > #keys then return nil end
      coroutine.yield()
      return keys[i], t[keys[i]]
    end
  end

  local co = coroutine.create(function()
    local result = {}
    for k, v in yielding_pairs({a = 1, b = 2, c = 3}) do
      result[k] = v
    end
    return result.a, result.b, result.c
  end)

  for i = 1, 3 do
    local ok = coroutine.resume(co)
    assert(ok)
  end

  local ok, a, b, c = coroutine.resume(co)
  assert(ok and a == 1 and b == 2 and c == 3)
end

-- yielding generalized iteration: iterator yields multiple times per call
do
  local function multi_yield_iter(max, index)
    if index >= max then return nil end
    coroutine.yield("first")
    coroutine.yield("second")
    return index + 1
  end

  local co = coroutine.create(function()
    local sum = 0
    for v in multi_yield_iter, 3, 0 do
      sum += v
    end
    return sum
  end)

  -- 3 successful iterations yield twice each; the 4th call returns nil without yielding
  local yields = {}
  while coroutine.status(co) ~= "dead" do
    local ok, val = coroutine.resume(co)
    assert(ok)
    table.insert(yields, val)
  end

  -- 6 yields + 1 final return = 7 resumes
  assert(#yields == 7)
  assert(yields[1] == "first" and yields[2] == "second")
  assert(yields[7] == 6) -- final return value is the sum
end

-- yielding generalized iteration: empty iteration (iterator returns nil immediately)
do
  local function empty_iter()
    coroutine.yield("before")
    return nil
  end

  local co = coroutine.create(function()
    local count = 0
    for v in empty_iter do
      count += 1
    end
    return count
  end)

  local ok, val = coroutine.resume(co)
  assert(ok and val == "before")

  local ok, val = coroutine.resume(co)
  assert(ok and val == 0)
end

-- yielding generalized iteration: __iter metamethod with yielding iterator
do
  local obj = setmetatable({}, {
    __iter = function(self)
      local i = 0
      return function()
        i += 1
        if i > 3 then return nil end
        coroutine.yield(i)
        return i, i * 10
      end
    end
  })

  local co = coroutine.create(function()
    local result = {}
    for k, v in obj do
      table.insert(result, v)
    end
    return table.concat(result, ",")
  end)

  for i = 1, 3 do
    local ok, val = coroutine.resume(co)
    assert(ok and val == i)
  end

  local ok, val = coroutine.resume(co)
  assert(ok and val == "10,20,30")
end

-- yielding generalized iteration: iterator function (not C)
do
  local co = coroutine.create(function()
    local sum = 0
    local function make_iter(n)
      local i = 0
      return function()
        i += 1
        if i > n then return nil end
        coroutine.yield()
        return i
      end
    end

    for v in make_iter(5) do
      sum += v
    end
    return sum
  end)

  for i = 1, 5 do
    local ok = coroutine.resume(co)
    assert(ok)
  end

  local ok, val = coroutine.resume(co)
  assert(ok and val == 15)
end

-- yielding generalized iteration: break exits loop correctly after yield
do
  local co = coroutine.create(function()
    local last = 0
    local function iter(max, index)
      if index >= max then return nil end
      coroutine.yield()
      return index + 1
    end

    for v in iter, 10, 0 do
      last = v
      if v == 3 then break end
    end
    return last
  end)

  for i = 1, 3 do
    local ok = coroutine.resume(co)
    assert(ok)
  end

  local ok, val = coroutine.resume(co)
  assert(ok and val == 3)
end

-- yielding generalized iteration: nested yielding for-in loops
do
  local co = coroutine.create(function()
    local function yiter(n, i)
      if i >= n then return nil end
      coroutine.yield()
      return i + 1
    end

    local sum = 0
    for a in yiter, 3, 0 do
      for b in yiter, 2, 0 do
        sum += a * 10 + b
      end
    end
    return sum
  end)

  local count = 0
  while coroutine.status(co) ~= "dead" do
    local ok, val = coroutine.resume(co)
    assert(ok)
    count += 1
  end
  
  -- outer: 3 successful calls yield once each = 3, inner: 2 per outer = 6, final return = 1
  assert(count == 10)
end

-- yielding generalized iteration: C function iterator that yields via lua_yield
do
  local co = coroutine.create(function()
    local sum = 0
    for v in cYieldingIterator, 4, 0 do
      sum += v
    end
    return sum
  end)

  for i = 1, 4 do
    local ok, val = coroutine.resume(co)
    assert(ok and val == i) -- yield passes index+1
  end

  local ok, val = coroutine.resume(co)
  assert(ok and val == 10)
end

-- yielding generalized iteration: single function iterator that yields without the use of __iter
do
  local co = coroutine.create(function()
    local results = {}
    local i = 0
    local function iter()
      i += 1
      if i > 3 then return nil end
      coroutine.yield("yielded " .. i)
      return i
    end
    for v in iter do
      table.insert(results, v)
    end
    return table.concat(results, ",")
  end)

  local ok, val = coroutine.resume(co)
  assert(ok and val == "yielded 1")
  local ok, val = coroutine.resume(co)
  assert(ok and val == "yielded 2")
  local ok, val = coroutine.resume(co)
  assert(ok and val == "yielded 3")
  local ok, val = coroutine.resume(co)
  assert(ok and val == "1,2,3")
end

-- yielding generalized iteration: error from yielding iterator propagates correctly
do
  local function err_iter(max, i)
    if i >= max then return nil end
    coroutine.yield()
    if i == 1 then
      error("iterator broke")
    end
    return i + 1
  end

  local co = coroutine.create(function()
    for v in err_iter, 3, 0 do end
  end)

  -- first iteration: yields, then returns 1
  local ok = coroutine.resume(co)
  assert(ok)
  -- second iteration: yields, then errors
  local ok = coroutine.resume(co)
  assert(ok)
  local ok, msg = coroutine.resume(co)
  assert(not ok)
  assert(string.find(msg, "iterator broke"))
  assert(coroutine.status(co) == "dead")
end

-- yielding generalized iteration: pcall catches error from yielding iterator
do
  local function err_iter(max, i)
    if i >= max then return nil end
    coroutine.yield()
    error("pcall test error")
  end

  local co = coroutine.create(function()
    local ok, msg = pcall(function()
      for v in err_iter, 3, 0 do end
    end)
    assert(not ok)
    assert(string.find(msg, "pcall test error"))
    return "survived"
  end)

  local ok = coroutine.resume(co)
  assert(ok)
  local ok, val = coroutine.resume(co)
  assert(ok and val == "survived")
end

-- yielding generalized iteration: __call metamethod iterator that yields
do
  local callable = setmetatable({}, {
    __call = function(self, state, index)
      if index >= state then return nil end
      coroutine.yield(index)
      return index + 1, (index + 1) * 100
    end
  })

  local co = coroutine.create(function()
    local sum = 0
    for k, v in callable, 3, 0 do
      sum += v
    end
    return sum
  end)

  local yields = {}
  while coroutine.status(co) ~= "dead" do
    local ok, val = coroutine.resume(co)
    assert(ok)
    table.insert(yields, val)
  end

  -- 3 yields (index 0, 1, 2) + final return
  assert(#yields == 4)
  assert(yields[1] == 0 and yields[2] == 1 and yields[3] == 2)
  assert(yields[4] == 600) -- 100 + 200 + 300
end

-- yielding generalized iteration: check that C call limit is respected
if not limitedstack then
  local function recursive_iter(_, i)
    if i >= 1 then return nil end
    local sum = 0
    for v in recursive_iter, nil, 0 do
      sum += 1
    end
    return i + 1
  end

  local co = coroutine.create(function()
    local ok, msg = pcall(function()
      for v in recursive_iter, nil, 0 do end
    end)
    assert(not ok)
    assert(string.find(msg, "stack overflow"))
    return "caught"
  end)

  local ok, val = coroutine.resume(co)
  assert(ok and val == "caught")
end

-- call stack relocation test
do
  local function iter() coroutine.yield() return nil end
  local function recurse() for _ in iter do end recurse() end
  local co = coroutine.create(function() pcall(recurse) end)
  while coroutine.status(co) ~= "dead" do coroutine.resume(co) end
end

assert(is_native_if_supported())

return"OK"

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- pairs/ipairs may be substituted through getfenv
-- however, they *must* be substituted with functions - we don't support them falling back to generalized iteration
-- next may be substituted, but only with a function or a table. we do not optimize next under the presence of get/setfenv
function testgetfenv()
  local env = getfenv(1)
  env.pairs = function() return "nope" end
  env.ipairs = function() return "nope" end
  env.next = "next"

  local ok, err = pcall(function() for k, v in pairs({}) do end end)
  assert(not ok and err:match("attempt to iterate over a string value"))

  local ok, err = pcall(function() for k, v in ipairs({}) do end end)
  assert(not ok and err:match("attempt to iterate over a string value"))

  local ok, err = pcall(function() for k, v in next, {} do end end)
  assert(not ok and err:match("attempt to iterate over a string value"))
end

testgetfenv()

return "OK"

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print('testing scanner')

local function dostring (x) return assert(loadstring(x))() end

-- Luau doesn't support unescaped NUL literals inside Lua source code
-- dostring("x = 'a\0a'")
-- assert(x == 'a\0a' and string.len(x) == 3)

-- escape sequences
assert('\n\"\'\\' == [[

"'\]])

assert(string.find("\a\b\f\n\r\t\v", "^%c%c%c%c%c%c%c$"))

-- assume ASCII just for tests:
assert("\09912" == 'c12')
assert("\99ab" == 'cab')
assert("\099" == '\99')
assert("\099\n" == 'c\10')
assert('\0\0\0alo' == '\0' .. '\0\0' .. 'alo')

assert(010 .. 020 .. -030 == "1020-30")

-- long variable names

var = string.rep('a', 15000)
prog = string.format("%s = 5", var)
dostring(prog)
assert(dostring("return " .. var) == 5)
var = nil
print('+')

-- escapes --
assert("\n\t" == [[

	]])
assert([[

 $debug]] == "\n $debug")
assert([[ [ ]] ~= [[ ] ]])
-- long strings --
b = "001234567890123456789012345678901234567891234567890123456789012345678901234567890012345678901234567890123456789012345678912345678901234567890123456789012345678900123456789012345678901234567890123456789123456789012345678901234567890123456789001234567890123456789012345678901234567891234567890123456789012345678901234567890012345678901234567890123456789012345678912345678901234567890123456789012345678900123456789012345678901234567890123456789123456789012345678901234567890123456789001234567890123456789012345678901234567891234567890123456789012345678901234567890012345678901234567890123456789012345678912345678901234567890123456789012345678900123456789012345678901234567890123456789123456789012345678901234567890123456789001234567890123456789012345678901234567891234567890123456789012345678901234567890012345678901234567890123456789012345678912345678901234567890123456789012345678900123456789012345678901234567890123456789123456789012345678901234567890123456789"
assert(string.len(b) == 960)
prog = [=[
print('+')

a1 = [["isto e' um string com v�rias 'aspas'"]]
a2 = "'aspas'"

assert(string.find(a1, a2) == 31)
print('+')

a1 = [==[temp = [[um valor qualquer]]; ]==]
assert(loadstring(a1))()
assert(temp == 'um valor qualquer')
-- long strings --
b = "001234567890123456789012345678901234567891234567890123456789012345678901234567890012345678901234567890123456789012345678912345678901234567890123456789012345678900123456789012345678901234567890123456789123456789012345678901234567890123456789001234567890123456789012345678901234567891234567890123456789012345678901234567890012345678901234567890123456789012345678912345678901234567890123456789012345678900123456789012345678901234567890123456789123456789012345678901234567890123456789001234567890123456789012345678901234567891234567890123456789012345678901234567890012345678901234567890123456789012345678912345678901234567890123456789012345678900123456789012345678901234567890123456789123456789012345678901234567890123456789001234567890123456789012345678901234567891234567890123456789012345678901234567890012345678901234567890123456789012345678912345678901234567890123456789012345678900123456789012345678901234567890123456789123456789012345678901234567890123456789"
assert(string.len(b) == 960)
print('+')

a = [[00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
00123456789012345678901234567890123456789123456789012345678901234567890123456789
]]
assert(string.len(a) == 1863)
assert(string.sub(a, 1, 40) == string.sub(b, 1, 40))
x = 1
]=]

print('+')
x = nil
dostring(prog)
assert(x)

prog = nil
a = nil
b = nil


-- testing line ends
prog = [[
a = 1        -- a comment
b = 2


x = [=[
hi
]=]
y = "\
hello\r\n\
"
return debug.getinfo(1).currentline
]]

for _, n in pairs{"\n", "\r", "\n\r", "\r\n"} do
  local prog, nn = string.gsub(prog, "\n", n)
  -- assert(dostring(prog) == nn)
  -- assert(_G.x == "hi\n" and _G.y == "\nhello\r\n\n")
end


-- testing comments and strings with long brackets
a = [==[]=]==]
assert(a == "]=")

a = [==[[===[[=[]]=][====[]]===]===]==]
assert(a == "[===[[=[]]=][====[]]===]===")

a = [====[[===[[=[]]=][====[]]===]===]====]
assert(a == "[===[[=[]]=][====[]]===]===")

a = [=[]]]]]]]]]=]
assert(a == "]]]]]]]]")


--[===[
x y z [==[ blu foo
]==
]
]=]==]
error error]=]===]

-- generate all strings of four of these chars
local x = {"=", "[", "]", "\n"}
local len = 4
local function gen (c, n)
  if n==0 then coroutine.yield(c)
  else
    for _, a in pairs(x) do
      gen(c..a, n-1)
    end
  end
end

for s in coroutine.wrap(function () gen("", len) end) do
  assert(s == loadstring("return [====[\n"..s.."]====]")())
end


--[[
-- testing decimal point locale
if os.setlocale("pt_BR") or os.setlocale("ptb") then
  assert(tonumber("3,4") == 3.4 and tonumber"3.4" == nil)
  assert(assert(loadstring("return 3.4"))() == 3.4)
  assert(assert(loadstring("return .4,3"))() == .4)
  assert(assert(loadstring("return 4."))() == 4.)
  assert(assert(loadstring("return 4.+.5"))() == 4.5)
  local a,b = loadstring("return 4.5.")
  assert(string.find(b, "'4%.5%.'"))
  assert(os.setlocale("C"))
else
  (Message or print)(
   '\a\n >>> pt_BR locale not available: skipping decimal point tests <<<\n\a')
end
]]--

return('OK')

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print('testing local variables plus some extra stuff')

do
  local i = 10
  do local i = 100; assert(i==100) end
  do local i = 1000; assert(i==1000) end
  assert(i == 10)
  if i ~= 10 then
    local i = 20
  else
    local i = 30
    assert(i == 30)
  end
end



f = nil

local f
x = 1

a = nil
loadstring('local a = {}')()
assert(type(a) ~= 'table')

function f (a)
  local _1, _2, _3, _4, _5
  local _6, _7, _8, _9, _10
  local x = 3
  local b = a
  local c,d = a,b
  if (d == b) then
    local x = 'q'
    x = b
    assert(x == 2)
  else
    assert(nil)
  end
  assert(x == 3)
  local f = 10
end

local b=10
local a; repeat local b; a,b=1,2; assert(a+1==b); until a+b==3


assert(x == 1)

f(2)
assert(type(f) == 'function')


-- testing globals ;-)
do
  local f = {}
  local _G = getfenv()
  for i=1,10 do f[i] = function (x) A=A+1; return A, _G.getfenv(x) end end
  A=10; assert(f[1]() == 11)
  for i=1,10 do assert(setfenv(f[i], {A=i}) == f[i]) end
  assert(f[3]() == 4 and A == 11)
  local a,b = f[8](1)
  assert(b.A == 9)
  a,b = f[8](0)
  assert(b.A == 11)   -- `real' global
  local g
  local function f () assert(setfenv(2, {a='10'}) == g) end
  g = function () f(); _G.assert(_G.getfenv(1).a == '10') end
  g(); assert(getfenv(g).a == '10')
end

-- test for global table of loaded chunks
local function foo (s)
  return loadstring(s)
end

assert(getfenv(foo("")) == getfenv())
local a = {loadstring = loadstring} 
setfenv(foo, a)
assert(getfenv(foo("")) == getfenv())
setfenv(0, a)  -- change global environment
assert(getfenv(foo("")) == a)
setfenv(0, getfenv())


-- testing limits for special instructions

local a
local p = 4
for i=2,31 do
  for j=-3,3 do
    assert(loadstring(string.format([[local a=%s;a=a+
                                            %s;
                                      assert(a
                                      ==2^%s)]], j, p-j, i))) ()
    assert(loadstring(string.format([[local a=%s;
                                      a=a-%s;
                                      assert(a==-2^%s)]], -j, p-j, i))) ()
    assert(loadstring(string.format([[local a,b=0,%s;
                                      a=b-%s;
                                      assert(a==-2^%s)]], -j, p-j, i))) ()
  end
  p =2*p
end

print'+'


if rawget(_G, "querytab") then
  -- testing clearing of dead elements from tables
  collectgarbage("stop")   -- stop GC
  local a = {[{}] = 4, [3] = 0, alo = 1, 
             a1234567890123456789012345678901234567890 = 10}

  local t = querytab(a)

  for k,_ in pairs(a) do a[k] = nil end
  collectgarbage()   -- restore GC and collect dead fields in `a'
  for i=0,t-1 do
    local k = querytab(a, i)
    assert(k == nil or type(k) == 'number' or k == 'alo')
  end
end

return('OK')

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print("testing numbers and math lib")

do
  local a,b,c = "2", " 3e0 ", " 10  "
  assert(a+b == 5 and -b == -3 and b+"2" == 5 and "10"-c == 0)
  assert(type(a) == 'string' and type(b) == 'string' and type(c) == 'string')
  assert(a == "2" and b == " 3e0 " and c == " 10  " and -c == -"  10 ")
  assert(c%a == 0 and a^b == 8)
end


do
  local a,b = math.modf(3.5)
  assert(a == 3 and b == 0.5)
  assert(math.huge > 10e30)
  assert(-math.huge < -10e30)
end

function f(...)
  if select('#', ...) == 1 then
    return (...)
  else
    return "***"
  end
end

assert(pcall(tonumber) == false)
assert(tonumber{} == nil)
assert(tonumber'+0.01' == 1/100 and tonumber'+.01' == 0.01 and
       tonumber'.01' == 0.01    and tonumber'-1.' == -1 and
       tonumber'+1.' == 1)
assert(tonumber'+ 0.01' == nil and tonumber'+.e1' == nil and
       tonumber'1e' == nil     and tonumber'1.0e+' == nil and
       tonumber'.' == nil)
assert(tonumber('-12') == -10-2)
assert(tonumber('-1.2e2') == - - -120)
assert(f(tonumber('1  a')) == nil)
assert(f(tonumber('e1')) == nil)
assert(f(tonumber('e  1')) == nil)
assert(f(tonumber(' 3.4.5 ')) == nil)
assert(f(tonumber('')) == nil)
assert(f(tonumber('', 8)) == nil)
assert(f(tonumber('  ')) == nil)
assert(f(tonumber('  ', 9)) == nil)
assert(f(tonumber('99', 8)) == nil)
assert(tonumber('  1010  ', 2) == 10)
assert(tonumber('10', 36) == 36)
--assert(tonumber('\n  -10  \n', 36) == -36)
--assert(tonumber('-fFfa', 16) == -(10+(16*(15+(16*(15+(16*15)))))))
assert(tonumber('fFfa', 15) == nil)
--assert(tonumber(string.rep('1', 42), 2) + 1 == 2^42)
assert(tonumber(string.rep('1', 32), 2) + 1 == 2^32)
--assert(tonumber('-fffffFFFFF', 16)-1 == -2^40)
assert(tonumber('ffffFFFF', 16)+1 == 2^32)

assert(1.1 == 1.+.1)
assert(100.0 == 1E2 and .01 == 1e-2)
assert(1111111111111111-1111111111111110== 1000.00e-03)
--     1234567890123456
assert(1.1 == '1.'+'.1')
assert('1111111111111111'-'1111111111111110' == tonumber"  +0.001e+3 \n\t")
assert(10000000000000001 == 10000000000000000)

function eq (a,b,limit)
  if not limit then limit = 10E-10 end
  return math.abs(a-b) <= limit
end

assert(0.1e-30 > 0.9E-31 and 0.9E30 < 0.1e31)

assert(0.123456 > 0.123455)

assert(tonumber('+1.23E30') == 1.23*10^30)

-- testing order operators
assert(not(1<1) and (1<2) and not(2<1))
assert(not('a'<'a') and ('a'<'b') and not('b'<'a'))
assert((1<=1) and (1<=2) and not(2<=1))
assert(('a'<='a') and ('a'<='b') and not('b'<='a'))
assert(not(1>1) and not(1>2) and (2>1))
assert(not('a'>'a') and not('a'>'b') and ('b'>'a'))
assert((1>=1) and not(1>=2) and (2>=1))
assert(('a'>='a') and not('a'>='b') and ('b'>='a'))
assert((unk and unk > 0) == nil) -- validate precedence between and and >

-- testing mod operator
assert(-4%3 == 2)
assert(4%-3 == -2)
assert(math.pi - math.pi % 1 == 3)
assert(math.pi - math.pi % 0.001 == 3.141)

do
  local a = 3 % 0;
  assert(a ~= a) -- Expect NaN
  assert(((2^53+1) % 2) == 0)
  assert((1234 % (2^53+1)) == 1234)
end

local function testbit(a, n)
  return a/2^n % 2 >= 1
end

assert(eq(math.sin(-9.8)^2 + math.cos(-9.8)^2, 1))
assert(eq(math.tan(math.pi/4), 1))
assert(eq(math.sin(math.pi/2), 1) and eq(math.cos(math.pi/2), 0))
assert(eq(math.atan(1), math.pi/4) and eq(math.acos(0), math.pi/2) and
       eq(math.asin(1), math.pi/2))
assert(eq(math.deg(math.pi/2), 90) and eq(math.rad(90), math.pi/2))
assert(math.abs(-10) == 10)
assert(eq(math.atan2(1,0), math.pi/2))
assert(math.ceil(4.5) == 5.0)
assert(math.floor(4.5) == 4.0)
assert(10 % 3 == 1)
assert(eq(math.sqrt(10)^2, 10))
assert(eq(math.log10(2), math.log(2)/math.log(10)))
assert(eq(math.log(2, 2), 1))
assert(eq(math.log(9, 3), 2))
assert(eq(math.log(100, 10), 2))
assert(eq(math.exp(0), 1))
assert(eq(math.sin(10), math.sin(10%(2*math.pi))))
local v,e = math.frexp(math.pi)
assert(eq(math.ldexp(v,e), math.pi))

assert(eq(math.tanh(3.5), math.sinh(3.5)/math.cosh(3.5)))

assert(tonumber(' 1.3e-2 ') == 1.3e-2)
assert(tonumber(' -1.00000000000001 ') == -1.00000000000001)

-- testing constant limits
-- 2^23 = 8388608
assert(8388609 + -8388609 == 0)
assert(8388608 + -8388608 == 0)
assert(8388607 + -8388607 == 0)

if rawget(_G, "_soft") then return end

f = "a = {"
i = 1
repeat
  f = f .. "{" .. math.sin(i) .. ", " .. math.cos(i) .. ", " .. (i/3) .. "},\n"
  i=i+1
until i > 1000
f = f .. "}"
assert(loadstring(f))()

assert(eq(a[300][1], math.sin(300)))
assert(eq(a[600][1], math.sin(600)))
assert(eq(a[500][2], math.cos(500)))
assert(eq(a[800][2], math.cos(800)))
assert(eq(a[200][3], 200/3))
assert(eq(a[1000][3], 1000/3, 0.001))
print('+')

do   -- testing NaN
  local NaN -- to avoid constant folding
  NaN = 10e500 - 10e400

  assert(NaN ~= NaN)
  assert(not (NaN == NaN))

  assert(not (NaN < NaN))
  assert(not (NaN <= NaN))
  assert(not (NaN > NaN))
  assert(not (NaN >= NaN))

  assert(not (0 == NaN))
  assert(not (0 < NaN))
  assert(not (0 <= NaN))
  assert(not (0 > NaN))
  assert(not (0 >= NaN))

  assert(not (NaN == 0))
  assert(not (NaN < 0))
  assert(not (NaN <= 0))
  assert(not (NaN > 0))
  assert(not (NaN >= 0))

  assert(if NaN < 0 then false else true)
  assert(if NaN <= 0 then false else true)
  assert(if NaN > 0 then false else true)
  assert(if NaN >= 0 then false else true)

  local a = {}
  assert(not pcall(function () a[NaN] = 1 end))
  assert(a[NaN] == nil)
  a[1] = 1
  assert(not pcall(function () a[NaN] = 1 end))
  assert(a[NaN] == nil)
end

-- extra NaN tests, hidden in a function
do
  function neq(a) return a ~= a end
  function eq(a) return a == a end
  function lt(a) return a < a end
  function le(a) return a <= a end
  function gt(a) return a > a end
  function ge(a) return a >= a end

  local NaN -- to avoid constant folding
  NaN = 10e500 - 10e400

  assert(neq(NaN))
  assert(not eq(NaN))
  assert(not lt(NaN))
  assert(not le(NaN))
  assert(not gt(NaN))
  assert(not ge(NaN))
end

-- require "checktable"
-- stat(a)

a = nil

-- testing implicit conversions

local a,b = '10', '20'
assert(a*b == 200 and a+b == 30 and a-b == -10 and a/b == 0.5 and -b == -20)
assert(a == '10' and b == '20')


math.randomseed(0)

local i = 0
local Max = 0
local Min = 2
repeat
  local t = math.random()
  Max = math.max(Max, t)
  Min = math.min(Min, t)
  i=i+1
  flag = eq(Max, 1, 0.001) and eq(Min, 0, 0.001)
until flag or i>10000
assert(0 <= Min and Max<1)
assert(flag);

for i=1,10 do
  local t = math.random(5)
  assert(1 <= t and t <= 5)
end

i = 0
Max = -200
Min = 200
repeat
  local t = math.random(-10,0)
  Max = math.max(Max, t)
  Min = math.min(Min, t)
  i=i+1
  flag = (Max == 0 and Min == -10)
until flag or i>10000
assert(-10 <= Min and Max<=0)
assert(flag);

assert(select(2, pcall(math.random, 1, 2, 3)):match("wrong number of arguments"))

-- argument count
function nothing() end

assert(pcall(math.abs) == false)
assert(pcall(function() return math.abs(nothing()) end) == false)

-- min/max
assert(math.min(1) == 1)
assert(math.min(1, 2) == 1)
assert(math.min(1, 2, -1) == -1)
assert(math.min(1, -1, 2) == -1)
assert(math.min(1, -1, 2, -2) == -2)
assert(math.max(1) == 1)
assert(math.max(1, 2) == 2)
assert(math.max(1, 2, -1) == 2)
assert(math.max(1, -1, 2) == 2)
assert(math.max(1, -1, 2, -2) == 2)

local ma, mb, mc, md

assert(pcall(function()
  ma = 1
  mb = -1
  mc = 2
  md = -2
end) == true)

-- min/max without contant-folding
assert(math.min(ma) == 1)
assert(math.min(ma, mc) == 1)
assert(math.min(ma, mc, mb) == -1)
assert(math.min(ma, mb, mc) == -1)
assert(math.min(ma, mb, mc, md) == -2)
assert(math.max(ma) == 1)
assert(math.max(ma, mc) == 2)
assert(math.max(ma, mc, mb) == 2)
assert(math.max(ma, mb, mc) == 2)
assert(math.max(ma, mb, mc, md) == 2)

local inf = math.huge * 2
local nan = 0 / 0

assert(math.min(nan, 2) ~= math.min(nan, 2))
assert(math.min(1, nan) == 1)
assert(math.max(nan, 2) ~= math.max(nan, 2))
assert(math.max(1, nan) == 1)

local function noinline(x, ...) local s, r = pcall(function(y) return y end, x) return r end

-- noise
assert(math.noise(0.5) == 0)
assert(math.noise(0.5, 0.5) == -0.25)
assert(math.noise(0.5, 0.5, -0.5) == 0.125)
assert(math.noise(455.7204209769105, 340.80410508750134, 121.80087666537628) == 0.5010709762573242)

assert(math.noise(noinline(0.5)) == 0)
assert(math.noise(noinline(0.5), 0.5) == -0.25)
assert(math.noise(noinline(0.5), 0.5, -0.5) == 0.125)
assert(math.noise(noinline(455.7204209769105), 340.80410508750134, 121.80087666537628) == 0.5010709762573242)

-- sign
assert(math.sign(0) == 0)
assert(math.sign(42) == 1)
assert(math.sign(-42) == -1)
assert(math.sign(inf) == 1)
assert(math.sign(-inf) == -1)
assert(math.sign(nan) == 0)

assert(math.sign(noinline(0)) == 0)
assert(math.sign(noinline(42)) == 1)
assert(math.sign(noinline(-42)) == -1)
assert(math.sign(noinline(inf)) == 1)
assert(math.sign(noinline(-inf)) == -1)
assert(math.sign(noinline(nan)) == 0)

-- clamp
assert(math.clamp(-1, 0, 1) == 0)
assert(math.clamp(0.5, 0, 1) == 0.5)
assert(math.clamp(2, 0, 1) == 1)
assert(math.clamp(4, 0, 0) == 0)

assert(math.clamp(noinline(-1), 0, 1) == 0)
assert(math.clamp(noinline(0.5), 0, 1) == 0.5)
assert(math.clamp(noinline(2), 0, 1) == 1)
assert(math.clamp(noinline(4), 0, 0) == 0)

-- round
assert(math.round(0) == 0)
assert(math.round(0.4) == 0)
assert(math.round(0.5) == 1)
assert(math.round(3.5) == 4)
assert(math.round(-0.4) == 0)
assert(math.round(-0.5) == -1)
assert(math.round(-3.5) == -4)
assert(math.round(math.huge) == math.huge)
assert(math.round(0.49999999999999994) == 0)
assert(math.round(-0.49999999999999994) == 0)
assert(1 / math.round(-0.0) == -math.huge)
assert(1 / math.round(-0.4) == -math.huge)
assert(1 / math.round(0.0) == math.huge)

assert(math.round(noinline(0)) == 0)
assert(math.round(noinline(0.4)) == 0)
assert(math.round(noinline(0.5)) == 1)
assert(math.round(noinline(3.5)) == 4)
assert(math.round(noinline(-0.4)) == 0)
assert(math.round(noinline(-0.5)) == -1)
assert(math.round(noinline(-3.5)) == -4)
assert(math.round(noinline(math.huge)) == math.huge)
assert(math.round(noinline(0.49999999999999994)) == 0)
assert(math.round(noinline(-0.49999999999999994)) == 0)
assert(1 / math.round(noinline(-0.0)) == -math.huge)
assert(1 / math.round(noinline(-0.4)) == -math.huge)
assert(1 / math.round(noinline(0.0)) == math.huge)

-- fmod
assert(math.fmod(3, 2) == 1)
assert(math.fmod(-3, 2) == -1)
assert(math.fmod(3, -2) == 1)
assert(math.fmod(-3, -2) == -1)

assert(math.fmod(noinline(3), 2) == 1)
assert(math.fmod(noinline(-3), 2) == -1)
assert(math.fmod(noinline(3), -2) == 1)
assert(math.fmod(noinline(-3), -2) == -1)

-- pow
assert(math.pow(2, 0) == 1)
assert(math.pow(2, 2) == 4)
assert(math.pow(4, 0.5) == 2)
assert(math.pow(-2, 2) == 4)

assert(math.pow(noinline(2), 0) == 1)
assert(math.pow(noinline(2), 2) == 4)
assert(math.pow(noinline(4), 0.5) == 2)
assert(math.pow(noinline(-2), 2) == 4)

-- map
assert(math.map(0, -1, 1, 0, 2) == 1)
assert(math.map(1, 1, 4, 0, 2) == 0)
assert(math.map(2.5, 1, 4, 0, 2) == 1)
assert(math.map(4, 1, 4, 0, 2) == 2)
assert(math.map(1, 1, 4, 2, 0) == 2)
assert(math.map(2.5, 1, 4, 2, 0) == 1)
assert(math.map(4, 1, 4, 2, 0) == 0)
assert(math.map(1, 4, 1, 2, 0) == 0)
assert(math.map(2.5, 4, 1, 2, 0) == 1)
assert(math.map(4, 4, 1, 2, 0) == 2)
assert(math.map(-8, 0, 4, 0, 2) == -4)
assert(math.map(16, 0, 4, 0, 2) == 8)

-- lerp basics
assert(math.lerp(1, 5, 0) == 1)
assert(math.lerp(1, 5, 1) == 5)
assert(math.lerp(1, 5, 0.5) == 3)
assert(math.lerp(1, 5, 1.5) == 7)
assert(math.lerp(1, 5, -0.5) == -1)
assert(math.lerp(1, 5, noinline(0.5)) == 3)

-- lerp properties
local sq2, sq3 = math.sqrt(2), math.sqrt(3)
assert(math.lerp(sq2, sq3, 0) == sq2) -- exact at 0
assert(math.lerp(sq2, sq3, 1) == sq3) -- exact at 1
assert(math.lerp(-sq3, sq2, 1) == sq2) -- exact at 1 (fails for a + t*(b-a))
assert(math.lerp(sq2, sq2, sq2 / 2) <= math.lerp(sq2, sq2, 1)) -- monotonic (fails for a*t + b*(1-t))
assert(math.lerp(-sq3, sq2, 1) <= math.sqrt(2)) -- bounded (fails for a + t*(b-a))
assert(math.lerp(sq2, sq2, sq2 / 2) == sq2) -- consistent (fails for a*t + b*(1-t))

assert(tostring(math.pow(-2, 0.5)) == "nan")

-- math constants
assert(math.pi * 2 == math.tau)
assert(math.sqrt(2) == math.sqrt2)
assert(math.exp(1) == math.e)
assert(((1 + math.sqrt(5)) / 2) == math.phi)
assert(math.nan ~= math.nan)
assert(math.isnan(math.nan))

-- isnan, isinf, isfinite
assert(math.isnan(0/0))
assert(math.isnan(10) == false)
assert(math.isnan(math.huge) == false)
assert(math.isnan(noinline(0/0)))
assert(math.isnan(noinline(10)) == false)
assert(math.isnan(noinline(math.huge)) == false)

assert(math.isinf(math.huge))
assert(math.isinf(-math.huge))
assert(math.isinf(10) == false)
assert(math.isinf(0/0) == false)
assert(math.isinf(noinline(math.huge)))
assert(math.isinf(noinline(-math.huge)))
assert(math.isinf(noinline(10)) == false)
assert(math.isinf(noinline(0/0)) == false)

assert(math.isfinite(math.huge) == false)
assert(math.isfinite(-math.huge) == false)
assert(math.isfinite(0/0) == false)
assert(math.isfinite(123.45))
assert(math.isfinite(noinline(math.huge)) == false)
assert(math.isfinite(noinline(-math.huge)) == false)
assert(math.isfinite(noinline(0/0)) == false)
assert(math.isfinite(noinline(123.45)))

-- test that fastcalls return correct number of results
assert(select('#', math.floor(1.4)) == 1)
assert(select('#', math.ceil(1.6)) == 1)
assert(select('#', math.sqrt(9)) == 1)
assert(select('#', math.deg(9)) == 1)
assert(select('#', math.rad(9)) == 1)
assert(select('#', math.sin(1.5)) == 1)
assert(select('#', math.atan2(1.5, 0.5)) == 1)
assert(select('#', math.modf(1.5)) == 2)
assert(select('#', math.frexp(1.5)) == 2)

-- test that fastcalls that return variadic results return them correctly in variadic position
assert(select(1, math.modf(1.5)) == 1)
assert(select(2, math.modf(1.5)) == 0.5)
assert(select(1, math.frexp(1.5)) == 0.75)
assert(select(2, math.frexp(1.5)) == 1)

-- most of the tests above go through fastcall path
-- to make sure the basic implementations are also correct we test these functions with string->number coercions
assert(math.abs("-4") == 4)
assert(math.acos("1") == 0)
assert(math.asin("0") == 0)
assert(math.atan2("0", "0") == 0)
assert(math.atan("0") == 0)
assert(math.ceil("1.5") == 2)
assert(math.cosh("0") == 1)
assert(math.cos("0") == 1)
assert(math.deg("0") == 0)
assert(math.exp("0") == 1)
assert(math.floor("1.5") == 1)
assert(math.fmod("1.5", 1) == 0.5)
local v,e = math.frexp("1.5")
assert(v == 0.75 and e == 1)
assert(math.ldexp("0.75", 1) == 1.5)
assert(math.log10("10") == 1)
assert(math.log("0") == -inf)
assert(math.log("8", 2) == 3)
assert(math.log("10", 10) == 1)
assert(math.log("16", 4) == 2)
assert(math.max("1", 2) == 2)
assert(math.max(2, "1") == 2)
assert(math.max(1, 2, "3") == 3)
assert(math.min("1", 2) == 1)
assert(math.min(2, "1") == 1)
assert(math.min(1, 2, "3") == 1)
local v,f = math.modf("1.5")
assert(v == 1 and f == 0.5)
assert(math.pow("2", 2) == 4)
assert(math.rad("0") == 0)
assert(math.sinh("0") == 0)
assert(math.sin("0") == 0)
assert(math.sqrt("4") == 2)
assert(math.tanh("0") == 0)
assert(math.tan("0") == 0)
assert(math.clamp("0", 2, 3) == 2)
assert(math.clamp("4", 2, 3) == 3)
assert(math.sign("2") == 1)
assert(math.sign("-2") == -1)
assert(math.sign("0") == 0)
assert(math.round("1.8") == 2)
assert(math.lerp("1", "5", 0.5) == 3)
assert(math.isnan("123.45") == false)
assert(math.isinf("123.45") == false)
assert(math.isfinite("123.45") == true)

return('OK')

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
local function checkerror (msg, f, ...)
  local s, err = pcall(f, ...)
  assert(not s and string.find(err, msg))
end

print("testing move")

local maxI = 2147483647
local minI = -2147483648

-- testing move
do

  checkerror("table expected", table.move, 1, 2, 3, 4)
  checkerror("table expected", table.move, {}, 2, 3, 4, "foo")

  local function eqT (a, b)
    for k, v in pairs(a) do assert(b[k] == v) end 
    for k, v in pairs(b) do assert(a[k] == v) end 
  end

  local a = table.move({10,20,30}, 1, 3, 2)  -- move forward
  eqT(a, {10,10,20,30})

  -- move forward with overlap of 1
  a = table.move({10, 20, 30}, 1, 3, 3)
  eqT(a, {10, 20, 10, 20, 30})

  -- moving to the same table (not being explicit about it)
  a = {10, 20, 30, 40}
  table.move(a, 1, 4, 2, a)
  eqT(a, {10, 10, 20, 30, 40})

  a = table.move({10,20,30}, 2, 3, 1)   -- move backward
  eqT(a, {20,30,30})

  a = {}   -- move to new table
  assert(table.move({10,20,30}, 1, 3, 1, a) == a)
  eqT(a, {10,20,30})

  a = {}
  assert(table.move({10,20,30}, 1, 0, 3, a) == a)  -- empty move (no move)
  eqT(a, {})

  a = table.move({10,20,30}, 1, 10, 1)   -- move to the same place
  eqT(a, {10,20,30})

  -- moving on the fringes
  a = table.move({[maxI - 2] = 1, [maxI - 1] = 2, [maxI] = 3},
                 maxI - 2, maxI, -10, {})
  eqT(a, {[-10] = 1, [-9] = 2, [-8] = 3})

  a = table.move({[minI] = 1, [minI + 1] = 2, [minI + 2] = 3},
                 minI, minI + 2, -10, {})
  eqT(a, {[-10] = 1, [-9] = 2, [-8] = 3})

  a = table.move({45}, 1, 1, maxI)
  eqT(a, {45, [maxI] = 45})

  a = table.move({[maxI] = 100}, maxI, maxI, minI)
  eqT(a, {[minI] = 100, [maxI] = 100})

  a = table.move({[minI] = 100}, minI, minI, maxI)
  eqT(a, {[minI] = 100, [maxI] = 100})

  -- moving small amount of elements (array/hash) using a wide range
  a = {}
  table.move({1, 2, 3, 4, 5}, -100000000, 100000000, -100000000, a)
  eqT(a, {1, 2, 3, 4, 5})

  a = {}
  table.move({1, 2}, -100000000, 100000000, 0, a)
  eqT(a, {[100000001] = 1, [100000002] = 2})

  -- hash part copy
  a = {}
  table.move({[-1000000] = 1, [-100] = 2, [100] = 3, [100000] = 4}, -100000000, 100000000, 0, a)
  eqT(a, {[99000000] = 1, [99999900] = 2, [100000100] = 3, [100100000] = 4})

  -- precise hash part bounds
  a = {}
  table.move({[-100000000 - 1] = -1, [-100000000] = 1, [-100] = 2, [100] = 3, [100000000] = 4, [100000000 + 1] = -1}, -100000000, 100000000, 0, a)
  eqT(a, {[0] = 1, [99999900] = 2, [100000100] = 3, [200000000] = 4})

  -- no integer undeflow in corner hash part case
  a = {}
  table.move({[minI] = 100, [-100] = 2}, minI, minI + 100000000, minI, a)
  eqT(a, {[minI] = 100})

  -- hash part skips array slice
  a = {}
  table.move({[-1] = 1, [0] = 2, [1] = 3, [2] = 4}, -1, 3, 1, a)
  eqT(a, {[1] = 1, [2] = 2, [3] = 3, [4] = 4})

  a = {}
  table.move({[-1] = 1, [0] = 2, [1] = 3, [2] = 4, [10] = 5, [100] = 6, [1000] = 7}, -1, 3, 1, a)
  eqT(a, {[1] = 1, [2] = 2, [3] = 3, [4] = 4})

  -- moving ranges containing nil values into tables with values
  a = {1, 2, 3, 4, 5}
  table.move({10}, 1, 3, 2, a)
  eqT(a, {1, 10, nil, nil, 5})

  a = {1, 2, 3, 4, 5}
  table.move({10}, -1, 1, 2, a)
  eqT(a, {1, nil, nil, 10, 5})

  a = {[-1000] = 1, [1000] = 2, [1] = 3}
  table.move({10}, -1000, 1000, -1000, a)
  eqT(a, {10})

  -- sparse moves only consider numeric integer keys
  a = {}
  table.move({["0"] = "string key"}, -100, 100, -100, a)
  eqT(a, {})

  a = {["0"] = "keep", [0] = "clear"}
  table.move({}, -100, 100, -100, a)
  eqT(a, {["0"] = "keep"})

  -- sparse moves within the same table preserve the source before clearing overlapping destinations
  a = {[-100] = "left", [20] = "hole", [100] = "right", [500] = "outside"}
  table.move(a, -100, 100, -99, a)
  eqT(a, {[-100] = "left", [-99] = "left", [21] = "hole", [101] = "right", [500] = "outside"})

  -- destination array growth must not hide a sparse move
  a = {1, 2, 3}
  table.move({[1] = "first", [10000000] = "last"}, 1, 10000000, 2, a)
  eqT(a, {1, "first", [10000001] = "last"})

  -- a huge sparse move starting at destination index 1 must not allocate the full range
  a = {}
  table.move({[1] = "first", [10000000] = "last"}, 1, 10000000, 1, a)
  eqT(a, {[1] = "first", [10000000] = "last"})

  -- sparse moving on the fringes
  a = table.move({[maxI - 100] = 1, [maxI - 50] = 2, [maxI] = 3},
                 maxI - 100, maxI, -100, {})
  eqT(a, {[-100] = 1, [-50] = 2, [0] = 3})

  a = table.move({[minI] = 1, [minI + 50] = 2, [minI + 100] = 3},
                 minI, minI + 100, -100, {})
  eqT(a, {[-100] = 1, [-50] = 2, [0] = 3})

  a = table.move({[-100] = 1, [-50] = 2, [0] = 3},
                 -100, 0, maxI - 100, {})
  eqT(a, {[maxI - 100] = 1, [maxI - 50] = 2, [maxI] = 3})

  a = table.move({[-100] = 1, [-50] = 2, [0] = 3},
                 -100, 0, minI, {})
  eqT(a, {[minI] = 1, [minI + 50] = 2, [minI + 100] = 3})
end

checkerror("too many", table.move, {}, 0, maxI, 1)
checkerror("too many", table.move, {}, -1, maxI - 1, 1)
checkerror("too many", table.move, {}, minI, -1, 1)
checkerror("too many", table.move, {}, minI, maxI, 1)
checkerror("wrap around", table.move, {}, 1, maxI, 2)
checkerror("wrap around", table.move, {}, 1, 2, maxI)
checkerror("wrap around", table.move, {}, minI, -2, 2)
checkerror("table overflow", table.move, {}, 1, maxI, 1)
checkerror("table overflow", table.move, {1}, 1, maxI, 1, {})
checkerror("table overflow", table.move, {}, 1, maxI, 1, {[minI] = 1})

checkerror("readonly", table.move, table.freeze({}), 1, 1, 1)

return"OK"

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print("testing native code generation")

assert((function(x, y)
  -- trigger a linear sequence
  local t1 = x + 2
  local t2 = x - 7

  local a = x * 10
  local b = a + 1
  a = y -- update 'a' version
  local t = {} -- call to allocate table forces a spill
  local c = x * 10
  return c, b, t, t1, t2
end)(5, 10) == 50)

assert((function(x)
  local oops -- split to prevent inlining
  function oops()
  end

  -- x is checked to be a number here; we can not execute a reentry from oops() because optimizer assumes this holds until return
  local y = math.abs(x)
  oops()
  return y * x
end)("42") == 1764)

local function fuzzfail1(...)
  repeat
    _ = nil
  until not {}
  for _ in ... do
    for l0=_,_ do
    end
    return
  end
end

local function fuzzfail2()
  local _
  do
    repeat
      _ = typeof(_),{_=_,}
      _ = _(_._)
    until _
  end
end

assert(pcall(fuzzfail2) == false)

local function fuzzfail3()
  function _(...)
    _({_,_,true,},{...,},_,not _)
  end
  _()
end

assert(pcall(fuzzfail3) == false)

local function fuzzfail4()
  local _ = setmetatable({},setmetatable({_=_,},_))
  return _(_:_())
end

assert(pcall(fuzzfail4) == false)

local function fuzzfail5()
  local _ = bit32.band
  _(_(_,0),_)
  _(_,_)
end

assert(pcall(fuzzfail5) == false)

local function fuzzfail6(_)
  return bit32.extract(_,671088640,_)
end

assert(pcall(fuzzfail6, 1) == false)

local function fuzzfail7(_)
  return bit32.extract(_,_,671088640)
end

assert(pcall(fuzzfail7, 1) == false)

local function fuzzfail8(...)
  local _ = _,_
  _.n0,_,_,_,_,_,_,_,_._,_,_,_[...],_,_,_ = nil
  _,n0,_,_,_,_,_,_,_,_,l0,_,_,_,_ = nil
  function _()
  end
  _._,_,_,_,_,_,_,_,_,_,_[...],_,n0[l0],_ = nil
  _[...],_,_,_,_,_,_,_,_()[_],_,_,_,_,_ = _(),...
end

assert(pcall(fuzzfail8) == false)

local function fuzzfail9()
  local _ = bit32.bor
  local x = _(_(_,_),_(_,_),_(-16834560,_),_(_(- _,-2130706432)),- _),_(_(_,_),_(-16834560,-2130706432))
end

assert(pcall(fuzzfail9) == false)

local function fuzzfail10()
  local _
  _ = false,if _ then _ else _
  _ = not _
  l0,_[l0] = not _
end

assert(pcall(fuzzfail10) == false)

local function fuzzfail11(x, ...)
  return bit32.arshift(bit32.bnot(x),(...))
end

assert(fuzzfail11(0xffff0000, 8) == 0xff)

local function fuzzfail12()
  _,_,_,_,_,_,_,_ = not _, not _, not _, not _, not _, not _, not _, not _
end

assert(pcall(fuzzfail12) == true)

local function fuzzfail13()
  _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_ = not _, not _, not _, not _, not _, not _, not _, not _, not _, not _, not _, not _, not _, not _, not _, not _
end

assert(pcall(fuzzfail13) == true)

local function fuzzfail14()
  for l0=771751936,_ do
    for l0=771751936,0 do
      while 538970624 do
      end
    end
  end
end

assert(pcall(fuzzfail14) == false)

local function fuzzfail15()
  local a
  if a then
    repeat until a
  else
    local b = `{a}`
    a = nil
  end
end

assert(pcall(fuzzfail15) == true)

local function fuzzfail16()
  _ = {[{[2]=77,_=_,[2]=_,}]=not _,}
  _ = {77,[2]=11008,[2]=_,[0]=_,}
end

assert(pcall(fuzzfail16) == true)

local function fuzzfail17()
  return bit32.extract(1293942816,1293942816)
end

assert(pcall(fuzzfail17) == false)

local function fuzzfail18()
  return bit32.extract(7890276,0)
end

assert(pcall(fuzzfail18) == true)
assert(fuzzfail18() == 0)

local function fuzzfail19()
  local _ = 2
  _ += _
  _ = _,_ >= _,{_ >= _,_ >= _,_(),}

  local _ = 2
  do
    _ = assert({n0=_,_,n0=_,}),{_={_[_()],},_,}
  end
end

assert(pcall(fuzzfail19) == false)

local function fuzzfail20()
  assert(true)
  assert(false,(_),true)
  _ = nil
end

assert(pcall(fuzzfail20) == false)

local function fuzzfail21(...)
  local _ = assert,_
  if _ then else return _ / _ end
  _(_)
  _(_,_)
  assert(...,_)
  _((not _),_)
  _(true,_ / _)
  _(_,_())
  return _
end

assert(pcall(fuzzfail21) == false)

local function fuzzfail22(...)
  local _ = {false,},true,...,l0
  while _ do
  _ = true,{unpack(0,_),},l0
  _.n126 = nil
  _ = {not _,_=not _,n0=_,_,n0=not _,},_ < _
  return _ > _
  end
  return `""`
end

assert(pcall(fuzzfail22) == false)

local function fuzzfail23(...)
  local _ = {false,},_,...,l0
  while _ do
  _ = true,{unpack(_),},l0
  _ = {{[_]=nil,_=not _,_,true,_=nil,},not _,not _,_,bxor=- _,}
  do end
  break
  end
  do end
  local _ = _,true
  do end
  local _ = _,true
end

assert(pcall(fuzzfail23) == false)

local function fuzzfail24(...)
  local _ = l4
  repeat
  local function l0()
  end
  until (...)[_][_]:n16((_),_,l4,bit32.btest(0,_,_,_) / bit32.btest(0,_,_,_)(_,_,_,0,((_)),_))
  do end
end

assert(pcall(fuzzfail24) == false)

local function fuzzfail25(...)
  local _ = fill
  while {[_ + _]={[bit32.bxor(65535,65535,_)]=bit32.bxor(-1610607103,65535,65535,_),},_=bit32.bxor(-1610607103,65535,65535,_),[538973697]=_,[_]=_,} do
  end
end

assert(pcall(fuzzfail25) == false)

local function fuzzfail26(...)
  local loops = 10
  for l0 in pcall,function<A...>(...):any
      for _ in xpcall,_,_,_ do
      end
      function _():any
      end
      l0,l0._G,l0 = _,_
    end do
    function _<Q...>():any
      l0,l0 = 0,{}
      _()
    end

    loops -= 1
    if loops == 0 then break end
  end
  return true
end

assert(pcall(fuzzfail26))

local function fuzzfail27(...)
  for _ = 1,67 do
    assert(_, _ .. _ or _, {x=_ .. _ // _ .. _ or _ .. _,})
  end
end

assert(pcall(fuzzfail27))

local function fuzzfail28(...)
  _,_.n0,_,_,_[_ // _],_[_ + _ % _],_,_,_,_,l255,_,_,_,_,_,_,_,_,_[_],_,_,_ = table.insert("")
  _,_.n0,_,_,_[_ // _],_[_ + _ % _],_,_,_,_,l255,_,_,_,_,_,_,_,_,_[_],_,_,_ = table.insert("")
end

assert(pcall(fuzzfail28) == false)

local function fuzzfail29(...)
  return (vector.create(335572085, 4, 5) // 2) == ...
end

assert(fuzzfail29() == false)

local function fuzzfail30(a4, a5, a6)
  for v7 = 0, 4 do
    const v10 = v9 .. v9
    array = v10
    local v11 = not v10
    local v12 = v10 % v10
    v9 = self
  end
end

assert(pcall(fuzzfail30) == false)

local function cmpanyeffects()
    local function f3() C6[nil] = 1 end
    local v10 = setmetatable({}, { __eq = f3 })
    for _ = 0, 4 do local b = buffer.create(60) end
    local v14 = v10 == v10
end

assert(pcall(cmpanyeffects) == false)

local function fuzzfail31()
  for _, v in {} do end
  bit32.bnot(1e308)
  bit32.arshift(1e308, 1e308)
end

assert(pcall(fuzzfail31) == true)

local function fuzzfail32()
    if type(table) == "table" then
        for _, v1 in table do end
    end
    local v4 = 10
    v4 = v4 .. 2
    local v7 = buffer.create(13)
    local v10 = buffer.create(50)
    buffer.writef32(v10, 0, -1.4967669563608148e+308)
    buffer.writeu16(v7, 0, v4)
end

assert(pcall(fuzzfail32) == true)

local function arraySizeInv1()
  local t = {1, 2, nil, nil, nil, nil, nil, nil, nil, true}

  table.insert(t, 3)

  return t[10]
end

assert(arraySizeInv1() == true)

local function arraySizeInv2()
  local t = {1, 2, nil, nil, nil, nil, nil, nil, nil, true}

  local u = {a = t}
  table.insert(u.a, 3) -- aliased modifiction of 't' register through other value

  return t[10]
end

assert(arraySizeInv2() == true)

local function nilInvalidatesSlot()
  local function tabs()
    local t = { x=1, y=2, z=3 }
    setmetatable(t, { __index = function(t, k) return 42 end })
    return t, t
  end

  local t1, t2 = tabs()

  for i=1,2 do
    local a = t1.x
    t2.x = nil
    local b = t1.x
    t2.x = 1
    assert(a == 1 and b == 42)
  end
end

nilInvalidatesSlot()

local function arraySizeOpt1(a)
  a[1] += 2
  a[1] *= 3

  table.insert(a, 3)
  table.insert(a, 4)
  table.insert(a, 5)
  table.insert(a, 6)

  a[1] += 4
  a[1] *= 5

  return a[1] + a[5]
end

assert(arraySizeOpt1({1}) == 71)

local function arraySizeOpt2(a, i)
  a[i] += 2
  a[i] *= 3

  table.insert(a, 3)
  table.insert(a, 4)
  table.insert(a, 5)
  table.insert(a, 6)

  a[i] += 4
  a[i] *= 5

  return a[i] + a[5]
end

assert(arraySizeOpt2({1}, 1) == 71)

function deadLoopBody(n)
  local r = 0
  if n and false then
    for i = 1, n do
      r += 1
    end
  end
  return r
end

assert(deadLoopBody(5) == 0)

function arrayIndexingSpecialNumbers1(a, b, c)
  local arr = table.create(100000)
  arr[a] = 9
  arr[b-1] = 80
  arr[b] = 700
  arr[b+1] = 6000
  arr[c-1] = 50000
  arr[c] = 400000
  arr[c+1] = 3000000

  return arr[1] + arr[255] + arr[256] + arr[257] + arr[65535] + arr[65536] + arr[65537]
end

assert(arrayIndexingSpecialNumbers1(1, 256, 65536) == 3456789)

function loopIteratorProtocol(a, t)
  local sum = 0

  do
    local a, b, c, d, e, f, g = {}, {}, {}, {}, {}, {}, {}
  end

  for k, v in ipairs(t) do
    if k == 10 then sum += math.abs('-8') end

    sum += k
  end

  return sum
end

assert(loopIteratorProtocol(0, table.create(100, 5)) == 5058)

function valueTrackingIssue1()
  local b = buffer.create(1)
  buffer.writeu8(b, 0, 0)
  local v1

  local function closure()
    assert(type(b) == "buffer") -- b is the first upvalue
    v1 = nil -- v1 is the second upvalue

    -- prevent inlining
    for i = 1, 100 do print(`{b} is {b}`) end
  end

  closure()
end

valueTrackingIssue1()

local function vec3compsum(a: vector)
  return a.X + a.Y + a.Z
end

assert(vec3compsum(vector.create(1, 2, 4)) == 7.0)

local function vec3add(a: vector, b: vector) return a + b end
local function vec3sub(a: vector, b: vector) return a - b end
local function vec3mul(a: vector, b: vector) return a * b end
local function vec3div(a: vector, b: vector) return a / b end
local function vec3neg(a: vector) return -a end

assert(vec3add(vector.create(10, 20, 40), vector.create(1, 0, 2)) == vector.create(11, 20, 42))
assert(vec3sub(vector.create(10, 20, 40), vector.create(1, 0, 2)) == vector.create(9, 20, 38))
assert(vec3mul(vector.create(10, 20, 40), vector.create(1, 0, 2)) == vector.create(10, 0, 80))
assert(vec3div(vector.create(10, 20, 40), vector.create(1, 0, 2)) == vector.create(10, math.huge, 20))
assert(vec3neg(vector.create(10, 20, 40)) == vector.create(-10, -20, -40))

local function vec3mulnum(a: vector, b: number) return a * b end
local function vec3mulconst(a: vector) return a * 4 end

assert(vec3mulnum(vector.create(10, 20, 40), 4) == vector.create(40, 80, 160))
assert(vec3mulconst(vector.create(10, 20, 40), 4) == vector.create(40, 80, 160))

local function bufferbounds(zero)
  local b1 = buffer.create(1)
  local b2 = buffer.create(2)
  local b4 = buffer.create(4)
  local b8 = buffer.create(8)
  local b10 = buffer.create(10)

  -- only one valid position and size for a 1 byte buffer
  buffer.writei8(b1, zero + 0, buffer.readi8(b1, zero + 0))
  buffer.writeu8(b1, zero + 0, buffer.readu8(b1, zero + 0))

  -- 2 byte buffer
  buffer.writei8(b2, zero + 0, buffer.readi8(b2, zero + 0))
  buffer.writeu8(b2, zero + 0, buffer.readu8(b2, zero + 0))
  buffer.writei8(b2, zero + 1, buffer.readi8(b2, zero + 1))
  buffer.writeu8(b2, zero + 1, buffer.readu8(b2, zero + 1))
  buffer.writei16(b2, zero + 0, buffer.readi16(b2, zero + 0))
  buffer.writeu16(b2, zero + 0, buffer.readu16(b2, zero + 0))

  -- 4 byte buffer
  buffer.writei8(b4, zero + 0, buffer.readi8(b4, zero + 0))
  buffer.writeu8(b4, zero + 0, buffer.readu8(b4, zero + 0))
  buffer.writei8(b4, zero + 3, buffer.readi8(b4, zero + 3))
  buffer.writeu8(b4, zero + 3, buffer.readu8(b4, zero + 3))
  buffer.writei16(b4, zero + 0, buffer.readi16(b4, zero + 0))
  buffer.writeu16(b4, zero + 0, buffer.readu16(b4, zero + 0))
  buffer.writei16(b4, zero + 2, buffer.readi16(b4, zero + 2))
  buffer.writeu16(b4, zero + 2, buffer.readu16(b4, zero + 2))
  buffer.writei32(b4, zero + 0, buffer.readi32(b4, zero + 0))
  buffer.writeu32(b4, zero + 0, buffer.readu32(b4, zero + 0))
  buffer.writef32(b4, zero + 0, buffer.readf32(b4, zero + 0))

  -- 8 byte buffer
  buffer.writei8(b8, zero + 0, buffer.readi8(b8, zero + 0))
  buffer.writeu8(b8, zero + 0, buffer.readu8(b8, zero + 0))
  buffer.writei8(b8, zero + 7, buffer.readi8(b8, zero + 7))
  buffer.writeu8(b8, zero + 7, buffer.readu8(b8, zero + 7))
  buffer.writei16(b8, zero + 0, buffer.readi16(b8, zero + 0))
  buffer.writeu16(b8, zero + 0, buffer.readu16(b8, zero + 0))
  buffer.writei16(b8, zero + 6, buffer.readi16(b8, zero + 6))
  buffer.writeu16(b8, zero + 6, buffer.readu16(b8, zero + 6))
  buffer.writei32(b8, zero + 0, buffer.readi32(b8, zero + 0))
  buffer.writeu32(b8, zero + 0, buffer.readu32(b8, zero + 0))
  buffer.writef32(b8, zero + 0, buffer.readf32(b8, zero + 0))
  buffer.writei32(b8, zero + 4, buffer.readi32(b8, zero + 4))
  buffer.writeu32(b8, zero + 4, buffer.readu32(b8, zero + 4))
  buffer.writef32(b8, zero + 4, buffer.readf32(b8, zero + 4))
  buffer.writef64(b8, zero + 0, buffer.readf64(b8, zero + 0))

  -- 'any' size buffer
  buffer.writei8(b10, zero + 0, buffer.readi8(b10, zero + 0))
  buffer.writeu8(b10, zero + 0, buffer.readu8(b10, zero + 0))
  buffer.writei8(b10, zero + 9, buffer.readi8(b10, zero + 9))
  buffer.writeu8(b10, zero + 9, buffer.readu8(b10, zero + 9))
  buffer.writei16(b10, zero + 0, buffer.readi16(b10, zero + 0))
  buffer.writeu16(b10, zero + 0, buffer.readu16(b10, zero + 0))
  buffer.writei16(b10, zero + 8, buffer.readi16(b10, zero + 8))
  buffer.writeu16(b10, zero + 8, buffer.readu16(b10, zero + 8))
  buffer.writei32(b10, zero + 0, buffer.readi32(b10, zero + 0))
  buffer.writeu32(b10, zero + 0, buffer.readu32(b10, zero + 0))
  buffer.writef32(b10, zero + 0, buffer.readf32(b10, zero + 0))
  buffer.writei32(b10, zero + 6, buffer.readi32(b10, zero + 6))
  buffer.writeu32(b10, zero + 6, buffer.readu32(b10, zero + 6))
  buffer.writef32(b10, zero + 6, buffer.readf32(b10, zero + 6))
  buffer.writef64(b10, zero + 0, buffer.readf64(b10, zero + 0))
  buffer.writef64(b10, zero + 2, buffer.readf64(b10, zero + 2))

  assert(is_native())
end

bufferbounds(0)

local function bufferboundsmerge1(b12: buffer, a: number, ...)
  local r1 = buffer.readi32(b12, a + 8) + buffer.readi32(b12, a + 4) + buffer.readi32(b12, a + 0)
  assert(r1 == 0)

  assert(is_native())
end

bufferboundsmerge1(buffer.create(12), 0)

-- stress tests for CHECK_BUFFER_LEN constant-offset path at exact buffer boundaries
-- all offsets are constant literals so they hit the constant-offset lowering (not the dynamic path)
local function bufferbounds_const_boundary()
  -- 1-byte ops at exact boundary
  local b1 = buffer.create(1)
  buffer.writei8(b1, 0, 42)
  assert(buffer.readi8(b1, 0) == 42)
  buffer.writeu8(b1, 0, 200)
  assert(buffer.readu8(b1, 0) == 200)

  -- 2-byte ops at exact boundary
  local b2 = buffer.create(2)
  buffer.writei16(b2, 0, 1000)
  assert(buffer.readi16(b2, 0) == 1000)
  buffer.writeu16(b2, 0, 60000)
  assert(buffer.readu16(b2, 0) == 60000)

  -- 4-byte ops at exact boundary: offset 0 in 4-byte buffer
  local b4 = buffer.create(4)
  buffer.writei32(b4, 0, 100000)
  assert(buffer.readi32(b4, 0) == 100000)
  buffer.writeu32(b4, 0, 3000000000)
  assert(buffer.readu32(b4, 0) == 3000000000)
  buffer.writef32(b4, 0, 3.14)
  assert(math.abs(buffer.readf32(b4, 0) - 3.14) < 0.001)

  -- 4-byte ops at end of 8-byte buffer: offset 4 + size 4 == 8
  local b8a = buffer.create(8)
  buffer.writei32(b8a, 4, -999)
  assert(buffer.readi32(b8a, 4) == -999)
  buffer.writef32(b8a, 4, 2.718)
  assert(math.abs(buffer.readf32(b8a, 4) - 2.718) < 0.001)

  -- 8-byte ops at exact boundary: offset 0 in 8-byte buffer
  local b8b = buffer.create(8)
  buffer.writef64(b8b, 0, 1.23456789012345)
  assert(buffer.readf64(b8b, 0) == 1.23456789012345)

  -- 8-byte ops at end of 16-byte buffer: offset 8 + size 8 == 16
  local b16 = buffer.create(16)
  buffer.writef64(b16, 0, 1.0)
  buffer.writef64(b16, 8, 2.0)
  assert(buffer.readf64(b16, 0) == 1.0)
  assert(buffer.readf64(b16, 8) == 2.0)

  -- mixed sizes each at exact boundary of their own buffer
  local b1x = buffer.create(1)
  buffer.writei8(b1x, 0, 77)        -- offset 0 + 1 == 1
  assert(buffer.readi8(b1x, 0) == 77)

  local b9 = buffer.create(9)
  buffer.writei8(b9, 8, 55)         -- offset 8 + 1 == 9
  assert(buffer.readi8(b9, 8) == 55)

  local b15 = buffer.create(15)
  buffer.writef64(b15, 7, 9.99)     -- offset 7 + 8 == 15
  assert(buffer.readf64(b15, 7) == 9.99)
  buffer.writei32(b15, 11, 567890)  -- offset 11 + 4 == 15
  assert(buffer.readi32(b15, 11) == 567890)
  buffer.writei16(b15, 13, 1234)    -- offset 13 + 2 == 15
  assert(buffer.readi16(b15, 13) == 1234)

  -- range merging stress: multiple constant-offset accesses filling buffer exactly
  -- write at offsets 8, 0, 4 (out of order) in a 12-byte buffer to provoke negative minOffset
  local b12 = buffer.create(12)
  buffer.writei32(b12, 8, 30)
  buffer.writei32(b12, 0, 10)
  buffer.writei32(b12, 4, 20)
  assert(buffer.readi32(b12, 0) == 10)
  assert(buffer.readi32(b12, 4) == 20)
  assert(buffer.readi32(b12, 8) == 30)

  assert(is_native())
end

bufferbounds_const_boundary()

function deadStoreChecks1()
  local a = 1.0
  local b = 0.0

  local function update()
    b += a
    for i = 1, 100 do print(`{b} is {b}`) end
  end

  update()
  a = 10
  update()
  a = 100
  update()

  return b
end

assert(deadStoreChecks1() == 111)

local function extramath1(a)
  return type(math.sign(a))
end

assert(extramath1(2) == "number")
assert(extramath1("2") == "number")

local function extramath2(a)
  return type(math.modf(a))
end

assert(extramath2(2) == "number")
assert(extramath2("2") == "number")

local function extramath3(a)
  local b, c = math.modf(a)
  return type(c)
end

assert(extramath3(2) == "number")
assert(extramath3("2") == "number")

local function scopedrestorefailurea(format: string, b: buffer): (string, buffer)
  local H1F, H2F, H3F, H4F = buffer.readu32(b, 0), buffer.readu32(b, 8), buffer.readu32(b, 16), buffer.readu32(b, 24)
  local H5F, H6F, _, _ = buffer.readu32(b, 32), buffer.readu32(b, 40), buffer.readu32(b, 48), buffer.readu32(b, 56)
  local H1B, H2B, H3B, H4B = buffer.readu32(b, 4), buffer.readu32(b, 12), buffer.readu32(b, 20), buffer.readu32(b, 28)
  local H5B, H6B, _, _ = buffer.readu32(b, 36), buffer.readu32(b, 44), buffer.readu32(b, 52), buffer.readu32(b, 60)

  return string.format(format, H1F, H1B, H2F, H2B, H3F, H3B, H4F, H4B, H5F, H5B, H6F, H6B), b
end

local function scopedrestorefailureb()
  local data = buffer.create(64)
  buffer.fill(data, 0, 0x12, 64)
  assert(scopedrestorefailurea(string.rep("%08x", 12), data) == string.rep("12", 48))
end

scopedrestorefailureb()

local function slotcachelimit1()
  local tbl = {
    f1 = function() return 1 end,
    f2 = function() return 2 end,
    f3 = function() return 3 end,
    f4 = function() return 4 end,
    f5 = function() return 5 end,
    f6 = function() return 6 end,
    f7 = function() return 7 end,
    f8 = function() return 8 end,
    f9 = function() return 9 end,
    f10 = function() return 10 end,
    f11 = function() return 11 end,
    f12 = function() return 12 end,
    f13 = function() return 13 end,
    f14 = function() return 14 end,
    f15 = function() return 15 end,
    f16 = function() return 16 end,
  }

  local lookup = {
    [tbl.f1] = 1,
    [tbl.f2] = 2,
    [tbl.f3] = 3,
    [tbl.f4] = 4,
    [tbl.f5] = 5,
    [tbl.f6] = 6,
    [tbl.f7] = 7,
    [tbl.f8] = 8,
    [tbl.f9] = 9,
    [tbl.f10] = 10,
    [tbl.f11] = 11,
    [tbl.f12] = 12,
    [tbl.f13] = 13,
    [tbl.f14] = 14,
    [tbl.f15] = 15,
    [tbl.f16] = 16,
  }

  assert(is_native())

  return lookup
end

slotcachelimit1()

local function slotcachelimit2(foo, size)
  local c1 = foo(vector.create(size.X, size.Y, size.Z))
  local c2 = foo(vector.create(-size.X, size.Y, size.Z))
  local c3 = foo(vector.create(-size.X, -size.Y, size.Z))
  local c4 = foo(vector.create(-size.X, -size.Y, -size.Z))
  local c5 = foo(vector.create(size.X, -size.Y, -size.Z))
  local c6 = foo(vector.create(size.X, size.Y, -size.Z))
  local c7 = foo(vector.create(size.X, -size.Y, size.Z))
  local c8 = foo(vector.create(-size.X, size.Y, -size.Z))
  local max = vector.create(math.max(c1.X, c2.X, c3.X, c4.X, c5.X, c6.X, c7.X, c8.X), math.max(c1.Y, c2.Y, c3.Y, c4.Y, c5.Y, c6.Y, c7.Y, c8.Y), math.max(c1.Z, c2.Z, c3.Z, c4.Z, c5.Z, c6.Z, c7.Z, c8.Z))
  local min = vector.create(math.min(c1.X, c2.X, c3.X, c4.X, c5.X, c6.X, c7.X, c8.X), math.min(c1.Y, c2.Y, c3.Y, c4.Y, c5.Y, c6.Y, c7.Y, c8.Y), math.min(c1.Z, c2.Z, c3.Z, c4.Z, c5.Z, c6.Z, c7.Z, c8.Z))

  assert(is_native())
  return max - min
end

slotcachelimit2(function(a) return -a end, vector.create(1, 2, 3))

local function forcedregisterspill1(x, y, z)
  local c1, c2, c3, c4, c5, c6, c7, c8, c9, c10 = (x + 1), (x + 2), (x + 3), (x + 4), (x + 5), (x + 6), (x + 7), (x + 8), (x + 9), (x + 10)
  local d1, d2, d3, d4, d5, d6, d7, d8, d9, d10 = (y + 1), (y + 2), (y + 3), (y + 4), (y + 5), (y + 6), (y + 7), (y + 8), (y + 9), (y + 10)
  local e1, e2, e3, e4, e5, e6, e7, e8, e9, e10 = (z * 1), (z * 2), (z * 3), (z * 4), (z * 5), (z * 6), (z * 7), (z * 8), (z * 9), (z * 10)

  -- force store of all those values for a call and then bring all those registers back from VM slot spills
  local t = {
    c1 + c2 + c3 + c4 + c5 + c6 + c7 + c8 + c9 + c10 + (x + 1) + (x + 2) + (x + 3) + (x + 4) + (x + 5) + (x + 6) + (x + 7) + (x + 8) + (x + 9) + (x + 10),
    d1 + d2 + d3 + d4 + d5 + d6 + d7 + d8 + d9 + d10 + (y + 1) + (y + 2) + (y + 3) + (y + 4) + (y + 5) + (y + 6) + (y + 7) + (y + 8) + (y + 9) + (y + 10),
    e1 + e2 + e3 + e4 + e5 + e6 + e7 + e8 + e9 + e10 + (z * 1) + (z * 2) + (z * 3) + (z * 4) + (z * 5) + (z * 6) + (z * 7) + (z * 8) + (z * 9) + (z * 10),
  }

  -- bring them back once more time
  local s1 = c1 + c2 + c3 + c4 + c5 + c6 + c7 + c8 + c9 + c10 + (x + 1) + (x + 2) + (x + 3) + (x + 4) + (x + 5) + (x + 6) + (x + 7) + (x + 8) + (x + 9) + (x + 10)
  local s2 = d1 + d2 + d3 + d4 + d5 + d6 + d7 + d8 + d9 + d10 + (y + 1) + (y + 2) + (y + 3) + (y + 4) + (y + 5) + (y + 6) + (y + 7) + (y + 8) + (y + 9) + (y + 10)
  local s3 = e1 + e2 + e3 + e4 + e5 + e6 + e7 + e8 + e9 + e10 + (z * 1) + (z * 2) + (z * 3) + (z * 4) + (z * 5) + (z * 6) + (z * 7) + (z * 8) + (z * 9) + (z * 10)

  -- have not fallen back
  assert(is_native())
  return s1, s2, s3, t
end

do
  local a, b, c, t = forcedregisterspill1(2, 20, 10)
  assert(a == 150 and b == 510 and c == 1100)
  assert(t[1] == 150 and t[2] == 510 and t[3] == 1100)
end

local function splitStoreRestore(x)
  local c1; c1 = function() return 1 + x end
  local c2; c2 = function() return 2 + x end
  local c3; c3 = function() return 3 + x end
  local c4; c4 = function() return 4 + x end
  local c5; c5 = function() return 5 + x end
  local c6; c6 = function() return 6 + x end
  local c7; c7 = function() return 7 + x end
  local c8; c8 = function() return 8 + x end
  local c9; c9 = function() return 9 + x end
  local ca; ca = function() return 10 + x end
  local cb; cb = function() return 11 + x end
  local cc; cc = function() return 12 + x end
  local cd; cd = function() return 13 + x end
  local ce; ce = function() return 14 + x end
  local cf; cf = function() return 15 + x end

  local t = {}

  t.a1 = c1
  t.a2 = c2
  t.a3 = c3
  t.a4 = c4
  t.a5 = c5
  t.a6 = c6
  t.a7 = c7
  t.a8 = c8
  t.a9 = c9
  t.aa = ca
  t.ab = cb
  t.ac = cc
  t.ad = cd
  t.ae = ce
  t.af = cf

  assert(is_native())
  return t
end

assert(splitStoreRestore(2).ad() == 15)

local function guard1(a)
  local c = 0
  if type(a) == "number" then
    c = a * 2
  end
  return c
end

assert(guard1(4) == 8)
assert(guard1({}) == 0)

local function guard2(a)
  local c = 0
  if type(a) ~= "number" then
    c = 4
  end
  return c
end

assert(guard2(4) == 0)
assert(guard2({}) == 4)

local function guard3(a)
  local c = 0
  if typeof(a) == "number" then
    c = a * 2
  end
  return c
end

assert(guard3(4) == 8)
assert(guard3({}) == 0)

local function guard4(a)
  local c = 0
  if typeof(a) ~= "number" then
    c = 4
  end
  return c
end

assert(guard4(4) == 0)
assert(guard4({}) == 4)

local function constantReload()
    local function late_fn()
        return "RESULT"
    end

    local t = {
        k000 = 0.5, k001 = 1.5, k002 = 2.5, k003 = 3.5, k004 = 4.5, k005 = 5.5, k006 = 6.5, k007 = 7.5,
        k008 = 8.5, k009 = 9.5, k010 = 10.5, k011 = 11.5, k012 = 12.5, k013 = 13.5, k014 = 14.5, k015 = 15.5,
        k016 = 16.5, k017 = 17.5, k018 = 18.5, k019 = 19.5, k020 = 20.5, k021 = 21.5, k022 = 22.5, k023 = 23.5,
        k024 = 24.5, k025 = 25.5, k026 = 26.5, k027 = 27.5, k028 = 28.5, k029 = 29.5, k030 = 30.5, k031 = 31.5,
        k032 = 32.5, k033 = 33.5, k034 = 34.5, k035 = 35.5, k036 = 36.5, k037 = 37.5, k038 = 38.5, k039 = 39.5,
        k040 = 40.5, k041 = 41.5, k042 = 42.5, k043 = 43.5, k044 = 44.5, k045 = 45.5, k046 = 46.5, k047 = 47.5,
        k048 = 48.5, k049 = 49.5, k050 = 50.5, k051 = 51.5, k052 = 52.5, k053 = 53.5, k054 = 54.5, k055 = 55.5,
        k056 = 56.5, k057 = 57.5, k058 = 58.5, k059 = 59.5, k060 = 60.5, k061 = 61.5, k062 = 62.5, k063 = 63.5,
        k064 = 64.5, k065 = 65.5, k066 = 66.5, k067 = 67.5, k068 = 68.5, k069 = 69.5, k070 = 70.5, k071 = 71.5,
        k072 = 72.5, k073 = 73.5, k074 = 74.5, k075 = 75.5, k076 = 76.5, k077 = 77.5, k078 = 78.5, k079 = 79.5,
        k080 = 80.5, k081 = 81.5, k082 = 82.5, k083 = 83.5, k084 = 84.5, k085 = 85.5, k086 = 86.5, k087 = 87.5,
        k088 = 88.5, k089 = 89.5, k090 = 90.5, k091 = 91.5, k092 = 92.5, k093 = 93.5, k094 = 94.5, k095 = 95.5,
        k096 = 96.5, k097 = 97.5, k098 = 98.5, k099 = 99.5, k100 = 100.5, k101 = 101.5, k102 = 102.5, k103 = 103.5,
        k104 = 104.5, k105 = 105.5, k106 = 106.5, k107 = 107.5, k108 = 108.5, k109 = 109.5, k110 = 110.5, k111 = 111.5,
        k112 = 112.5, k113 = 113.5, k114 = 114.5, k115 = 115.5, k116 = 116.5, k117 = 117.5, k118 = 118.5, k119 = 119.5,
        k120 = 120.5, k121 = 121.5, k122 = 122.5, k123 = 123.5, k124 = 124.5, k125 = 125.5, k126 = 126.5, k127 = 127.5,
    }

    local first = {}
    late_fn()
    local dead = { x = 1 }
    local arr = { SomeGlobal }
    dead = arr

    assert(dead[1] == nil)
    assert(t.k000 == 0.5)
    assert(t.k127 == 127.5)
end

constantReload()

return('OK')

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print("testing that native code does not hit spill limit in complex integer code")

local function bit32_add(lhs, rhs)
	return bit32.bor(lhs + rhs, 0)
end

local mem

local FUNC_LIST = {}
local GLOBAL_LIST = {}

GLOBAL_LIST[0] = { value = 4666048 }

FUNC_LIST[1] = function(loc_0, loc_1)
	local loc_2 = 0
	local loc_3 = 0
	local loc_4 = 0
	local loc_5 = 0
	local loc_6 = 0
	local loc_7 = 0
	local loc_8 = 0
	local loc_9 = 0
	local loc_10 = 0
	local loc_11 = 0
	local loc_12 = 0
	local loc_13 = 0
	local loc_14 = 0
	local loc_15 = 0
	local loc_16 = 0
	local loc_17 = 0
	local loc_18 = 0
	local loc_19 = 0
	local loc_20 = 0
	local loc_21 = 0
	local loc_22 = 0
	local loc_23 = 0
	local loc_24 = 0
	local loc_25 = 0
	local loc_26 = 0
	local loc_27 = 0
	local loc_28 = 0
	local loc_29 = 0
	local loc_30 = 0
	local loc_31 = 0
	local loc_32 = 0
	local loc_33 = 0
	local loc_34 = 0
	local loc_35 = 0
	local loc_36 = 0
	local loc_37 = 0
	local loc_38 = 0
	local loc_39 = 0
	local loc_40 = 0
	local loc_41 = 0
	local loc_42 = 0
	local loc_43 = 0
	local loc_44 = 0
	local loc_45 = 0
	local loc_46 = 0
	local loc_47 = 0
	local loc_48 = 0
	local loc_49 = 0
	local loc_50 = 0
	local loc_51 = 0
	local loc_52 = 0
	local loc_53 = 0
	local loc_54 = 0
	local loc_55 = 0
	local loc_56 = 0
	local loc_57 = 0
	local loc_58 = 0
	local loc_59 = 0
	local loc_60 = 0
	local loc_61 = 0
	local loc_62 = 0
	local loc_63 = 0
	local loc_64 = 0
	local loc_65 = 0
	local loc_66 = 0
	local loc_67 = 0
	local loc_68 = 0
	local loc_69 = 0
	local loc_70 = 0
	local loc_71 = 0
	local loc_72 = 0
	local loc_73 = 0
	local loc_74 = 0
	local loc_75 = 0
	local loc_76 = 0
	local loc_77 = 0
	local loc_78 = 0
	local reg_7
	local reg_8
	local reg_12
	local reg_13
	local reg_14
	local reg_15
	local reg_16
	while true do
		loc_2 = bit32.bor(GLOBAL_LIST[0].value - 64, 0)
		loc_3 = buffer.readu32(mem, loc_0 + 16)
		loc_4 = buffer.readu32(mem, loc_0 + 12)
		loc_5 = buffer.readu32(mem, loc_0 + 8)
		loc_6 = buffer.readu32(mem, loc_0 + 4)
		loc_7 = buffer.readu32(mem, loc_0)
		loc_8 = 0
		while true do
			loc_9 = bit32_add(loc_2, loc_8)
			loc_10 = bit32_add(loc_1, loc_8)
			buffer.writeu8(mem, bit32_add(loc_9, 3), buffer.readu8(mem, loc_10))
			buffer.writeu8(mem, bit32_add(loc_9, 2), buffer.readu8(mem, bit32_add(loc_10, 1)))
			buffer.writeu8(mem, bit32_add(loc_9, 1), buffer.readu8(mem, bit32_add(loc_10, 2)))
			buffer.writeu8(mem, loc_9, buffer.readu8(mem, bit32_add(loc_10, 3)))
			loc_8 = bit32_add(loc_8, 4)
			if loc_8 ~= 64 then
				continue
			end
			break
		end
		loc_11 = buffer.readu32(mem, loc_0)
		loc_12 = buffer.readu32(mem, loc_2 + 20)
		loc_13 = buffer.readu32(mem, loc_2 + 12)
		loc_14 = buffer.readu32(mem, loc_2 + 44)
		loc_15 = buffer.readu32(mem, loc_2 + 8)
		loc_16 = buffer.readu32(mem, loc_2)
		loc_17 = buffer.readu32(mem, loc_2 + 32)
		loc_8 = buffer.readu32(mem, loc_2 + 52)
		loc_9 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_15, loc_16), loc_17), loc_8), 1)
		loc_10 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_12, loc_13), loc_14), loc_9), 1)
		loc_18 = buffer.readu32(mem, loc_2 + 4)
		loc_19 = buffer.readu32(mem, loc_2 + 36)
		loc_1 = buffer.readu32(mem, loc_2 + 56)
		loc_20 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_13, loc_18), loc_19), loc_1), 1)
		loc_21 = buffer.readu32(mem, loc_2 + 24)
		loc_22 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_17, loc_21), loc_1), loc_10), 1)
		loc_23 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_14, loc_19), loc_20), loc_22), 1)
		loc_24 = buffer.readu32(mem, loc_2 + 40)
		loc_25 = buffer.readu32(mem, loc_2 + 28)
		loc_26 = buffer.readu32(mem, loc_2 + 16)
		loc_27 = buffer.readu32(mem, loc_2 + 60)
		loc_28 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_26, loc_15), loc_24), loc_27), 1)
		loc_29 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_25, loc_12), loc_8), loc_28), 1)
		loc_30 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_24, loc_17), loc_9), loc_29), 1)
		loc_31 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_8, loc_14), loc_10), loc_30), 1)
		loc_32 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_9, loc_1), loc_22), loc_31), 1)
		loc_33 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_10, loc_20), loc_23), loc_32), 1)
		loc_34 = buffer.readu32(mem, loc_2 + 48)
		loc_2 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_21, loc_26), loc_34), loc_20), 1)
		loc_35 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_19, loc_25), loc_27), loc_2), 1)
		loc_36 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_1, loc_34), loc_2), loc_23), 1)
		loc_37 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_20, loc_27), loc_35), loc_36), 1)
		loc_38 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_22, loc_2), loc_36), loc_33), 1)
		loc_39 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_23, loc_35), loc_37), loc_38), 1)
		loc_40 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_34, loc_24), loc_28), loc_35), 1)
		loc_41 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_27, loc_8), loc_29), loc_40), 1)
		loc_42 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_28, loc_9), loc_30), loc_41), 1)
		loc_43 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_29, loc_10), loc_31), loc_42), 1)
		loc_44 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_30, loc_22), loc_32), loc_43), 1)
		loc_45 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_31, loc_23), loc_33), loc_44), 1)
		loc_46 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_32, loc_36), loc_38), loc_45), 1)
		loc_47 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_33, loc_37), loc_39), loc_46), 1)
		loc_48 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_2, loc_28), loc_40), loc_37), 1)
		loc_49 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_35, loc_29), loc_41), loc_48), 1)
		loc_50 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_36, loc_40), loc_48), loc_39), 1)
		loc_51 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_37, loc_41), loc_49), loc_50), 1)
		loc_52 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_38, loc_48), loc_50), loc_47), 1)
		loc_53 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_39, loc_49), loc_51), loc_52), 1)
		loc_54 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_40, loc_30), loc_42), loc_49), 1)
		loc_55 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_41, loc_31), loc_43), loc_54), 1)
		loc_56 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_42, loc_32), loc_44), loc_55), 1)
		loc_57 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_43, loc_33), loc_45), loc_56), 1)
		loc_58 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_44, loc_38), loc_46), loc_57), 1)
		loc_59 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_45, loc_39), loc_47), loc_58), 1)
		loc_60 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_46, loc_50), loc_52), loc_59), 1)
		loc_61 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_47, loc_51), loc_53), loc_60), 1)
		loc_62 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_48, loc_42), loc_54), loc_51), 1)
		loc_63 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_49, loc_43), loc_55), loc_62), 1)
		loc_64 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_50, loc_54), loc_62), loc_53), 1)
		loc_65 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_51, loc_55), loc_63), loc_64), 1)
		loc_66 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_52, loc_62), loc_64), loc_61), 1)
		loc_67 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_53, loc_63), loc_65), loc_66), 1)
		loc_68 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_54, loc_44), loc_56), loc_63), 1)
		loc_69 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_55, loc_45), loc_57), loc_68), 1)
		loc_70 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_56, loc_46), loc_58), loc_69), 1)
		loc_71 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_57, loc_47), loc_59), loc_70), 1)
		loc_72 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_58, loc_52), loc_60), loc_71), 1)
		loc_73 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_59, loc_53), loc_61), loc_72), 1)
		loc_74 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_60, loc_64), loc_66), loc_73), 1)
		loc_75 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_61, loc_65), loc_67), loc_74), 1)
		loc_76 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_62, loc_56), loc_68), loc_65), 1)
		loc_77 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_64, loc_68), loc_76), loc_67), 1)
		loc_78 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_63, loc_57), loc_69), loc_76), 1)
		loc_16 = bit32_add(bit32_add(bit32_add(bit32_add(bit32.lrotate(loc_7, 5), loc_3), bit32.bxor(bit32.band(bit32.bxor(loc_4, loc_5), loc_6), loc_4)), loc_16), 1518500249)
		loc_3 = bit32.lrotate(loc_16, 30)
		loc_6 = bit32.lrotate(loc_6, 30)
		reg_15 = bit32_add(loc_3, loc_12)
		loc_12 = bit32_add(bit32_add(bit32_add(bit32_add(loc_4, bit32.bxor(bit32.band(bit32.bxor(loc_6, loc_5), loc_7), loc_5)), loc_18), bit32.lrotate(loc_16, 5)), 1518500249)
		loc_4 = bit32.lrotate(loc_7, 30)
		reg_16 = bit32_add(bit32_add(loc_6, loc_13), bit32.bxor(bit32.band(loc_12, bit32.bxor(loc_3, loc_4)), loc_4))
		loc_6 = bit32_add(bit32_add(bit32_add(bit32_add(loc_5, loc_15), bit32.bxor(bit32.band(loc_16, bit32.bxor(loc_6, loc_4)), loc_6)), bit32.lrotate(loc_12, 5)), 1518500249)
		loc_13 = bit32_add(bit32_add(reg_16, bit32.lrotate(loc_6, 5)), 1518500249)
		loc_5 = bit32.lrotate(loc_6, 30)
		loc_7 = bit32.lrotate(loc_12, 30)
		loc_3 = bit32_add(bit32_add(bit32_add(bit32_add(loc_4, loc_26), bit32.bxor(bit32.band(loc_6, bit32.bxor(loc_7, loc_3)), loc_3)), bit32.lrotate(loc_13, 5)), 1518500249)
		loc_6 = bit32_add(bit32_add(bit32_add(reg_15, bit32.bxor(bit32.band(loc_13, bit32.bxor(loc_5, loc_7)), loc_7)), bit32.lrotate(loc_3, 5)), 1518500249)
		loc_4 = bit32.lrotate(loc_6, 30)
		reg_14 = bit32_add(loc_24, loc_4)
		loc_24 = bit32.lrotate(loc_13, 30)
		reg_15 = bit32_add(loc_17, loc_24)
		loc_17 = bit32_add(bit32_add(bit32_add(bit32_add(loc_21, loc_7), bit32.bxor(bit32.band(loc_3, bit32.bxor(loc_24, loc_5)), loc_5)), bit32.lrotate(loc_6, 5)), 1518500249)
		loc_7 = bit32.lrotate(loc_3, 30)
		loc_24 = bit32_add(bit32_add(bit32_add(bit32_add(loc_25, loc_5), bit32.bxor(bit32.band(loc_6, bit32.bxor(loc_7, loc_24)), loc_24)), bit32.lrotate(loc_17, 5)), 1518500249)
		loc_3 = bit32_add(bit32_add(bit32_add(reg_15, bit32.bxor(bit32.band(loc_17, bit32.bxor(loc_4, loc_7)), loc_7)), bit32.lrotate(loc_24, 5)), 1518500249)
		loc_5 = bit32.lrotate(loc_24, 30)
		loc_17 = bit32.lrotate(loc_17, 30)
		loc_7 = bit32_add(bit32_add(bit32_add(bit32_add(loc_19, loc_7), bit32.bxor(bit32.band(loc_24, bit32.bxor(loc_17, loc_4)), loc_4)), bit32.lrotate(loc_3, 5)), 1518500249)
		loc_19 = bit32_add(bit32_add(bit32_add(reg_14, bit32.bxor(bit32.band(loc_3, bit32.bxor(loc_5, loc_17)), loc_17)), bit32.lrotate(loc_7, 5)), 1518500249)
		loc_4 = bit32.lrotate(loc_19, 30)
		reg_13 = bit32_add(loc_27, loc_4)
		loc_27 = bit32.lrotate(loc_3, 30)
		loc_14 = bit32_add(bit32_add(bit32_add(bit32_add(loc_14, loc_17), bit32.bxor(bit32.band(loc_7, bit32.bxor(loc_27, loc_5)), loc_5)), bit32.lrotate(loc_19, 5)), 1518500249)
		reg_14 = bit32_add(loc_8, loc_27)
		loc_8 = bit32.lrotate(loc_7, 30)
		loc_7 = bit32_add(bit32_add(bit32_add(bit32_add(loc_34, loc_5), bit32.bxor(bit32.band(loc_19, bit32.bxor(loc_8, loc_27)), loc_27)), bit32.lrotate(loc_14, 5)), 1518500249)
		loc_17 = bit32_add(bit32_add(bit32_add(reg_14, bit32.bxor(bit32.band(loc_14, bit32.bxor(loc_4, loc_8)), loc_8)), bit32.lrotate(loc_7, 5)), 1518500249)
		loc_5 = bit32.lrotate(loc_7, 30)
		loc_27 = bit32.lrotate(loc_14, 30)
		loc_4 = bit32_add(bit32_add(bit32_add(bit32_add(loc_1, loc_8), bit32.bxor(bit32.band(loc_7, bit32.bxor(loc_27, loc_4)), loc_4)), bit32.lrotate(loc_17, 5)), 1518500249)
		loc_7 = bit32_add(bit32_add(bit32_add(reg_13, bit32.bxor(bit32.band(loc_17, bit32.bxor(loc_5, loc_27)), loc_27)), bit32.lrotate(loc_4, 5)), 1518500249)
		loc_8 = bit32.lrotate(loc_7, 30)
		reg_12 = bit32_add(loc_2, loc_8)
		loc_2 = bit32.lrotate(loc_4, 30)
		loc_1 = bit32.lrotate(loc_17, 30)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_9, loc_27), bit32.bxor(bit32.band(loc_4, bit32.bxor(loc_1, loc_5)), loc_5)), bit32.lrotate(loc_7, 5)), 1518500249)
		loc_5 = bit32_add(bit32_add(bit32_add(bit32_add(loc_20, loc_5), bit32.bxor(bit32.band(loc_7, bit32.bxor(loc_2, loc_1)), loc_1)), bit32.lrotate(loc_9, 5)), 1518500249)
		loc_20 = bit32.lrotate(loc_5, 30)
		loc_27 = bit32.lrotate(loc_9, 30)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_28, loc_1), bit32.bxor(bit32.band(loc_9, bit32.bxor(loc_8, loc_2)), loc_2)), bit32.lrotate(loc_5, 5)), 1518500249)
		loc_8 = bit32_add(bit32_add(bit32_add(bit32_add(loc_10, loc_2), bit32.bxor(bit32.band(loc_5, bit32.bxor(loc_27, loc_8)), loc_8)), bit32.lrotate(loc_9, 5)), 1518500249)
		loc_10 = bit32_add(bit32_add(bit32_add(reg_12, bit32.bxor(bit32.bxor(loc_20, loc_27), loc_9)), bit32.lrotate(loc_8, 5)), 1859775393)
		loc_2 = bit32.lrotate(loc_10, 30)
		loc_1 = bit32.lrotate(loc_8, 30)
		loc_9 = bit32.lrotate(loc_9, 30)
		loc_8 = bit32_add(bit32_add(bit32_add(bit32_add(loc_29, loc_27), bit32.bxor(bit32.bxor(loc_9, loc_20), loc_8)), bit32.lrotate(loc_10, 5)), 1859775393)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(loc_22, loc_20), bit32.bxor(bit32.bxor(loc_1, loc_9), loc_10)), bit32.lrotate(loc_8, 5)), 1859775393)
		loc_5 = bit32.lrotate(loc_10, 30)
		loc_20 = bit32.lrotate(loc_8, 30)
		loc_8 = bit32_add(bit32_add(bit32_add(bit32_add(loc_35, loc_9), bit32.bxor(bit32.bxor(loc_2, loc_1), loc_8)), bit32.lrotate(loc_10, 5)), 1859775393)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_30, loc_1), bit32.bxor(bit32.bxor(loc_20, loc_2), loc_10)), bit32.lrotate(loc_8, 5)), 1859775393)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(loc_23, loc_2), bit32.bxor(bit32.bxor(loc_5, loc_20), loc_8)), bit32.lrotate(loc_9, 5)), 1859775393)
		loc_2 = bit32.lrotate(loc_10, 30)
		loc_1 = bit32.lrotate(loc_9, 30)
		loc_8 = bit32.lrotate(loc_8, 30)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_40, loc_20), bit32.bxor(bit32.bxor(loc_8, loc_5), loc_9)), bit32.lrotate(loc_10, 5)), 1859775393)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(loc_31, loc_5), bit32.bxor(bit32.bxor(loc_1, loc_8), loc_10)), bit32.lrotate(loc_9, 5)), 1859775393)
		loc_5 = bit32.lrotate(loc_10, 30)
		loc_20 = bit32.lrotate(loc_9, 30)
		loc_8 = bit32_add(bit32_add(bit32_add(bit32_add(loc_36, loc_8), bit32.bxor(bit32.bxor(loc_2, loc_1), loc_9)), bit32.lrotate(loc_10, 5)), 1859775393)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_41, loc_1), bit32.bxor(bit32.bxor(loc_20, loc_2), loc_10)), bit32.lrotate(loc_8, 5)), 1859775393)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(loc_32, loc_2), bit32.bxor(bit32.bxor(loc_5, loc_20), loc_8)), bit32.lrotate(loc_9, 5)), 1859775393)
		loc_2 = bit32.lrotate(loc_10, 30)
		loc_1 = bit32.lrotate(loc_9, 30)
		loc_8 = bit32.lrotate(loc_8, 30)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_37, loc_20), bit32.bxor(bit32.bxor(loc_8, loc_5), loc_9)), bit32.lrotate(loc_10, 5)), 1859775393)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(loc_42, loc_5), bit32.bxor(bit32.bxor(loc_1, loc_8), loc_10)), bit32.lrotate(loc_9, 5)), 1859775393)
		loc_5 = bit32.lrotate(loc_10, 30)
		loc_20 = bit32.lrotate(loc_9, 30)
		loc_8 = bit32_add(bit32_add(bit32_add(bit32_add(loc_33, loc_8), bit32.bxor(bit32.bxor(loc_2, loc_1), loc_9)), bit32.lrotate(loc_10, 5)), 1859775393)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_48, loc_1), bit32.bxor(bit32.bxor(loc_20, loc_2), loc_10)), bit32.lrotate(loc_8, 5)), 1859775393)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(loc_43, loc_2), bit32.bxor(bit32.bxor(loc_5, loc_20), loc_8)), bit32.lrotate(loc_9, 5)), 1859775393)
		loc_2 = bit32.lrotate(loc_10, 30)
		loc_8 = bit32.lrotate(loc_8, 30)
		loc_1 = bit32.lrotate(loc_9, 30)
		loc_20 = bit32_add(bit32_add(bit32_add(bit32_add(loc_38, loc_20), bit32.bxor(bit32.bxor(loc_8, loc_5), loc_9)), bit32.lrotate(loc_10, 5)), 1859775393)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(loc_49, loc_5), bit32.bxor(bit32.bxor(loc_1, loc_8), loc_10)), bit32.lrotate(loc_20, 5)), 1859775393)
		loc_8 = bit32_add(bit32_add(bit32_add(bit32_add(loc_44, loc_8), bit32.bxor(bit32.bxor(loc_2, loc_1), loc_20)), bit32.lrotate(loc_10, 5)), 1859775393)
		loc_9 = bit32.lrotate(loc_10, 30)
		loc_5 = bit32.lrotate(loc_20, 30)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(loc_39, loc_1), bit32.bxor(bit32.bxor(loc_5, loc_2), loc_10)), bit32.lrotate(loc_8, 5)), 1859775393)
		loc_2 = bit32_add(bit32_add(bit32_add(bit32_add(loc_54, loc_2), bit32.bor(bit32.band(bit32.bor(loc_8, loc_9), loc_5), bit32.band(loc_8, loc_9))), bit32.lrotate(loc_10, 5)), 2400959708)
		loc_1 = bit32.lrotate(loc_2, 30)
		loc_8 = bit32.lrotate(loc_8, 30)
		loc_5 = bit32_add(bit32_add(bit32_add(bit32_add(loc_45, loc_5), bit32.bor(bit32.band(bit32.bor(loc_10, loc_8), loc_9), bit32.band(loc_10, loc_8))), bit32.lrotate(loc_2, 5)), 2400959708)
		loc_10 = bit32.lrotate(loc_10, 30)
		reg_8 = bit32_add(bit32_add(loc_55, loc_8), bit32.bor(bit32.band(bit32.bor(loc_5, loc_1), loc_10), bit32.band(loc_5, loc_1)))
		loc_8 = bit32_add(bit32_add(bit32_add(bit32_add(loc_50, loc_9), bit32.bor(bit32.band(bit32.bor(loc_2, loc_10), loc_8), bit32.band(loc_2, loc_10))), bit32.lrotate(loc_5, 5)), 2400959708)
		loc_9 = bit32_add(bit32_add(reg_8, bit32.lrotate(loc_8, 5)), 2400959708)
		loc_2 = bit32.lrotate(loc_8, 30)
		loc_5 = bit32.lrotate(loc_5, 30)
		loc_8 = bit32_add(bit32_add(bit32_add(bit32_add(loc_46, loc_10), bit32.bor(bit32.band(bit32.bor(loc_8, loc_5), loc_1), bit32.band(loc_8, loc_5))), bit32.lrotate(loc_9, 5)), 2400959708)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(loc_51, loc_1), bit32.bor(bit32.band(bit32.bor(loc_9, loc_2), loc_5), bit32.band(loc_9, loc_2))), bit32.lrotate(loc_8, 5)), 2400959708)
		loc_1 = bit32.lrotate(loc_10, 30)
		loc_9 = bit32.lrotate(loc_9, 30)
		loc_5 = bit32_add(bit32_add(bit32_add(bit32_add(loc_56, loc_5), bit32.bor(bit32.band(bit32.bor(loc_8, loc_9), loc_2), bit32.band(loc_8, loc_9))), bit32.lrotate(loc_10, 5)), 2400959708)
		loc_8 = bit32.lrotate(loc_8, 30)
		reg_7 = bit32_add(bit32_add(loc_62, loc_9), bit32.bor(bit32.band(bit32.bor(loc_5, loc_1), loc_8), bit32.band(loc_5, loc_1)))
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_47, loc_2), bit32.bor(bit32.band(bit32.bor(loc_10, loc_8), loc_9), bit32.band(loc_10, loc_8))), bit32.lrotate(loc_5, 5)), 2400959708)
		loc_10 = bit32_add(bit32_add(reg_7, bit32.lrotate(loc_9, 5)), 2400959708)
		loc_2 = bit32.lrotate(loc_9, 30)
		loc_5 = bit32.lrotate(loc_5, 30)
		loc_8 = bit32_add(bit32_add(bit32_add(bit32_add(loc_57, loc_8), bit32.bor(bit32.band(bit32.bor(loc_9, loc_5), loc_1), bit32.band(loc_9, loc_5))), bit32.lrotate(loc_10, 5)), 2400959708)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_52, loc_1), bit32.bor(bit32.band(bit32.bor(loc_10, loc_2), loc_5), bit32.band(loc_10, loc_2))), bit32.lrotate(loc_8, 5)), 2400959708)
		loc_1 = bit32.lrotate(loc_9, 30)
		loc_10 = bit32.lrotate(loc_10, 30)
		loc_5 = bit32_add(bit32_add(bit32_add(bit32_add(loc_63, loc_5), bit32.bor(bit32.band(bit32.bor(loc_8, loc_10), loc_2), bit32.band(loc_8, loc_10))), bit32.lrotate(loc_9, 5)), 2400959708)
		loc_8 = bit32.lrotate(loc_8, 30)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_58, loc_2), bit32.bor(bit32.band(bit32.bor(loc_9, loc_8), loc_10), bit32.band(loc_9, loc_8))), bit32.lrotate(loc_5, 5)), 2400959708)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(loc_53, loc_10), bit32.bor(bit32.band(bit32.bor(loc_5, loc_1), loc_8), bit32.band(loc_5, loc_1))), bit32.lrotate(loc_9, 5)), 2400959708)
		loc_2 = bit32.lrotate(loc_9, 30)
		loc_5 = bit32.lrotate(loc_5, 30)
		loc_8 = bit32_add(bit32_add(bit32_add(bit32_add(loc_68, loc_8), bit32.bor(bit32.band(bit32.bor(loc_9, loc_5), loc_1), bit32.band(loc_9, loc_5))), bit32.lrotate(loc_10, 5)), 2400959708)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_59, loc_1), bit32.bor(bit32.band(bit32.bor(loc_10, loc_2), loc_5), bit32.band(loc_10, loc_2))), bit32.lrotate(loc_8, 5)), 2400959708)
		loc_1 = bit32.lrotate(loc_9, 30)
		loc_20 = bit32.lrotate(loc_8, 30)
		loc_10 = bit32.lrotate(loc_10, 30)
		loc_8 = bit32_add(bit32_add(bit32_add(bit32_add(loc_64, loc_5), bit32.bor(bit32.band(bit32.bor(loc_8, loc_10), loc_2), bit32.band(loc_8, loc_10))), bit32.lrotate(loc_9, 5)), 2400959708)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_69, loc_2), bit32.bor(bit32.band(bit32.bor(loc_9, loc_20), loc_10), bit32.band(loc_9, loc_20))), bit32.lrotate(loc_8, 5)), 2400959708)
		loc_5 = bit32.lrotate(loc_9, 30)
		loc_2 = bit32.lrotate(loc_8, 30)
		loc_8 = bit32_add(bit32_add(bit32_add(bit32_add(loc_60, loc_10), bit32.bor(bit32.band(bit32.bor(loc_8, loc_1), loc_20), bit32.band(loc_8, loc_1))), bit32.lrotate(loc_9, 5)), 2400959708)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_65, loc_20), bit32.bor(bit32.band(bit32.bor(loc_9, loc_2), loc_1), bit32.band(loc_9, loc_2))), bit32.lrotate(loc_8, 5)), 2400959708)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(loc_70, loc_1), bit32.bxor(bit32.bxor(loc_5, loc_2), loc_8)), bit32.lrotate(loc_9, 5)), 3395469782)
		loc_1 = bit32.lrotate(loc_10, 30)
		loc_20 = bit32.lrotate(loc_9, 30)
		loc_8 = bit32.lrotate(loc_8, 30)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_61, loc_2), bit32.bxor(bit32.bxor(loc_8, loc_5), loc_9)), bit32.lrotate(loc_10, 5)), 3395469782)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(loc_76, loc_5), bit32.bxor(bit32.bxor(loc_20, loc_8), loc_10)), bit32.lrotate(loc_9, 5)), 3395469782)
		loc_2 = bit32.lrotate(loc_10, 30)
		loc_5 = bit32.lrotate(loc_9, 30)
		loc_8 = bit32_add(bit32_add(bit32_add(bit32_add(loc_71, loc_8), bit32.bxor(bit32.bxor(loc_1, loc_20), loc_9)), bit32.lrotate(loc_10, 5)), 3395469782)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_66, loc_20), bit32.bxor(bit32.bxor(loc_5, loc_1), loc_10)), bit32.lrotate(loc_8, 5)), 3395469782)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(loc_78, loc_1), bit32.bxor(bit32.bxor(loc_2, loc_5), loc_8)), bit32.lrotate(loc_9, 5)), 3395469782)
		loc_1 = bit32.lrotate(loc_10, 30)
		loc_20 = bit32.lrotate(loc_9, 30)
		loc_8 = bit32.lrotate(loc_8, 30)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_72, loc_5), bit32.bxor(bit32.bxor(loc_8, loc_2), loc_9)), bit32.lrotate(loc_10, 5)), 3395469782)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(loc_67, loc_2), bit32.bxor(bit32.bxor(loc_20, loc_8), loc_10)), bit32.lrotate(loc_9, 5)), 3395469782)
		loc_2 = bit32.lrotate(loc_10, 30)
		loc_5 = bit32.lrotate(loc_9, 30)
		loc_22 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_68, loc_58), loc_70), loc_78), 1)
		loc_8 = bit32_add(bit32_add(bit32_add(bit32_add(loc_22, loc_8), bit32.bxor(bit32.bxor(loc_1, loc_20), loc_9)), bit32.lrotate(loc_10, 5)), 3395469782)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_73, loc_20), bit32.bxor(bit32.bxor(loc_5, loc_1), loc_10)), bit32.lrotate(loc_8, 5)), 3395469782)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(loc_77, loc_1), bit32.bxor(bit32.bxor(loc_2, loc_5), loc_8)), bit32.lrotate(loc_9, 5)), 3395469782)
		loc_1 = bit32.lrotate(loc_10, 30)
		loc_20 = bit32.lrotate(loc_9, 30)
		loc_8 = bit32.lrotate(loc_8, 30)
		loc_23 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_69, loc_59), loc_71), loc_22), 1)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_23, loc_5), bit32.bxor(bit32.bxor(loc_8, loc_2), loc_9)), bit32.lrotate(loc_10, 5)), 3395469782)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(loc_74, loc_2), bit32.bxor(bit32.bxor(loc_20, loc_8), loc_10)), bit32.lrotate(loc_9, 5)), 3395469782)
		loc_2 = bit32.lrotate(loc_10, 30)
		loc_5 = bit32.lrotate(loc_9, 30)
		loc_27 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_65, loc_69), loc_78), loc_77), 1)
		loc_8 = bit32_add(bit32_add(bit32_add(bit32_add(loc_27, loc_8), bit32.bxor(bit32.bxor(loc_1, loc_20), loc_9)), bit32.lrotate(loc_10, 5)), 3395469782)
		loc_28 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_70, loc_60), loc_72), loc_23), 1)
		loc_9 = bit32_add(bit32_add(bit32_add(bit32_add(loc_28, loc_20), bit32.bxor(bit32.bxor(loc_5, loc_1), loc_10)), bit32.lrotate(loc_8, 5)), 3395469782)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(loc_75, loc_1), bit32.bxor(bit32.bxor(loc_2, loc_5), loc_8)), bit32.lrotate(loc_9, 5)), 3395469782)
		loc_1 = bit32.lrotate(loc_10, 30)
		buffer.writeu32(mem, loc_0 + 16, bit32_add(loc_1, buffer.readu32(mem, loc_0 + 16)))
		loc_20 = bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_76, loc_70), loc_22), loc_27), 1)
		loc_8 = bit32.lrotate(loc_8, 30)
		loc_5 = bit32_add(bit32_add(bit32_add(bit32_add(loc_20, loc_5), bit32.bxor(bit32.bxor(loc_8, loc_2), loc_9)), bit32.lrotate(loc_10, 5)), 3395469782)
		loc_22 = bit32.lrotate(loc_5, 30)
		buffer.writeu32(mem, loc_0 + 12, bit32_add(loc_22, buffer.readu32(mem, loc_0 + 12)))
		loc_9 = bit32.lrotate(loc_9, 30)
		loc_10 = bit32_add(bit32_add(bit32_add(bit32_add(bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_71, loc_61), loc_73), loc_28), 1), loc_2), bit32.bxor(bit32.bxor(loc_9, loc_8), loc_10)), bit32.lrotate(loc_5, 5)), 3395469782)
		buffer.writeu32(mem, loc_0 + 8, bit32_add(bit32.lrotate(loc_10, 30), buffer.readu32(mem, loc_0 + 8)))
		loc_8 = bit32_add(bit32_add(bit32_add(bit32_add(bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_66, loc_76), loc_77), loc_75), 1), loc_8), bit32.bxor(bit32.bxor(loc_1, loc_9), loc_5)), bit32.lrotate(loc_10, 5)), 3395469782)
		buffer.writeu32(mem, loc_0 + 4, bit32_add(loc_8, buffer.readu32(mem, loc_0 + 4)))
		buffer.writeu32(mem, loc_0, bit32_add(bit32_add(bit32_add(bit32_add(bit32_add(loc_11, bit32.lrotate(bit32.bxor(bit32.bxor(bit32.bxor(loc_78, loc_71), loc_23), loc_20), 1)), loc_9), bit32.bxor(bit32.bxor(loc_22, loc_1), loc_10)), bit32.lrotate(loc_8, 5)), 3395469782))
		break
	end
end

FUNC_LIST[2] = function(hashtable: buffer, entries: buffer, px: buffer, py: buffer, N: number, mult: number, size: number)
    local function hash(x: number, y: number, mult: number, size: number)
        local cx, cy = math.floor(x * mult), math.floor(y * mult)
        local h = bit32.bxor((cx * 92837111), (cy * 689287499))
        return math.abs(h) % size;
    end

    for i = 0, N-1, 8 do
        local x0, x1, x2, x3, x4, x5, x6, x7 = 
            buffer.readf32(px, (i) * 4), 
            buffer.readf32(px, (i+1) * 4), 
            buffer.readf32(px, (i+2) * 4), 
            buffer.readf32(px, (i+3) * 4),
            buffer.readf32(px, (i+4) * 4), 
            buffer.readf32(px, (i+5) * 4), 
            buffer.readf32(px, (i+6) * 4), 
            buffer.readf32(px, (i+7) * 4)

        local y0, y1, y2, y3, y4, y5, y6, y7 = 
            buffer.readf32(py, (i) * 4), 
            buffer.readf32(py, (i+1) * 4),
            buffer.readf32(py, (i+2) * 4), 
            buffer.readf32(py, (i+3) * 4),
            buffer.readf32(py, (i+4) * 4), 
            buffer.readf32(py, (i+5) * 4), 
            buffer.readf32(py, (i+6) * 4), 
            buffer.readf32(py, (i+7) * 4)
        
        local h0, h1, h2, h3, h4, h5, h6, h7 = 
            hash(x0, y0, mult, size),
            hash(x1, y1, mult, size),
            hash(x2, y2, mult, size),
            hash(x3, y3, mult, size),
            hash(x4, y4, mult, size),
            hash(x5, y5, mult, size),
            hash(x6, y6, mult, size),
            hash(x7, y7, mult, size)
        
        local vdecr0, vdecr1, vdecr2, vdecr3, vdecr4, vdecr5, vdecr6, vdecr7 =
            buffer.readu32(hashtable, h0 * 4) - 1,
            buffer.readu32(hashtable, h1 * 4) - 1,
            buffer.readu32(hashtable, h2 * 4) - 1,
            buffer.readu32(hashtable, h3 * 4) - 1,
            buffer.readu32(hashtable, h4 * 4) - 1,
            buffer.readu32(hashtable, h5 * 4) - 1,
            buffer.readu32(hashtable, h6 * 4) - 1,
            buffer.readu32(hashtable, h7 * 4) - 1
        
        buffer.writeu32(entries, vdecr0 * 4, i)
        buffer.writeu32(entries, vdecr1 * 4, i + 1)
        buffer.writeu32(entries, vdecr2 * 4, i + 2)
        buffer.writeu32(entries, vdecr3 * 4, i + 3)
        buffer.writeu32(entries, vdecr4 * 4, i + 4)
        buffer.writeu32(entries, vdecr5 * 4, i + 5)
        buffer.writeu32(entries, vdecr6 * 4, i + 6)
        buffer.writeu32(entries, vdecr7 * 4, i + 7)
        
        buffer.writeu32(hashtable, h0 * 4, vdecr0)
        buffer.writeu32(hashtable, h1 * 4, vdecr1)
        buffer.writeu32(hashtable, h2 * 4, vdecr2)
        buffer.writeu32(hashtable, h3 * 4, vdecr3)
        buffer.writeu32(hashtable, h4 * 4, vdecr4)
        buffer.writeu32(hashtable, h5 * 4, vdecr5)
        buffer.writeu32(hashtable, h6 * 4, vdecr6)
        buffer.writeu32(hashtable, h7 * 4, vdecr7)
    end
end

FUNC_LIST[3] = function(buf: buffer): ()
	local l01, l02, l03, l04, l05 = buffer.readinteger(buf, 0), buffer.readinteger(buf, 8), buffer.readinteger(buf, 16), buffer.readinteger(buf, 24), buffer.readinteger(buf, 32)
	local l06, l07, l08, l09, l10 = buffer.readinteger(buf, 40), buffer.readinteger(buf, 48), buffer.readinteger(buf, 56), buffer.readinteger(buf, 64), buffer.readinteger(buf, 72)
	local l11, l12, l13, l14, l15 = buffer.readinteger(buf, 80), buffer.readinteger(buf, 88), buffer.readinteger(buf, 96), buffer.readinteger(buf, 104), buffer.readinteger(buf, 112)
	local l16, l17, l18, l19, l20 = buffer.readinteger(buf, 120), buffer.readinteger(buf, 128), buffer.readinteger(buf, 136), buffer.readinteger(buf, 144), buffer.readinteger(buf, 152)
	local l21, l22, l23, l24, l25 = buffer.readinteger(buf, 160), buffer.readinteger(buf, 168), buffer.readinteger(buf, 176), buffer.readinteger(buf, 184), buffer.readinteger(buf, 192)

	for r = 0, 8, 8 do
		local c1 = integer.bxor(integer.bxor(integer.bxor(integer.bxor(l01, l06), l11), l16), l21)
		local c2 = integer.bxor(integer.bxor(integer.bxor(integer.bxor(l02, l07), l12), l17), l22)
		local c3 = integer.bxor(integer.bxor(integer.bxor(integer.bxor(l03, l08), l13), l18), l23)
		local c4 = integer.bxor(integer.bxor(integer.bxor(integer.bxor(l04, l09), l14), l19), l24)
		local c5 = integer.bxor(integer.bxor(integer.bxor(integer.bxor(l05, l10), l15), l20), l25)

		local d = integer.bxor(c1, integer.lrotate(c3, 1i))
		local t0, t1, t2, t3, t4 = integer.bxor(d, l02), integer.bxor(d, l07), integer.bxor(d, l12), integer.bxor(d, l17), integer.bxor(d, l22)
		l02, l07, l12, l17, l22 = integer.rrotate(t1, 20i), integer.rrotate(t3, 19i), integer.rrotate(t0, 63i), integer.rrotate(t2, 54i), integer.rrotate(t4, 62i)
		d = integer.bxor(c2, integer.rrotate(c4, 63i))

		t0, t1, t2, t3, t4 = integer.bxor(d, l03), integer.bxor(d, l08), integer.bxor(d, l13), integer.bxor(d, l18), integer.bxor(d, l23)
		l03, l08, l13, l18, l23 = integer.rrotate(t2, 21i), integer.rrotate(t4, 3i), integer.rrotate(t1, 58i), integer.rrotate(t3, 49i), integer.rrotate(t0, 2i)
		d = integer.bxor(c3, integer.rrotate(c5, 63i))

		t0, t1, t2, t3, t4 = integer.bxor(d, l04), integer.bxor(d, l09), integer.bxor(d, l14), integer.bxor(d, l19), integer.bxor(d, l24)
		l04, l09, l14, l19, l24 = integer.rrotate(t3, 43i), integer.rrotate(t0, 36i), integer.rrotate(t2, 39i), integer.rrotate(t4, 8i), integer.rrotate(t1, 9i)
		d = integer.bxor(c4, integer.rrotate(c1, 63i))

		t0, t1, t2, t3, t4 = integer.bxor(d, l05), integer.bxor(d, l10), integer.bxor(d, l15), integer.bxor(d, l20), integer.bxor(d, l25)
		l05, l10, l15, l20, l25 = integer.rrotate(t4, 50i), integer.rrotate(t1, 44i), integer.rrotate(t3, 56i), integer.rrotate(t0, 37i), integer.rrotate(t2, 25i)
		d = integer.bxor(c5, integer.rrotate(c2, 63i))

		t1, t2, t3, t4 = integer.bxor(d, l06), integer.bxor(d, l11), integer.bxor(d, l16), integer.bxor(d, l21)
		l06, l11, l16, l21 = integer.rrotate(t2, 61i), integer.rrotate(t4, 46i), integer.rrotate(t1, 28i), integer.rrotate(t3, 23i)
		l01 = integer.bxor(d, l01)

		l01, l02, l03, l04, l05 =
			integer.bxor(l01, integer.band(integer.bnot(l02), l03)),
			integer.bxor(l02, integer.band(integer.bnot(l03), l04)),
			integer.bxor(l03, integer.band(integer.bnot(l04), l05)),
			integer.bxor(l04, integer.band(integer.bnot(l05), l01)),
			integer.bxor(l05, integer.band(integer.bnot(l01), l02))

		l06, l07, l08, l09, l10 =
			integer.bxor(l09, integer.band(integer.bnot(l10), l06)),
			integer.bxor(l10, integer.band(integer.bnot(l06), l07)),
			integer.bxor(l06, integer.band(integer.bnot(l07), l08)),
			integer.bxor(l07, integer.band(integer.bnot(l08), l09)),
			integer.bxor(l08, integer.band(integer.bnot(l09), l10))

		l11, l12, l13, l14, l15 =
			integer.bxor(l12, integer.band(integer.bnot(l13), l14)),
			integer.bxor(l13, integer.band(integer.bnot(l14), l15)),
			integer.bxor(l14, integer.band(integer.bnot(l15), l11)),
			integer.bxor(l15, integer.band(integer.bnot(l11), l12)),
			integer.bxor(l11, integer.band(integer.bnot(l12), l13))

		l16, l17, l18, l19, l20 =
			integer.bxor(l20, integer.band(integer.bnot(l16), l17)),
			integer.bxor(l16, integer.band(integer.bnot(l17), l18)),
			integer.bxor(l17, integer.band(integer.bnot(l18), l19)),
			integer.bxor(l18, integer.band(integer.bnot(l19), l20)),
			integer.bxor(l19, integer.band(integer.bnot(l20), l16))

		l21, l22, l23, l24, l25 =
			integer.bxor(l23, integer.band(integer.bnot(l24), l25)),
			integer.bxor(l24, integer.band(integer.bnot(l25), l21)),
			integer.bxor(l25, integer.band(integer.bnot(l21), l22)),
			integer.bxor(l21, integer.band(integer.bnot(l22), l23)),
			integer.bxor(l22, integer.band(integer.bnot(l23), l24))

		l01 = integer.bxor(l01, buffer.readinteger(buf, r))
	end

	buffer.writeinteger(buf, 0, l01)
end

mem = buffer.create(1024 * 1024)

return('OK')

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print("testing native code generation with type annotations")

function call(fn, ...)
  local ok, res = pcall(fn, ...)
  assert(ok)
  return res
end

function ecall(fn, ...)
  local ok, err = pcall(fn, ...)
  assert(not ok)
  return err:sub(err:find(": ") + 2, #err)
end

local function add(a: number, b: number, native: boolean)
  assert(native == is_native())
  return a + b
end

call(add, 1, 3, true)
ecall(add, nil, 2, false)

local function isnil(x: nil)
  assert(is_native())
  return not x
end

call(isnil, nil)
ecall(isnil, 2)

local function isany(x: any, y: number)
  assert(is_native())
  return not not x
end

call(isany, nil, 1)
call(isany, 2, 1)
call(isany, {}, 1)

local function optstring(s: string?)
  assert(is_native())
  return if s then s..'2' else '3'
end

assert(call(optstring, nil) == '3')
assert(call(optstring, 'two: ') == 'two: 2')
ecall(optstring, 2)

local function checktable(a: {x:number}) assert(is_native()) end
local function checkfunction(a: () -> ()) assert(is_native()) end
local function checkthread(a: thread) assert(is_native()) end
local function checkuserdata(a: userdata) assert(is_native()) end
local function checkvector(a: vector) assert(is_native()) end
local function checkbuffer(a: buffer) assert(is_native()) end
local function checkoptbuffer(a: buffer?) assert(is_native()) end

call(checktable, {})
ecall(checktable, 2)

call(checkfunction, function() end)
ecall(checkfunction, 2)

call(checkthread, coroutine.create(function() end))
ecall(checkthread, 2)

call(checkuserdata, newproxy())
ecall(checkuserdata, 2)

call(checkvector, vector.create(1, 2, 3))
ecall(checkvector, 2)

call(checkbuffer, buffer.create(10))
ecall(checkbuffer, 2)
call(checkoptbuffer, buffer.create(10))
call(checkoptbuffer, nil)
ecall(checkoptbuffer, 2)

local function mutation_causes_bad_exit(a: number, count: number, sum: number)
  repeat
    a = 's'
    sum += count
    pcall(function() end)
    count -= 1
  until count == 0
  return sum
end

assert(call(mutation_causes_bad_exit, 5, 10, 0) == 55)

return('OK')

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print('testing userdata')

function ecall(fn, ...)
	local ok, err = pcall(fn, ...)
	assert(not ok)
	return err:sub((err:find(": ") or -1) + 2, #err)
end

local function realmad(a: vec2, b: vec2, c: vec2): vec2
	return -c + a * b;
end

local function dm(s: vec2, t: vec2, u: vec2)
	local x = s:Dot(t)
	assert(x == 13)

	local t = u:Min(s)
	assert(t.X == 5)
	assert(t.Y == 4)
end

local s: vec2 = vec2(5, 4)
local t: vec2 = vec2(1, 2)
local u: vec2 = vec2(10, 20)

local x: vec2 = realmad(s, t, u)

assert(x.X == -5)
assert(x.Y == -12)

dm(s, t, u)

local function mu(v: vec2)
	assert(v.Magnitude == 2)
	assert(v.Unit.X == 0)
	assert(v.Unit.Y == 1)
end

mu(vec2(0, 2))

local v1: vertex = vertex(vector.create(1, 2, 3), vector.create(0.5, 0, 0.5), vec2(0.25, 0.5))

assert(v1.pos.X == 1 and v1.pos.Y == 2 and v1.pos.Z == 3)
assert(v1.normal.x == 0.5 and v1.normal.Y == 0 and v1.normal.Z == 0.5)
assert(v1.uv.X == 0.25)
assert(v1.uv.Y == 0.5)

local function vertextest1(v: vertex)
	return v.uv.X * v1.pos:Dot(v1.normal)
end

assert(vertextest1(v1) == 0.5)

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This tests that the lua_*upval() APIs work correctly even with debug info disabled
local foo = 5
function clo_test()
    -- so `foo` gets captured as an upval
    print(foo)
    -- yield so we can look at clo_test's upvalues
    coroutine.yield()
end

clo_test()

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print("testing pcall")

function striplines(v)
	if type(v) == "string" then
		return (v:gsub("pcall%.luau:%d+", "pcall.luau:000"))
	end
	return v
end

function checkresults(e, ...)
	local t = table.pack(...)
	assert(t.n == #e)
	for i=1,t.n do
		assert(striplines(t[i]) == e[i])
	end
end

function checkerror(...)
	local t = table.pack(...)
	assert(t.n == 2)
	assert(t[1] == false)
	assert(type(t[2]) == "string")
end

function corun(f)
	local co = coroutine.create(f)
	local res = {}
	while coroutine.status(co) == "suspended" do
		res = {coroutine.resume(co)}
	end
	assert(coroutine.status(co) == "dead")
	return table.unpack(res)
end

function colog(f)
	local co = coroutine.create(f)
	local res = {}
	while coroutine.status(co) == "suspended" do
		local run = {coroutine.resume(co)}
		if run[1] then
			table.insert(res, coroutine.status(co) == "suspended" and "yield" or "return");
		else
			table.insert(res, "error");
		end
		table.move(run, 2, #run, 1 + #res, res) -- equivalent to table.append(res, run)
		print(coroutine.status(co), table.unpack(res))
	end
	assert(coroutine.status(co) == "dead")
	return table.unpack(res)
end

local function run_base_tests()
	-- basic behavior tests - no error/yielding, just checking argument passing
	checkresults({ true, 42 }, pcall(function() return 42 end))
	checkresults({ true, 1, 2, 42 }, pcall(function(a, b) return a, b, 42 end, 1, 2))
	checkresults({ true, 2 }, pcall(function(...) return select('#', ...) end, 1, 2))

	-- the argument could be a C function or a callable
	checkresults({ true, 42 }, pcall(math.abs, -42))
	checkresults({ true, 42 }, pcall(setmetatable({}, { __call = function(self, arg) return math.abs(arg) end }), -42))

	-- basic error tests - including interpreter errors and errors generated by C APIs
	checkerror(pcall(function() local a = nil / 5 end))
	checkerror(pcall(function() select(-100) end))

	do
		-- complex error tests - stack overflow, and stack overflow through pcall
		function stackinfinite() return stackinfinite() end
		checkerror(pcall(stackinfinite))

		function stackover() return pcall(stackover) end
		local res = {pcall(stackover)}
		assert(#res == 10000) -- stack limit (LUAI_MAXCALLS is 20000 and we use 2 calls per recursion)
	end

	-- yield tests
	checkresults({ "yield", "return", true, 42 }, colog(function() return pcall(function() coroutine.yield() return 42 end) end))
	checkresults({ "yield", 1, "return", true, 42 }, colog(function() return pcall(function() coroutine.yield(1) return 42 end) end))
	checkresults({ "yield", 1, 2, 3, "return", true, 42 }, colog(function() return pcall(function() coroutine.yield(1, 2, 3) return 42 end) end))
	checkresults({ "yield", 1, "yield", 2, "yield", 3, "return", true, 42 }, colog(function() return pcall(function() for i=1,3 do coroutine.yield(i) end return 42 end) end))
	checkresults({ "yield", "return", true, 1, 2, 3}, colog(function() return pcall(function() coroutine.yield() return 1, 2, 3 end) end))

	-- recursive yield tests
	checkresults({ "yield", 1, "yield", 2, "return", true, true, 3}, colog(function() return pcall(function() coroutine.yield(1) return pcall(function() coroutine.yield(2) return 3 end) end) end))

	-- error after yield tests
	checkresults({ "yield", "return", false, "pcall.luau:000: foo" }, colog(function() return pcall(function() coroutine.yield() error("foo") end) end))
	checkresults({ "yield", "yield", "return", true, false, "pcall.luau:000: foo" }, colog(function() return pcall(function() coroutine.yield() return pcall(function() coroutine.yield() error("foo") end) end) end))
	checkresults({ "yield", "yield", "return", false, "pcall.luau:000: bar" }, colog(function() return pcall(function() coroutine.yield() pcall(function() coroutine.yield() error("foo") end) error("bar") end) end))

	-- returning lots of results (past MINSTACK limits)
	local res = {pcall(function() return table.unpack(table.create(100, 'a')) end)}
	assert(#res == 101 and res[1] == true and res[2] == 'a' and res[101] == 'a')

	local res = {corun(function() return pcall(function() coroutine.yield() return table.unpack(table.create(100, 'a')) end) end)}
	assert(#res == 102 and res[1] == true and res[2] == true and res[3] == 'a' and res[102] == 'a')

	-- pcall a C function after yield; resume gets multiple C entries this way
	checkresults({ "yield", 1, 2, 3, "return", true }, colog(function() return pcall(coroutine.yield, 1, 2, 3) end))
	checkresults({ "yield", 1, 2, 3, "return", true, true, true }, colog(function() return pcall(pcall, pcall, coroutine.yield, 1, 2, 3) end))
	checkresults({ "yield", "return", true, true, true, 42 }, colog(function() return pcall(pcall, pcall, function() coroutine.yield() return 42 end) end))

	-- xpcall basic tests, including yielding; xpcall uses the same infra as pcall so the main testing opportunity is for error handling
	checkresults({ true, 42 }, xpcall(function() return 42 end, error))
	checkresults({ true, 1, 2, 42 }, xpcall(function(a, b) return a, b, 42 end, error, 1, 2))
	checkresults({ true, 2 }, xpcall(function(...) return select('#', ...) end, error, 1, 2))
	checkresults({ "yield", "return", true, 42 }, colog(function() return xpcall(function() coroutine.yield() return 42 end, error) end))

	-- xpcall immediate error handling
	checkresults({ false, "pcall.luau:000: foo" }, xpcall(function() error("foo") end, function(err) return err end))
	checkresults({ false, "bar" }, xpcall(function() error("foo") end, function(err) return "bar" end))
	checkresults({ false, 1 }, xpcall(function() error("foo") end, function(err) return 1, 2 end))
	checkresults({ false, "pcall.luau:000: foo\npcall.luau:000\npcall.luau:000 function run_base_tests\npcall.luau:000\n" }, xpcall(function() error("foo") end, debug.traceback))
	checkresults({ false, "error in error handling" }, xpcall(function() error("foo") end, function(err) error("bar") end))

	-- xpcall error handling after yields
	checkresults({ "yield", "return", false, "pcall.luau:000: foo" }, colog(function() return xpcall(function() coroutine.yield() error("foo") end, function(err) return err end) end))
	checkresults({ "yield", "return", false, "pcall.luau:000: foo\npcall.luau:000\npcall.luau:000\n" }, colog(function() return xpcall(function() coroutine.yield() error("foo") end, debug.traceback) end))

	-- xpcall error handling during error handling inside xpcall after yields
	checkresults({ "yield", "return", true, false, "error in error handling" }, colog(function() return xpcall(function() return xpcall(function() coroutine.yield() error("foo") end, function(err) error("bar") end) end, error) end))

	-- xpcall + pcall + yield
	checkresults({"yield", 42, "return", true, true, true}, colog(function() return xpcall(pcall, function (...) return ... end, function() return pcall(function() coroutine.yield(42) end) end) end))

	-- xpcall error
	checkresults({ false, "missing argument #2 to 'xpcall' (function expected)" }, pcall(xpcall, function() return 42 end))
	checkresults({ false, "invalid argument #2 to 'xpcall' (function expected, got boolean)" }, pcall(xpcall, function() return 42 end, true))

	-- stack overflow during coroutine resumption
	function weird()
	coroutine.yield(weird)
	weird()
	end

	checkresults({ false, "pcall.luau:000: cannot resume dead coroutine" }, pcall(function() for _ in coroutine.wrap(pcall), weird do end end))

	-- c++ exception
	checkresults({ false, "oops" }, pcall(cxxthrow))

	-- resumeerror
	local co = coroutine.create(function()
		local ok, err = pcall(function()
			coroutine.yield()
		end)
		coroutine.yield()
		return ok, err
	end)

	coroutine.resume(co)
	resumeerror(co, "fail")
	checkresults({ true, false, "fail" }, coroutine.resume(co))

	-- stack overflow needs to happen at the call limit
	local calllimit = 20000
	function recurse(n)
		return n <= 1 and 1 or recurse(n-1) + 1
	end

	function yieldandrecurse(n)
		coroutine.yield()
		recurse(n)
	end

	-- we use one frame for top-level function, one frame for run_base_tests and one frame is the service frame for coroutines
	assert(recurse(calllimit - 3) == calllimit - 3)

	-- note that when calling through pcall, pcall eats one more frame
	checkresults({ true, calllimit - 4 }, pcall(recurse, calllimit - 4))
	checkerror(pcall(recurse, calllimit - 3))

	-- xpcall handler runs in context of the stack frame, but this works just fine since we allow extra stack consumption past stack overflow
	checkresults({ false, "ok" }, xpcall(recurse, function() return string.reverse("ko") end, calllimit - 2))

	-- however, if xpcall handler itself runs out of extra stack space, we get "error in error handling"
	checkresults({ false, "error in error handling" }, xpcall(recurse, function() return recurse(calllimit) end, calllimit - 2))

	-- simulate OOM and make sure we can catch it with pcall or xpcall
	checkresults({ false, "not enough memory" }, pcall(function() table.create(1e6) end))
	checkresults({ false, "not enough memory" }, xpcall(function() table.create(1e6) end, function(e) return e end))
	checkresults({ false, "oops" }, xpcall(function() table.create(1e6) end, function(e) return "oops" end))
	checkresults({ false, "error in error handling" }, xpcall(function() error("oops") end, function(e) table.create(1e6) end))
	checkresults({ false, "not enough memory" }, xpcall(function() table.create(1e6) end, function(e) table.create(1e6) end))

	-- Same tests as above are performed using the pcall continuation
	local yieldwithsameresult = coroutine.wrap(function()
		-- xpcall handler runs in context of the stack frame, but this works just fine since we allow extra stack consumption past stack overflow
		checkresults({ false, "ok" }, xpcall(yieldandrecurse, function() return string.reverse("ko") end, calllimit - 2))

		-- however, if xpcall handler itself runs out of extra stack space, we get "error in error handling"
		checkresults({ false, "error in error handling" }, xpcall(yieldandrecurse, function() return recurse(calllimit) end, calllimit - 2))

		-- simulate OOM and make sure we can catch it with pcall or xpcall
		checkresults({ false, "not enough memory" }, pcall(function() coroutine.yield(); table.create(1e6) end))
		checkresults({ false, "not enough memory" }, xpcall(function() coroutine.yield(); table.create(1e6) end, function(e) return e end))
		checkresults({ false, "oops" }, xpcall(function() coroutine.yield(); table.create(1e6) end, function(e) return "oops" end))
		checkresults({ false, "error in error handling" }, xpcall(function() coroutine.yield(); error("oops") end, function(e) table.create(1e6) end))
		checkresults({ false, "not enough memory" }, xpcall(function() coroutine.yield(); table.create(1e6) end, function(e) table.create(1e6) end))

		return 1
	end)

	while yieldwithsameresult() ~= 1 do end
	
	-- check result nil-fill
	local status, res1, res2 = xpcall(function() end, error)
	assert(status == true)
	assert(res1 == nil)
	assert(res2 == nil)

	function getnumber(...) return 1 end
	checkresults({ false, "attempt to call a number value" }, pcall(getnumber()))

	function recursivepcall(...) pcall(recursivepcall) end
	checkresults({ true, 123 }, pcall(function(x) for x in recursivepcall do end; return 123 end))
end

run_base_tests()

co = coroutine.create(function() table.create(1e6) end)
coroutine.resume(co)
checkresults({ false, "not enough memory" }, coroutine.close(co))

-- ensure that pcall and xpcall close upvalues when handling error
local upclo
local function uptest(y)
	local a, b, c, d = 1, 2, 3, 4
	upclo = function()
		local t = table.pack("a", "b", "d", "e", "f", "g", "h", "i")
		assert(a == 1)
		assert(b == 2)
		assert(c == 3)
		assert(d == 4)
		a, b, c, d = table.unpack(t)
		return "ok"
	end
	if y then
		y()
	end
	error("oops")
end

-- ensure that pcall and xpcall close upvalues when handling error (immediate)
do
	upclo = nil
	pcall(uptest, nil)
	assert(upclo() == "ok")
end

do
	upclo = nil
	xpcall(uptest, function(err) end, nil)
	assert(upclo() == "ok")
end

do
	upclo = nil
	xpcall(uptest, function(err) return "e", "e", "e", "e", "e", "e", "e", "e" end, nil)
	assert(upclo() == "ok")
end

-- ensure that pcall and xpcall close upvalues when handling error (deferred)
do
	upclo = nil
	checkresults({"yield", "return", "ok"}, colog(function()
		pcall(uptest, coroutine.yield)
		return upclo()
	end))
end

do
	upclo = nil
	checkresults({"yield", "return", "ok"}, colog(function()
		xpcall(uptest, function(err) end, coroutine.yield)
		return upclo()
	end))
end

do
	upclo = nil
	checkresults({"yield", "return", "ok"}, colog(function()
		xpcall(uptest, function(err) return "e", "e", "e", "e", "e", "e", "e", "e" end, coroutine.yield)
		return upclo()
	end))
end

-- also cover an edge case where xpcall's error handler may want access to the upvalues (immediate + deferred)
do
	local ur
	upclo = nil
	xpcall(uptest, function(err)
		ur = upclo()
	end, nil)
	assert(ur == "ok")
end

do
	local ur
	upclo = nil
	checkresults({"yield", "return"}, colog(function()
		xpcall(uptest, function(err)
			ur = upclo()
		end, coroutine.yield)
	end))
	assert(ur == "ok")
end

-- test stack overflow from a thread that had an error, recovered, and subsequently called coroutine.resume again
if not limitedstack then
	local count = 0
	local function foo()
		count += 1
		pcall(1)   -- create an error
		coroutine.wrap(foo)()   -- call another coroutine
	end
	checkerror(pcall(foo)) -- triggers C stack overflow
	assert(count == 200) -- stack limit (MAXCCALLS) is 200
end

-- protected and regular calls without C stack limit
do
	local function regularadd(depth: number, a: number, b: number): number
		if depth == 0 then return 1 end

		return a + regularadd(depth - 1, b, a + b)
	end

	local function protectedadd(depth: number, a: number, b: number): number
		if depth == 0 then return 1 end

		local result, s = pcall(protectedadd, depth - 1, b, a + b)
		assert(result)
		return a + s
	end

	assert(regularadd(2000, 0, 1) == protectedadd(2000, 0, 1))
end

-- check base tests in deoptimized environment
setfenv(run_base_tests, getfenv())
run_base_tests()

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print('testing pattern matching')

function f(s, p)
  local i,e = string.find(s, p)
  if i then return string.sub(s, i, e) end
end

function f1(s, p)
  p = string.gsub(p, "%%([0-9])", function (s) return "%" .. (s+1) end)
  p = string.gsub(p, "^(^?)", "%1()", 1)
  p = string.gsub(p, "($?)$", "()%1", 1)
  local t = {string.match(s, p)}
  return string.sub(s, t[1], t[#t] - 1)
end

a,b = string.find('', '')    -- empty patterns are tricky
assert(a == 1 and b == 0);
a,b = string.find('alo', '')
assert(a == 1 and b == 0)
a,b = string.find('a\0o a\0o a\0o', 'a', 1)   -- first position
assert(a == 1 and b == 1)
a,b = string.find('a\0o a\0o a\0o', 'a\0o', 2)   -- starts in the middle
assert(a == 5 and b == 7)
a,b = string.find('a\0o a\0o a\0o', 'a\0o', 9)   -- starts in the middle
assert(a == 9 and b == 11)
a,b = string.find('a\0a\0a\0a\0\0ab', '\0ab', 2);  -- finds at the end
assert(a == 9 and b == 11);
a,b = string.find('a\0a\0a\0a\0\0ab', 'b')    -- last position
assert(a == 11 and b == 11)
assert(string.find('a\0a\0a\0a\0\0ab', 'b\0') == nil)   -- check ending
assert(string.find('', '\0') == nil)
assert(string.find('alo123alo', '12') == 4)
assert(string.find('alo123alo', '^12') == nil)

assert(f('aloALO', '%l*') == 'alo')
assert(f('aLo_ALO', '%a*') == 'aLo')

assert(f("  \n\r*&\n\r   xuxu  \n\n", "%g%g%g+") == "xuxu")

assert(f('aaab', 'a*') == 'aaa');
assert(f('aaa', '^.*$') == 'aaa');
assert(f('aaa', 'b*') == '');
assert(f('aaa', 'ab*a') == 'aa')
assert(f('aba', 'ab*a') == 'aba')
assert(f('aaab', 'a+') == 'aaa')
assert(f('aaa', '^.+$') == 'aaa')
assert(f('aaa', 'b+') == nil)
assert(f('aaa', 'ab+a') == nil)
assert(f('aba', 'ab+a') == 'aba')
assert(f('a$a', '.$') == 'a')
assert(f('a$a', '.%$') == 'a$')
assert(f('a$a', '.$.') == 'a$a')
assert(f('a$a', '$$') == nil)
assert(f('a$b', 'a$') == nil)
assert(f('a$a', '$') == '')
assert(f('', 'b*') == '')
assert(f('aaa', 'bb*') == nil)
assert(f('aaab', 'a-') == '')
assert(f('aaa', '^.-$') == 'aaa')
assert(f('aabaaabaaabaaaba', 'b.*b') == 'baaabaaabaaab')
assert(f('aabaaabaaabaaaba', 'b.-b') == 'baaab')
assert(f('alo xo', '.o$') == 'xo')
assert(f(' \n isto � assim', '%S%S*') == 'isto')
assert(f(' \n isto � assim', '%S*$') == 'assim')
assert(f(' \n isto � assim', '[a-z]*$') == 'assim')
assert(f('um caracter ? extra', '[^%sa-z]') == '?')
assert(f('', 'a?') == '')
assert(f('�', '�?') == '�')
assert(f('�bl', '�?b?l?') == '�bl')
assert(f('  �bl', '�?b?l?') == '')
assert(f('aa', '^aa?a?a') == 'aa')
assert(f(']]]�b', '[^]]') == '�')
assert(f("0alo alo", "%x*") == "0a")
assert(f("alo alo", "%C+") == "alo alo")
print('+')

assert(f1('alo alx 123 b\0o b\0o', '(..*) %1') == "b\0o b\0o")
assert(f1('axz123= 4= 4 34', '(.+)=(.*)=%2 %1') == '3= 4= 4 3')
assert(f1('=======', '^(=*)=%1$') == '=======')
assert(string.match('==========', '^([=]*)=%1$') == nil)

local function range (i, j)
  if i <= j then
    return i, range(i+1, j)
  end
end

local abc = string.char(range(0, 255));

assert(string.len(abc) == 256)

function strset (p)
  local res = {s=''}
  string.gsub(abc, p, function (c) res.s = res.s .. c end)
  return res.s
end;

assert(string.len(strset('[\200-\210]')) == 11)

assert(strset('[a-z]') == "abcdefghijklmnopqrstuvwxyz")
assert(strset('[a-z%d]') == strset('[%da-uu-z]'))
assert(strset('[a-]') == "-a")
assert(strset('[^%W]') == strset('[%w]'))
assert(strset('[]%%]') == '%]')
assert(strset('[a%-z]') == '-az')
assert(strset('[%^%[%-a%]%-b]') == '-[]^ab')
assert(strset('%Z') == strset('[\1-\255]'))
assert(strset('.') == strset('[\1-\255%z]'))
print('+');

assert(string.match("alo xyzK", "(%w+)K") == "xyz")
assert(string.match("254 K", "(%d*)K") == "")
assert(string.match("alo ", "(%w*)$") == "")
assert(string.match("alo ", "(%w+)$") == nil)
assert(string.find("(�lo)", "%(�") == 1)
local a, b, c, d, e = string.match("�lo alo", "^(((.).).* (%w*))$")
assert(a == '�lo alo' and b == '�l' and c == '�' and d == 'alo' and e == nil)
a, b, c, d  = string.match('0123456789', '(.+(.?)())')
assert(a == '0123456789' and b == '' and c == 11 and d == nil)
print('+')

assert(string.gsub('�lo �lo', '�', 'x') == 'xlo xlo')
assert(string.gsub('alo �lo  ', ' +$', '') == 'alo �lo')  -- trim
assert(string.gsub('  alo alo  ', '^%s*(.-)%s*$', '%1') == 'alo alo')  -- double trim
assert(string.gsub('alo  alo  \n 123\n ', '%s+', ' ') == 'alo alo 123 ')
t = "ab� d"
a, b = string.gsub(t, '(.)', '%1@')
assert('@'..a == string.gsub(t, '', '@') and b == 5)
a, b = string.gsub('ab�d', '(.)', '%0@', 2)
assert(a == 'a@b@�d' and b == 2)
assert(string.gsub('alo alo', '()[al]', '%1') == '12o 56o')
assert(string.gsub("abc=xyz", "(%w*)(%p)(%w+)", "%3%2%1-%0") ==
              "xyz=abc-abc=xyz")
assert(string.gsub("abc", "%w", "%1%0") == "aabbcc")
assert(string.gsub("abc", "%w+", "%0%1") == "abcabc")
assert(string.gsub('���', '$', '\0��') == '���\0��')
assert(string.gsub('', '^', 'r') == 'r')
assert(string.gsub('', '$', 'r') == 'r')
print('+')

assert(string.gsub("um (dois) tres (quatro)", "(%(%w+%))", string.upper) ==
            "um (DOIS) tres (QUATRO)")

do
  local function setglobal (n,v) rawset(_G, n, v) end
  string.gsub("a=roberto,roberto=a", "(%w+)=(%w%w*)", setglobal)
  assert(_G.a=="roberto" and _G.roberto=="a")
end

function f(a,b) return string.gsub(a,'.',b) end
assert(string.gsub("trocar tudo em |teste|b| � |beleza|al|", "|([^|]*)|([^|]*)|", f) ==
            "trocar tudo em bbbbb � alalalalalal")

local function dostring (s) return loadstring(s)() or "" end
assert(string.gsub("alo $a=1$ novamente $return a$", "$([^$]*)%$", dostring) ==
            "alo  novamente 1")

x = string.gsub("$x=string.gsub('alo', '.', string.upper)$ assim vai para $return x$",
         "$([^$]*)%$", dostring)
assert(x == ' assim vai para ALO')

t = {}
s = 'a alo jose  joao'
r = string.gsub(s, '()(%w+)()', function (a,w,b)
      assert(string.len(w) == b-a);
      t[a] = b-a;
    end)
assert(s == r and t[1] == 1 and t[3] == 3 and t[7] == 4 and t[13] == 4)


function isbalanced (s)
  return string.find(string.gsub(s, "%b()", ""), "[()]") == nil
end

assert(isbalanced("(9 ((8))(\0) 7) \0\0 a b ()(c)() a"))
assert(not isbalanced("(9 ((8) 7) a b (\0 c) a"))
assert(string.gsub("alo 'oi' alo", "%b''", '"') == 'alo " alo')


local t = {"apple", "orange", "lime"; n=0}
assert(string.gsub("x and x and x", "x", function () t.n=t.n+1; return t[t.n] end)
        == "apple and orange and lime")

t = {n=0}
string.gsub("first second word", "%w%w*", function (w) t.n=t.n+1; t[t.n] = w end)
assert(t[1] == "first" and t[2] == "second" and t[3] == "word" and t.n == 3)

t = {n=0}
assert(string.gsub("first second word", "%w+",
         function (w) t.n=t.n+1; t[t.n] = w end, 2) == "first second word")
assert(t[1] == "first" and t[2] == "second" and t[3] == nil)

assert(not pcall(string.gsub, "alo", "(.", print))
assert(not pcall(string.gsub, "alo", ".)", print))
assert(not pcall(string.gsub, "alo", "(.", {}))
assert(not pcall(string.gsub, "alo", "(.)", "%2"))
assert(not pcall(string.gsub, "alo", "(%1)", "a"))
assert(not pcall(string.gsub, "alo", "(%0)", "a"))

-- big strings
local a = string.rep('a', 300000)
assert(string.find(a, '^a*.?$'))
assert(not string.find(a, '^a*.?b$'))
assert(string.find(a, '^a-.?$'))

-- deep nest of gsubs
function rev (s)
  return string.gsub(s, "(.)(.+)", function (c,s1) return rev(s1)..c end)
end

local x = string.rep('012345', 10)
assert(rev(rev(x)) == x)


-- gsub with tables
assert(string.gsub("alo alo", ".", {}) == "alo alo")
assert(string.gsub("alo alo", "(.)", {a="AA", l=""}) == "AAo AAo")
assert(string.gsub("alo alo", "(.).", {a="AA", l="K"}) == "AAo AAo")
assert(string.gsub("alo alo", "((.)(.?))", {al="AA", o=false}) == "AAo AAo")

assert(string.gsub("alo alo", "().", {2,5,6}) == "256 alo")

t = {}; setmetatable(t, {__index = function (t,s) return string.upper(s) end})
assert(string.gsub("a alo b hi", "%w%w+", t) == "a ALO b HI")

-- gsub with patterns that don't have special characters
do
  local function check(s, p, r, n, er, en)
    local a, b = string.gsub(s, p, r, n)
    assert(a == er and b == en)
  end

  check("hello world", "o", "0", nil, "hell0 w0rld", 2)
  check("hello world", " ", "", nil, "helloworld", 1)
  check("hello world", "world", "there", nil, "hello there", 1)
  check("hello world", "xyz", "abc", nil, "hello world", 0)
  check("", "a", "b", nil, "", 0)
  check("a", "a", "b", nil, "b", 1)
  check("aaa", "aa", "b", nil, "ba", 1)
  check("aaaa", "aa", "b", nil, "bb", 2)
  check("abab", "aba", "x", nil, "xb", 1)
  check("ab", "abc", "x", nil, "ab", 0)
  check(",,,", ",", "", nil, "", 3)
  check("a,b,c", ",", ";", 1, "a;b,c", 1)
  check("a,b,c", ",", ";", 0, "a,b,c", 0)
  check("a,b,c", ",", ";", -1, "a,b,c", 0)
  check("a b c", " ", 5, nil, "a5b5c", 2)
  check("a b", " ", "%0%0", nil, "a  b", 1)
  check("a b", " ", "%1", nil, "a b", 1)
  check("a b", " ", "<%%>", nil, "a<%>b", 1)
  check("a b c", " ", {[" "] = "_"}, nil, "a_b_c", 2)
  check("a b c", " ", {}, nil, "a b c", 2)
  check("a b c", " ", function(m) return "[" .. m .. "]" end, nil, "a[ ]b[ ]c", 2)
  check("a b c", " ", function() return false end, nil, "a b c", 2)
  check("a\0b\0c", "\0", "-", nil, "a-b-c", 2)
  check("a\0\0b", "\0\0", "-", nil, "a-b", 1)
  check("a]b", "]", "x", nil, "axb", 1)
  check("hello", "hello", "", nil, "", 1)
  check("abcabd", "abd", "x", nil, "abcx", 1)
  check("xabc", "abc", "y", nil, "xy", 1)
  check("abxab", "ab", "-", nil, "-x-", 2)
  check("aYbaXb", "aXb", "-", nil, "aYb-", 1)
  check("abcab", "abc", "Z", nil, "Zab", 1)
  check("aaab", "aab", "x", nil, "ax", 1)
  check("ab\0cab\0c", "b\0c", "!", nil, "a!a!", 2)

  assert(not pcall(string.gsub, "a)b", ")", "x"))
  assert(not pcall(string.gsub, "a b", " ", "%2"))
  assert(not pcall(string.gsub, "a b", " ", "%"))
  assert(not pcall(string.gsub, "a b", " ", {[" "] = {}}))
  assert(not pcall(string.gsub, "a b", " ", function() return {} end))
end


-- tests for gmatch
-- assert(string.gfind == string.gmatch)
local a = 0
for i in string.gmatch('abcde', '()') do assert(i == a+1); a=i end
assert(a==6)

t = {n=0}
for w in string.gmatch("first second word", "%w+") do
      t.n=t.n+1; t[t.n] = w
end
assert(t[1] == "first" and t[2] == "second" and t[3] == "word")

t = {3, 6, 9}
for i in string.gmatch ("xuxx uu ppar r", "()(.)%2") do
  assert(i == table.remove(t, 1))
end
assert(table.getn(t) == 0)

t = {}
for i,j in string.gmatch("13 14 10 = 11, 15= 16, 22=23", "(%d+)%s*=%s*(%d+)") do
  t[i] = j
end
a = 0
for k,v in pairs(t) do assert(k+1 == v+0); a=a+1 end
assert(a == 3)


-- tests for `%f' (`frontiers')

assert(string.gsub("aaa aa a aaa a", "%f[%w]a", "x") == "xaa xa x xaa x")
assert(string.gsub("[[]] [][] [[[[", "%f[[].", "x") == "x[]] x]x] x[[[")
assert(string.gsub("01abc45de3", "%f[%d]", ".") == ".01abc.45de.3")
assert(string.gsub("01abc45 de3x", "%f[%D]%w", ".") == "01.bc45 de3.")
assert(string.gsub("function", "%f[\1-\255]%w", ".") == ".unction")
assert(string.gsub("function", "%f[^\1-\255]", ".") == "function.")

assert(string.find("a", "%f[a]") == 1)
assert(string.find("a", "%f[^%z]") == 1)
assert(string.find("a", "%f[^%l]") == 2)
assert(string.find("aba", "%f[a%z]") == 3)
assert(string.find("aba", "%f[%z]") == 4)
assert(not string.find("aba", "%f[%l%z]"))
assert(not string.find("aba", "%f[^%l%z]"))

local i, e = string.find(" alo aalo allo", "%f[%S].-%f[%s].-%f[%S]")
assert(i == 2 and e == 5)
local k = string.match(" alo aalo allo", "%f[%S](.-%f[%s].-%f[%S])")
assert(k == 'alo ')

local a = {1, 5, 9, 14, 17,}
for k in string.gmatch("alo alo th02 is 1hat", "()%f[%w%d]") do
  assert(table.remove(a, 1) == k)
end
assert(#a == 0)


-- malformed patterns
local function malform (p, m)
  m = m or "malformed"
  local r, msg = pcall(string.find, "a", p)
  assert(not r and string.find(msg, m))
end

malform("(.", "unfinished capture")
malform(".)", "invalid pattern capture")
malform("[a")
malform("[]")
malform("[^]")
malform("[a%]")
malform("[a%")
malform("%b")
malform("%ba")
malform("%")
malform("%f", "missing")

-- \0 in patterns
assert(string.match("ab\0\1\2c", "[\0-\2]+") == "\0\1\2")
assert(string.match("ab\0\1\2c", "[\0-\0]+") == "\0")
assert(string.find("b$a", "$\0?") == 2)
assert(string.find("abc\0efg", "%\0") == 4)
assert(string.match("abc\0efg\0\1e\1g", "%b\0\1") == "\0efg\0\1e\1")
assert(string.match("abc\0\0\0", "%\0+") == "\0\0\0")
assert(string.match("abc\0\0\0", "%\0%\0?") == "\0\0")

-- magic char after \0
assert(string.find("abc\0\0","\0.") == 4)
assert(string.find("abcx\0\0abc\0abc","x\0\0abc\0a.") == 4)

return('OK')

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print("testing native code genearation auto-promotion and rebuild")

@native
function sumvectors(start, table)
    local sum = start

    for j = 1,1000 do
        for i, v in table do
            sum = sum + v
        end
    end

    return sum
end

-- function should switch to vectors
function test1(frame)
    local t = {}

    for j = 1, 100 do
        table.insert(t, vector.create(1, 2, 3))
    end

    local res = sumvectors(vector.create(0, 0, 0), t)
    assert(res == vector.create(100000, 200000, 300000))
end

@native
function sumvalues(start, table)
    local sum = start

    for j = 1,1000 do
        for i, v in table do
            sum = sum + v
        end
    end

    return sum
end

-- function is switches between numbers and vectors, so remains on the number-focused path
function test2(frame)
    local usevectors = frame == 1 or frame == 3

    local t = {}

    for j = 1, 100 do
        table.insert(t, if usevectors then vector.create(1, 2, 3) else 1)
    end

    local res = sumvalues(if usevectors then vector.create(0, 0, 0) else 0, t)

    if usevectors then
        assert(res == vector.create(100000, 200000, 300000))
    else
        assert(res == 100000)
    end
end

@native
function sumnumbers(start, table)
    local sum = start

    for j = 1,1000 do
        for i, v in table do
            sum = sum + v
        end
    end

    return sum
end

-- no rebuilds for expected path
function test3(frame)
    local t = {}

    for j = 1, 100 do
        table.insert(t, 1)
    end

    local res = sumnumbers(0, t)
    assert(res == 100000)
end

local Complex = {}

Complex.__add = function(a, b)
    return setmetatable({ re = a.re + b.re, im = a.im + b.im }, Complex)
end

Complex.__mul = function(a, b)
    return setmetatable({ re = a.re * b.re - a.im * b.im, im = a.re * b.im + a.im * b.re }, Complex)
end

@native
function iteratecomplex(c, count)
    local z = c

    for i = 1, count do
        z = z * z + c
    end

    return z
end

-- function is specialized for a generic case
function test4(frame)
    for j = 1, 1000 do
        local z = iteratecomplex(setmetatable({ re = 0, im = 0 }, Complex), 100)
        assert(z.re == 0 and z.im == 0)
    end
end

@native
function scalevectors(start, table, scale)
    local sum = start

    for j = 1,1000 do
        for i, v in table do
            sum = sum + v * scale
        end
    end

    return sum
end

-- function is specialized for a number/vector mixed operation
function test5(frame)
    local t = {}

    for j = 1, 100 do
        table.insert(t, vector.create(1, 2, 3))
    end

    local res = scalevectors(vector.create(0, 0, 0), t, 2)
    assert(res == vector.create(200000, 400000, 600000))
end

@native
function sumcomponents(table)
    local sum = 0

    for j = 1,1000 do
        for i, v in table do
            sum = sum + v.X + v.Y
        end
    end

    return sum
end

-- field access should switch to vectors
function test6(frame)
    local t = {}

    for j = 1, 100 do
        table.insert(t, vector.create(1, 2, 3))
    end

    local res = sumcomponents(t)
    assert(res == 300000)
end

@native
function vec2values(values)
    local sum = 0

    for j = 1,1000 do
        for _, v in values do
            sum += v.X + v:Dot(v)
        end
    end

    return sum
end

-- field access and method call should record the userdata tag and then switch to the host lowering of vec2
-- later, tables with the same field and method go through the fallback
function test7(frame)
    local values = {}

    for j = 1, 100 do
        table.insert(values, vec2(1, 2))
    end

    local expected = 1000 * 100 * (1 + 5)

    if frame >= 5 then
        table.insert(values, { X = 1, Dot = function(self, other) return 2 end })
        expected += 1000 * 3
    end

    local res = vec2values(values)
    assert(res == expected)
end

@native
function vec2operators(values)
    local sum = vec2(0, 0)

    for j = 1,1000 do
        for _, v in values do
            sum = sum + v * v + -v
        end
    end

    return sum
end

-- arithmetic should record the userdata tag and then switch to the host lowering of vec2
function test8(frame)
    local values = {}

    for j = 1, 100 do
        table.insert(values, vec2(1, 2))
    end

    -- each value adds (1 * 1 - 1, 2 * 2 - 2)
    local res = vec2operators(values)
    assert(res.X == 0 and res.Y == 1000 * 100 * 2)
end

@native
function userdatasizes(values)
    local sum = 0

    for j = 1,1000 do
        for _, v in values do
            sum += v.sizeof
        end
    end

    return sum
end

-- field access sees userdata with different tags, so it switches to the generic path
function test9(frame)
    local values = {}

    for j = 1, 50 do
        table.insert(values, vec2(1, 2))
        table.insert(values, vertex(vector.create(0, 0, 0), vector.create(0, 1, 0), vec2(1, 2)))
    end

    local expected = 1000 * 50 * (vec2(1, 2).sizeof + values[2].sizeof)

    local res = userdatasizes(values)
    assert(res == expected)
end

@native
function proxysizes(values)
    local sum = 0

    for j = 1,1000 do
        for _, v in values do
            sum += v.sizeof
        end
    end

    return sum
end

-- field access sees a userdata which doesn't map to a host type, so it switches to the generic path
function test10(frame)
    local proxy = newproxy(true)
    getmetatable(proxy).__index = function(self, key) return 4 end

    local values = {}

    for j = 1, 100 do
        table.insert(values, proxy)
    end

    local res = proxysizes(values)
    assert(res == 1000 * 100 * 4)
end

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print("safeenv reset")

local function envChangeInMetamethod()
	-- declare constant so that at O2 this test doesn't interfere with constant folding which we can't deoptimize
	local ten
	ten = 10

	local a = setmetatable({}, {
		__index = function()
			getfenv().math = { abs = function(n) return n*n end }
			return 2
		end
	})

	local b = a.x

	assert(math.abs(ten) == 100)
end

envChangeInMetamethod()

return"OK"

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print"testing sort"

function checksort(t, f, ...)
  assert(#t == select('#', ...))
  local copy = table.clone(t)
  table.sort(copy, f)
  for i=1,#t do assert(copy[i] == select(i, ...)) end
end

-- basic edge cases
checksort({}, nil)
checksort({1}, nil, 1)

-- small inputs
checksort({1, 2}, nil, 1, 2)
checksort({2, 1}, nil, 1, 2)

checksort({1, 2, 3}, nil, 1, 2, 3)
checksort({2, 1, 3}, nil, 1, 2, 3)
checksort({1, 3, 2}, nil, 1, 2, 3)
checksort({3, 2, 1}, nil, 1, 2, 3)
checksort({3, 1, 2}, nil, 1, 2, 3)

-- "large" input
checksort({3, 8, 1, 7, 10, 2, 5, 4, 9, 6}, nil, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10)
checksort({"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"}, nil, "Apr", "Aug", "Dec", "Feb", "Jan", "Jul", "Jun", "Mar", "May", "Nov", "Oct", "Sep")

-- duplicates
checksort({3, 1, 1, 7, 1, 3, 5, 1, 9, 3}, nil, 1, 1, 1, 1, 3, 3, 3, 5, 7, 9)

-- predicates
checksort({3, 8, 1, 7, 10, 2, 5, 4, 9, 6}, function (a, b) return a > b end, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1)

-- can't sort readonly tables
assert(pcall(table.sort, table.freeze({2, 1})) == false)

-- first argument must be a table, second argument must be nil or function
assert(pcall(table.sort) == false)
assert(pcall(table.sort, "abc") == false)
assert(pcall(table.sort, {}, 42) == false)
assert(pcall(table.sort, {}, {}) == false)

-- legacy Lua tests
function check (a, f)
  f = f or function (x,y) return x<y end;
  for n=table.getn(a),2,-1 do
    assert(not f(a[n], a[n-1]))
  end
end

a = {"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep",
     "Oct", "Nov", "Dec"}

table.sort(a)
check(a)

limit = 30000
if rawget(_G, "_soft") then limit = 5000 end

a = {}
for i=1,limit do
  a[i] = math.random()
end

local x = os.clock()
table.sort(a)
print(string.format("Sorting %d elements in %.2f sec.", limit, os.clock()-x))
check(a)

x = os.clock()
table.sort(a)
print(string.format("Re-sorting %d elements in %.2f sec.", limit, os.clock()-x))
check(a)

a = {}
for i=1,limit do
  a[i] = math.random()
end

x = os.clock(); i=0
table.sort(a, function(x,y) i=i+1; return y<x end)
print(string.format("Invert-sorting other %d elements in %.2f sec., with %i comparisons",
      limit, os.clock()-x, i))
check(a, function(x,y) return y<x end)


table.sort{}  -- empty array

for i=1,limit do a[i] = false end
x = os.clock();
table.sort(a, function(x,y) return nil end)
print(string.format("Sorting %d equal elements in %.2f sec.", limit, os.clock()-x))
check(a, function(x,y) return nil end)
for i,v in pairs(a) do assert(not v or i=='n' and v==limit) end

a = {"álo", "\0first :-)", "alo", "then this one", "45", "and a new"}
table.sort(a)
check(a)

-- check for 'table modified during sorting'
local ok = pcall(table.sort, a, function (x, y)
          loadstring("a[7] = ''")() -- hide the modification from the lexical scope
          collectgarbage()
          return x<y
        end)
assert(not ok)

tt = {__lt = function (a,b) return a.val < b.val end}
a = {}
for i=1,10 do  a[i] = {val=math.random(100)}; setmetatable(a[i], tt); end
table.sort(a)
check(a, tt.__lt)
check(a)

-- force quicksort to degrade to heap sort
do
  -- discover quick sort killer (this triggers heap sort which is what we want more or less; note that the "internal" heap sort iterations will result in a different order that wouldn't fully defeat a vanilla quicksort)
  -- see https://igoro.com/archive/quicksort-killer/
  local keys = {}
  local candidate = 0
  local next = 0

  local t = table.create(100, 0)
  for k in t do
    t[k] = k
  end

  table.sort(t, function (x, y)
    if keys[x] == nil and keys[y] == nil then
      if x == candidate then keys[x] = next else keys[y] = next end
      next += 1
    end

    if keys[x] == nil then
      candidate = x
      return true
    end

    if keys[y] == nil then
      candidate = y
      return false
    end

    return keys[x] < keys[y]
  end)

  -- repeat the sort for the generated sequence; it should produce an integer sequence and trigger heap sort, although we can't confirm the latter
  local arr = table.create(#t)
  for k,v in t do
    arr[v] = k
  end

  table.sort(arr)
  for k in arr do
    assert(arr[k] == k)
  end
end

return"OK"

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print("testing string-number conversion")

-- zero
assert(tostring(0) == "0")
assert(tostring(0/-1) == "-0")

-- specials
assert(tostring(1/0) == "inf")
assert(tostring(-1/0) == "-inf")
assert(tostring(0/0) == "nan")

-- integers
assert(tostring(1) == "1")
assert(tostring(42) == "42")
assert(tostring(-4294967296) == "-4294967296")
assert(tostring(9007199254740991) == "9007199254740991")

-- decimals
assert(tostring(0.5) == "0.5")
assert(tostring(0.1) == "0.1")
assert(tostring(-0.17) == "-0.17")
assert(tostring(math.pi) == "3.141592653589793")

-- scientific
assert(tostring(1e+30) == "1e+30")
assert(tostring(-1e+24) == "-1e+24")

-- fuzzing corpus
-- Note: If the assert below fires it may indicate floating point denormalized values
-- are not handled as expected.
assert(tostring(5.4536123983019448e-311) == "5.453612398302e-311")
assert(tostring(5.4834368411298348e-311) == "5.48343684113e-311")
assert(tostring(4.4154895841930002e-305) == "4.415489584193e-305")
assert(tostring(1125968630513728) == "1125968630513728")
assert(tostring(3.3951932655938423e-313) == "3.3951932656e-313")
assert(tostring(1.625) == "1.625")
assert(tostring(4.9406564584124654e-324) == "5e-324")
assert(tostring(2.0049288280105384) == "2.0049288280105384")
assert(tostring(3.0517578125e-05) == "0.000030517578125")
assert(tostring(1.383544921875) == "1.383544921875")
assert(tostring(3.0053350932691001) == "3.0053350932691")
assert(tostring(0.0001373291015625) == "0.0001373291015625")
assert(tostring(-1.9490628022799998e+289) == "-1.94906280228e+289")
assert(tostring(-0.00610404721867928) == "-0.00610404721867928")
assert(tostring(0.00014495849609375) == "0.00014495849609375")
assert(tostring(0.453125) == "0.453125")
assert(tostring(-4.2375343999999997e+73) == "-4.2375344e+73")
assert(tostring(1.3202313930270133e-192) == "1.3202313930270133e-192")
assert(tostring(3.6984408976312836e+19) == "36984408976312840000")
assert(tostring(2.0563000527063302) == "2.05630005270633")
assert(tostring(4.8970527433648997e-260) == "4.8970527433649e-260")
assert(tostring(1.62890625) == "1.62890625")
assert(tostring(1.1295093211933533e+65) == "1.1295093211933533e+65")

return "OK"

end
local function _f(...)
local function assertEq(left, right)
	assert(typeof(left) == "string", "left is a " .. typeof(left))
	assert(typeof(right) == "string", "right is a " .. typeof(right))

	if left ~= right then
		error(string.format("%q ~= %q", left, right))
	end
end

assertEq(`hello {"world"}`, "hello world")
assertEq(`Welcome {"to"} {"Luau"}!`, "Welcome to Luau!")

assertEq(`2 + 2 = {2 + 2}`, "2 + 2 = 4")

assertEq(`{1} {2} {3} {4} {5} {6} {7}`, "1 2 3 4 5 6 7")

local combo = {5, 2, 8, 9}
assertEq(`The lock combinations are: {table.concat(combo, ", ")}`, "The lock combinations are: 5, 2, 8, 9")

assertEq(`true = {true}`, "true = true")

local name = "Luau"
assertEq(`Welcome to {
	name
}!`, "Welcome to Luau!")

local nameNotConstantEvaluated = (function() return "Luau" end)()
assertEq(`Welcome to {nameNotConstantEvaluated}!`, "Welcome to Luau!")

assertEq(`This {localName} does not exist`, "This nil does not exist")

assertEq(`Welcome to \
{name}!`, "Welcome to \nLuau!")

assertEq(`empty`, "empty")

assertEq(`Escaped brace: \{}`, "Escaped brace: {}")
assertEq(`Escaped brace \{} with {"expression"}`, "Escaped brace {} with expression")
assertEq(`Backslash \ that escapes the space is not a part of the string...`, "Backslash  that escapes the space is not a part of the string...")
assertEq(`Escaped backslash \\`, "Escaped backslash \\")
assertEq(`Escaped backtick: \``, "Escaped backtick: `")

assertEq(`Hello {`from inside {"a nested string"}`}`, "Hello from inside a nested string")

assertEq(`1 {`2 {`3 {4}`}`}`, "1 2 3 4")

local health = 50
assert(`You have {health}% health` == "You have 50% health")

local function shadowsString(string)
	return `Value is {string}`
end

assertEq(shadowsString("hello"), "Value is hello")
assertEq(shadowsString(1), "Value is 1")

assertEq(`\u{0041}\t`, "A\t")

assertEq(`{"5"} + {7} = 12`, "5 + 7 = 12")
assertEq(`\0{123}\0`, "\000123\0")

return "OK"

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print('testing strings and string library')

assert('alo' < 'alo1')
assert('' < 'a')
assert('alo\0alo' < 'alo\0b')
assert('alo\0alo\0\0' > 'alo\0alo\0')
assert('alo' < 'alo\0')
assert('alo\0' > 'alo')
assert('\0' < '\1')
assert('\0\0' < '\0\1')
assert('\1\0a\0a' <= '\1\0a\0a')
assert(not ('\1\0a\0b' <= '\1\0a\0a'))
assert('\0\0\0' < '\0\0\0\0')
assert(not('\0\0\0\0' < '\0\0\0'))
assert('\0\0\0' <= '\0\0\0\0')
assert(not('\0\0\0\0' <= '\0\0\0'))
assert('\0\0\0' <= '\0\0\0')
assert('\0\0\0' >= '\0\0\0')
assert(not ('\0\0b' < '\0\0a\0'))
print('+')

assert(string.sub("123456789",2,4) == "234")
assert(string.sub("123456789",7) == "789")
assert(string.sub("123456789",7,6) == "")
assert(string.sub("123456789",7,7) == "7")
assert(string.sub("123456789",0,0) == "")
assert(string.sub("123456789",-10,10) == "123456789")
assert(string.sub("123456789",1,9) == "123456789")
assert(string.sub("123456789",-10,-20) == "")
assert(string.sub("123456789",-1) == "9")
assert(string.sub("123456789",-4) == "6789")
assert(string.sub("123456789",-6, -4) == "456")
assert(string.sub("\000123456789",3,5) == "234")
assert(("\000123456789"):sub(8) == "789")
print('+')

assert(string.find("123456789", "345") == 3)
a,b = string.find("123456789", "345")
assert(string.sub("123456789", a, b) == "345")
assert(string.find("1234567890123456789", "345", 3) == 3)
assert(string.find("1234567890123456789", "345", 4) == 13)
assert(string.find("1234567890123456789", "346", 4) == nil)
assert(string.find("1234567890123456789", ".45", -9) == 13)
assert(string.find("abcdefg", "\0", 5, 1) == nil)
assert(string.find("", "") == 1)
assert(string.find('', 'aaa', 1) == nil)
assert(('alo(.)alo'):find('(.)', 1, 1) == 4)
assert(string.find('', '1', 2) == nil)
assert(string.find('123', '2', 0) == 2)
print('+')

assert(string.len("") == 0)
assert(string.len("\0\0\0") == 3)
assert(string.len("1234567890") == 10)
assert(string.len(123) == 3)

assert(#"" == 0)
assert(#"\0\0\0" == 3)
assert(#"1234567890" == 10)

assert(string.byte("a") == 97)
assert(string.byte("\xe4") > 127)
assert(string.byte(string.char(255)) == 255)
assert(string.byte(string.char(0)) == 0)
assert(string.byte("\0") == 0)
assert(string.byte("\0\0alo\0x", -1) == string.byte('x'))
assert(string.byte("ba", 2) == 97)
assert(string.byte("\n\n", 2, -1) == 10)
assert(string.byte("\n\n", 2, 2) == 10)
assert(string.byte("") == nil)
assert(string.byte("hi", -3) == nil)
assert(string.byte("hi", 3) == nil)
assert(string.byte("hi", 9, 10) == nil)
assert(string.byte("hi", 2, 1) == nil)
assert(string.char() == "")
assert(string.char(0, 255, 0) == "\0\255\0")
assert(string.char(0, string.byte("\xe4"), 0) == "\0\xe4\0")
assert(string.char(string.byte("\xe4l\0óu", 1, -1)) == "\xe4l\0óu")
assert(string.char(string.byte("\xe4l\0óu", 1, 0)) == "")
assert(string.char(string.byte("\xe4l\0óu", -10, 100)) == "\xe4l\0óu")
assert(pcall(function() return string.char(256) end) == false)
assert(pcall(function() return string.char(-1) end) == false)
print('+')

assert(string.upper("ab\0c") == "AB\0C")
assert(string.lower("\0ABCc%$") == "\0abcc%$")
assert(string.rep('teste', 0) == '')
assert(string.rep('tés\00tê', 2) == 'tés\0têtés\000tê')
assert(string.rep('', 10) == '')
assert(string.rep('', 1e9) == '')
assert(pcall(string.rep, 'x', 2e9) == false)

assert(string.reverse"" == "")
assert(string.reverse"\0\1\2\3" == "\3\2\1\0")
assert(string.reverse"\0001234" == "4321\0")

for i=0,30 do assert(string.len(string.rep('a', i)) == i) end

assert(type(tostring(nil)) == 'string')
assert(type(tostring(12)) == 'string')
assert(''..12 == '12' and type(12 .. '') == 'string')
assert(string.find(tostring{}, 'table:'))
assert(string.find(tostring(print), 'function:'))
assert(tostring(1234567890123) == '1234567890123')
assert(#tostring('\0') == 1)
assert(tostring(true) == "true")
assert(tostring(false) == "false")

function nothing() end

assert(pcall(tostring) == false)
assert(pcall(function() return tostring(nothing()) end) == false)

print('+')

x = '"ílo"\n\\'
assert(string.format('%q%s', x, x) == '"\\"ílo\\"\\\n\\\\""ílo"\n\\')
assert(string.format('%q', "\0") == [["\000"]])
assert(string.format('%q', "\r") == [["\r"]])
assert(string.format("\0%c\0%c%x\0", string.byte("\xe4"), string.byte("b"), 140) ==
              "\0\xe4\0b8c\0")
assert(string.format('') == "")
assert(string.format("%c",34)..string.format("%c",48)..string.format("%c",90)..string.format("%c",100) ==
       string.format("%c%c%c%c", 34, 48, 90, 100))
assert(string.format("%c%c%c%c", 1, 0, 2, 3) == '\1\0\2\3')
assert(string.format("%5c%5c%5c%5c", 1, 0, 2, 3) == '    \1    \0    \2    \3')
assert(string.format("%-5c%-5c%-5c%-5c", 1, 0, 2, 3) == '\1    \0    \2    \3    ')
assert(string.format("%s\0 is not \0%s", 'not be', 'be') == 'not be\0 is not \0be')
assert(string.format("%%%d %010d", 10, 23) == "%10 0000000023")
assert(tonumber(string.format("%f", 10.3)) == 10.3)
x = string.format('"%-50s"', 'a')
assert(#x == 52)
assert(string.sub(x, 1, 4) == '"a  ')

assert(string.format("-%.20s.20s", string.rep("%", 2000)) == "-"..string.rep("%", 20)..".20s")
assert(string.format('"-%20s.20s"', string.rep("%", 2000)) ==
       string.format("%q", "-"..string.rep("%", 2000)..".20s"))

assert(string.format("%o %u %x %X", -1, -1, -1, -1) == "1777777777777777777777 18446744073709551615 ffffffffffffffff FFFFFFFFFFFFFFFF")

assert(string.format("%e %E", 1.5, -1.5) == "1.500000e+00 -1.500000E+00")

assert(pcall(string.format, "%##################d", 1) == false)
assert(pcall(string.format, "%.123d", 1) == false)
assert(pcall(string.format, "%?", 1) == false)

-- longest number that can be formated
assert(string.len(string.format('%99.99f', -1e308)) >= 100)

local function return_one_thing()
	return "hi"
end
local function return_two_nils()
	return nil, nil
end

assert(string.format("%*", return_one_thing()) == "hi")
assert(string.format("%* %*", return_two_nils()) == "nil nil")
assert(pcall(function()
	string.format("%* %* %*", return_two_nils())
end) == false)

assert(string.format("%*", "a\0b\0c") == "a\0b\0c")
assert(string.format("%*", string.rep("doge", 3000)) == string.rep("doge", 3000))
assert(string.format("%*", 42) == "42")
assert(string.format("%*", true) == "true")

assert(string.format("%*", setmetatable({}, { __tostring = function() return "ok" end })) == "ok")

local ud = newproxy(true)
getmetatable(ud).__tostring = function() return "good" end
assert(string.format("%*", ud) == "good")

assert(string.format(string.rep("%*", 100), table.unpack(table.create(100, 1))) == string.rep("1", 100))

do
	local a = "1234567890"
	a = string.format("%*%*%*%*%*", a, a, a, a, a)
	a = string.format("%*%*%*%*%*", a, a, a, a, a)
	a = string.format("%*%*%*%*%*", a, a, a, a, a)
	assert(a == string.rep("1234567890", 125))
end

assert(pcall(function()
	string.format("%#*", "bad form")
end) == false)

assert(loadstring("return 1\n--comentário sem EOL no final")() == 1)


assert(table.concat{} == "")
assert(table.concat({}, 'x') == "")
assert(table.concat({'\0', '\0\1', '\0\1\2'}, '.\0.') == "\0.\0.\0\1.\0.\0\1\2")
local a = {}; for i=1,3000 do a[i] = "xuxu" end
assert(table.concat(a, "123").."123" == string.rep("xuxu123", 3000))
assert(table.concat(a, "b", 20, 20) == "xuxu")
assert(table.concat(a, "", 20, 21) == "xuxuxuxu")
assert(table.concat(a, "", 22, 21) == "")
assert(table.concat(a, "3", 2999) == "xuxu3xuxu")

a = {"a","b","c"}
assert(table.concat(a, ",", 1, 0) == "")
assert(table.concat(a, ",", 1, 1) == "a")
assert(table.concat(a, ",", 1, 2) == "a,b")
assert(table.concat(a, ",", 2) == "b,c")
assert(table.concat(a, ",", 3) == "c")
assert(table.concat(a, ",", 4) == "")

-- string.split
do
  local function eq(a, b)
    if #a ~= #b then
      return false
    end
    for i=1,#a do
      if a[i] ~= b[i] then
        return false
      end
    end
    return true
  end

  assert(eq(string.split("abc", ""), {'a', 'b', 'c'}))
  assert(eq(string.split("abc", "b"), {'a', 'c'}))
  assert(eq(string.split("abc", "d"), {'abc'}))
  assert(eq(string.split("abc", "c"), {'ab', ''}))
  assert(eq(string.split("a,b,c"), {'a', 'b', 'c'}))
  assert(eq(string.split("", ""), {}))
  assert(eq(string.split("", ","), {''}))
  assert(eq(string.split(",", ","), {'', ''}))
  assert(eq(string.split(",a,,b,", ","), {'', 'a', '', 'b', ''}))
  assert(eq(string.split("abc", "abcd"), {'abc'}))
  assert(eq(string.split("abc", "abc"), {'', ''}))
  assert(eq(string.split("aaaa", "aa"), {'', '', ''}))
  assert(eq(string.split("aaa", "aa"), {'', 'a'}))
  assert(eq(string.split("abababa", "aba"), {'', 'b', ''}))
  assert(eq(string.split("aabaab", "ab"), {'a', 'a', ''}))
  assert(eq(string.split("aXa,aba", "aba"), {'aXa,', ''}))
  assert(eq(string.split("aaaa", "aab"), {'aaaa'}))
  assert(eq(string.split("a\r\nb\rc\n\r\nd", "\r\n"), {'a', 'b\rc\n', 'd'}))
  assert(eq(string.split("a\0b\0\0c", "\0"), {'a', 'b', '', 'c'}))
  assert(eq(string.split("a\0\0b\0c", "\0\0"), {'a', 'b\0c'}))
  assert(eq(string.split("a\0b", ""), {'a', '\0', 'b'}))

  local long = string.rep("x", 1000)
  local parts = string.split(table.concat(table.create(100, long), ";"), ";")
  assert(#parts == 100)
  for i=1,#parts do
    assert(parts[i] == long)
  end
end

-- validate that variadic string fast calls get correct number of arguments
local function chr1(c)
  return string.char(tonumber(c));
end

assert(chr1("0") == "\0")

--[[
local locales = { "ptb", "ISO-8859-1", "pt_BR" }
local function trylocale (w)
  for _, l in ipairs(locales) do
    if os.setlocale(l, w) then return true end
  end
  return false
end

if not trylocale("collate")  then
  print("locale not supported")
else
  assert("alo" < "álo" and "álo" < "amo")
end

if not trylocale("ctype") then
  print("locale not supported")
else
  assert(string.gsub("áéíóú", "%a", "x") == "xxxxx")
  assert(string.gsub("áÁéÉ", "%l", "x") == "xÁxÉ")
  assert(string.gsub("áÁéÉ", "%u", "x") == "áxéx")
  assert(string.upper"áÁé{xuxu}ção" == "ÁÁÉ{XUXU}ÇÃO")
end

os.setlocale("C")
assert(os.setlocale() == 'C')
assert(os.setlocale(nil, "numeric") == 'C')
]]--

return('OK')



end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print('testing tables, next, and for')

local unpack = table.unpack

-- testing table.insert return value
assert(select('#', table.insert({}, 42)) == 0)

local a = {}

-- make sure table has lots of space in hash part
for i=1,100 do a[i.."+"] = true end
for i=1,100 do a[i.."+"] = nil end
-- fill hash part with numeric indices testing size operator
for i=1,100 do
  a[i] = true
  assert(#a == i)
end


if T then
-- testing table sizes

local l2 = math.log(2)
local function log2 (x) return math.log(x)/l2 end

local function mp2 (n)   -- minimum power of 2 >= n
  local mp = 2^math.ceil(log2(n))
  assert(n == 0 or (mp/2 < n and n <= mp))
  return mp
end

local function fb (n)
  local r, nn = T.int2fb(n)
  assert(r < 256)
  return nn
end

-- test fb function
local a = 1
local lim = 2^30
while a < lim do
  local n = fb(a)
  assert(a <= n and n <= a*1.125)
  a = math.ceil(a*1.3)
end

 
local function check (t, na, nh)
  local a, h = T.querytab(t)
  if a ~= na or h ~= nh then
    print(na, nh, a, h)
    assert(nil)
  end
end

-- testing constructor sizes
local lim = 40
local s = 'return {'
for i=1,lim do
  s = s..i..','
  local s = s
  for k=0,lim do 
    local t = loadstring(s..'}')()
    assert(#t == i)
    check(t, fb(i), mp2(k))
    s = string.format('%sa%d=%d,', s, k, k)
  end
end


-- tests with unknown number of elements
local a = {}
for i=1,lim do a[i] = i end   -- build auxiliary table
for k=0,lim do
  local a = {unpack(a,1,k)}
  assert(#a == k)
  check(a, k, 0)
  a = {1,2,3,unpack(a,1,k)}
  check(a, k+3, 0)
  assert(#a == k + 3)
end


print'+'

-- testing tables dynamically built
local lim = 130

do
  local a = {}; a[2] = 1; check(a, 0, 1)
  a = {}; a[0] = 1; check(a, 0, 1); a[2] = 1; check(a, 0, 2)
  a = {}; a[0] = 1; a[1] = 1; check(a, 1, 1)
  a = {}
  for i = 1,lim do
    a[i] = 1
    assert(#a == i)
    check(a, mp2(i), 0)
  end
end

do
  local a = {}
  for i = 1,lim do
    a['a'..i] = 1
    assert(#a == 0)
    check(a, 0, mp2(i))
  end
end

do
  local a = {}
  for i=1,16 do a[i] = i end
  check(a, 16, 0)
  for i=1,11 do a[i] = nil end
  for i=30,40 do a[i] = nil end   -- force a rehash (?)
  check(a, 0, 8)
  a[10] = 1
  for i=30,40 do a[i] = nil end   -- force a rehash (?)
  check(a, 0, 8)
  for i=1,14 do a[i] = nil end
  for i=30,50 do a[i] = nil end   -- force a rehash (?)
  check(a, 0, 4)
end

do   -- rehash moving elements from array to hash
  local a = {}
  for i = 1, 100 do a[i] = i end
  check(a, 128, 0)

  for i = 5, 95 do a[i] = nil end
  check(a, 128, 0)

  a.x = 1     -- force a re-hash
  check(a, 4, 8)

  for i = 1, 4 do assert(a[i] == i) end
  for i = 5, 95 do assert(a[i] == nil) end
  for i = 96, 100 do assert(a[i] == i) end
  assert(a.x == 1)
end

-- reverse filling
for i=1,lim do
  local a = {}
  for i=i,1,-1 do a[i] = i end   -- fill in reverse
  check(a, mp2(i), 0)
end

-- size tests for vararg
lim = 35
function foo (n, ...)
  local arg = {...}
  check(arg, n, 0)
  assert(select('#', ...) == n)
  arg[n+1] = true
  check(arg, mp2(n+1), 0)
  arg.x = true
  check(arg, mp2(n+1), 1)
end
local a = {}
for i=1,lim do a[i] = true; foo(i, unpack(a)) end

end


-- test size operation on empty tables
assert(#{} == 0)
assert(#{nil} == 0)
assert(#{nil, nil} == 0)
assert(#{nil, nil, nil} == 0)
assert(#{nil, nil, nil, nil} == 0)
print'+'


local nofind = {}

a,b,c = 1,2,3
a,b,c = nil

local function find (name)
  local n,v
  while 1 do
    n,v = next(_G, n)
    if not n then return nofind end
    assert(v ~= nil)
    if n == name then return v end
  end
end

local function find1 (name)
  for n,v in pairs(_G) do
    if n==name then return v end
  end
  return nil  -- not found
end

do   -- create 10000 new global variables
  for i=1,10000 do _G[i] = i end
end


a = {x=90, y=8, z=23}
assert(table.foreach(a, function(i,v) if i=='x' then return v end end) == 90)
assert(table.foreach(a, function(i,v) if i=='a' then return v end end) == nil)
table.foreach({}, error)

table.foreachi({x=10, y=20}, error)
local a = {n = 1}
table.foreachi({n=3}, function (i, v)
  assert(a.n == i and not v)
  a.n=a.n+1
end)
a = {10,20,30,nil,50}
table.foreachi(a, function (i,v) assert(a[i] == v) end)
assert(table.foreachi({'a', 'b', 'c'}, function (i,v)
         if i==2 then return v end
       end) == 'b')


-- assert(print==find("print") and print == find1("print"))
-- assert(_G["print"]==find("print"))
-- assert(assert==find1("assert"))
assert(nofind==find("return"))
assert(not find1("return"))
_G["ret" .. "urn"] = nil
assert(nofind==find("return"))
_G["xxx"] = 1
-- assert(xxx==find("xxx"))
print('+')

a = {}
for i=0,10000 do
  if i % 10 ~= 0 then
    a['x'..i] = i
  end
end

n = {n=0}
for i,v in pairs(a) do
  n.n = n.n+1
  assert(i and v and a[i] == v)
end
assert(n.n == 9000)
a = nil

-- remove those 10000 new global variables
for i=1,10000 do _G[i] = nil end

do   -- clear global table
  local a = {}
  local preserve = {io = 1, string = 1, debug = 1, os = 1,
                    coroutine = 1, table = 1, math = 1}
  for n,v in pairs(_G) do a[n]=v end
  for n,v in pairs(a) do
    if not preserve[n] and type(v) ~= "function" and
       not string.find(n, "^[%u_]") then
     _G[n] = nil
    end
    collectgarbage()
  end
end

local function foo ()
  local getfenv, setfenv, assert, next =
        getfenv, setfenv, assert, next
  local n = {gl1=3}
  setfenv(foo, n)
  assert(getfenv(foo) == getfenv(1))
  assert(getfenv(foo) == n)
  assert(print == nil and gl1 == 3)
  gl1 = nil
  gl = 1
  assert(n.gl == 1 and next(n, 'gl') == nil)
end
foo()

print'+'

local function checknext (a)
  local b = {}
  table.foreach(a, function (k,v) b[k] = v end)
  for k,v in pairs(b) do assert(a[k] == v) end
  for k,v in pairs(a) do assert(b[k] == v) end
  b = {}
  do local k,v = next(a); while k do b[k] = v; k,v = next(a,k) end end
  for k,v in pairs(b) do assert(a[k] == v) end
  for k,v in pairs(a) do assert(b[k] == v) end
end

checknext{1,x=1,y=2,z=3}
checknext{1,2,x=1,y=2,z=3}
checknext{1,2,3,x=1,y=2,z=3}
checknext{1,2,3,4,x=1,y=2,z=3}
checknext{1,2,3,4,5,x=1,y=2,z=3}

assert(table.getn{} == 0)
assert(table.getn{[-1] = 2} == 0)
assert(table.getn{1,2,3,nil,nil} == 3)
for i=0,40 do
  local a = {}
  for j=1,i do a[j]=j end
  assert(table.getn(a) == i)
end


assert(table.maxn{} == 0)
assert(table.maxn{[-100] = 1} == 0)
assert(table.maxn{["1000"] = true} == 0)
assert(table.maxn{["1000"] = true, [24.5] = 3} == 24.5)
assert(table.maxn{[1000] = true} == 1000)
assert(table.maxn{[10] = true, [100*math.pi] = print} == 100*math.pi)
a = {[10] = 1, [20] = 2}
a[20] = nil
assert(table.maxn(a) == 10)


-- int overflow
a = {}
for i=0,50 do a[math.pow(2,i)] = true end
assert(a[table.getn(a)])

print("+")


-- erasing values
local t = {[{1}] = 1, [{2}] = 2, [string.rep("x ", 4)] = 3,
           [100.3] = 4, [4] = 5}

local n = 0
for k, v in pairs( t ) do
  n = n+1
  assert(t[k] == v)
  t[k] = nil
  collectgarbage()
  assert(t[k] == nil)
end
assert(n == 5)


local function test (a)
  table.insert(a, 10); table.insert(a, 2, 20);
  table.insert(a, 1, -1); table.insert(a, 40);
  table.insert(a, table.getn(a)+1, 50)
  table.insert(a, 2, -2)
  assert(table.remove(a,1) == -1)
  assert(table.remove(a,1) == -2)
  assert(table.remove(a,1) == 10)
  assert(table.remove(a,1) == 20)
  assert(table.remove(a,1) == 40)
  assert(table.remove(a,1) == 50)
  assert(table.remove(a,1) == nil)
end

a = {n=0, [-7] = "ban"}
test(a)
assert(a.n == 0 and a[-7] == "ban")

a = {[-7] = "ban"};
test(a)
assert(a.n == nil and table.getn(a) == 0 and a[-7] == "ban")


table.insert(a, 1, 10); table.insert(a, 1, 20); table.insert(a, 1, -1)
assert(table.remove(a) == 10)
assert(table.remove(a) == 20)
assert(table.remove(a) == -1)

a = {'c', 'd'}
table.insert(a, 3, 'a')
table.insert(a, 'b')
assert(table.remove(a, 1) == 'c')
assert(table.remove(a, 1) == 'd')
assert(table.remove(a, 1) == 'a')
assert(table.remove(a, 1) == 'b')
assert(table.getn(a) == 0 and a.n == nil)
print("+")

-- out of range insertion
a = {1, 2, 3}
table.insert(a, 0, 0)
assert(a[0] == 0 and table.concat(a) == "123")
table.insert(a, 10, 10)
assert(a[0] == 0 and table.concat(a) == "123" and table.maxn(a) == 10 and a[10] == 10)
table.insert(a, -10^9, 42)
assert(a[0] == 0 and table.concat(a) == "123" and table.maxn(a) == 10 and a[10] == 10 and a[-10^9] == 42)
table.insert(a, 0 / 0, 42) -- platform-dependent behavior atm so hard to validate

a = {}
for i=1,1000 do
  a[i] = i; a[i-1] = nil
end
assert(next(a,nil) == 1000 and next(a,1000) == nil)

assert(next({}) == nil)
assert(next({}, nil) == nil)

-- testing table.create and table.find
do
  local t = table.create(5)
  assert(#t == 0) -- filled with nil!
  t[5] = 5
  assert(#t == 5) -- magic

  local t2 = table.create(5, "nice")
  assert(table.concat(t2,"!") == "nice!nice!nice!nice!nice")

  assert(table.find(t2, "nice") == 1)
  assert(table.find(t2, "nice", 5) == 5)
  assert(table.find(t2, "nice", 6) == nil)

  assert(table.find({false, true}, true) == 2)

  -- make sure table.find checks the hash portion as well
  assert(table.find({[(2)] = true}, true, 2) == 2)

  -- table.find respects __eq
  local objameta = {
      __eq = function(a, b)
        return a.x == b.x and a.y == b.y
      end
    }
  local function makeobja(x, y)
    return setmetatable({x=x, y=y}, objameta)
  end

  local t3 = {}
  table.insert(t3, makeobja(1, 2))
  table.insert(t3, makeobja(2, 3))
  table.insert(t3, makeobja(3, 4))

  assert(table.find(t3, t3[1]) == 1)
  assert(table.find(t3, t3[2]) == 2)
  assert(table.find(t3, t3[3]) == 3)

  -- table.find respects __eq effects
  local function addnrec(n)
      return if n == 1 then 1 else n + addnrec(n - 1)
  end

  local objbmeta = {
      __eq = function(a, b)
        return addnrec(a.d) == addnrec(b.d)
      end
    }
  local function makeobjb(d)
    return setmetatable({d=d}, objbmeta)
  end

  local o = makeobjb(20)
  local t4 = {o, o, o, o, o, o, o, o}

  assert(table.find(t4, makeobjb(20)) == 1)
  assert(table.find(t4, makeobjb(500)) == nil)
end

-- test table.concat
do
  -- regular usage
  assert(table.concat({}) == "")
  assert(table.concat({}, ",") == "")
  assert(table.concat({"a", "b", "c"}, ",") == "a,b,c")
  assert(table.concat({"a", "b", "c"}, ",", 2) == "b,c")
  assert(table.concat({"a", "b", "c"}, ",", 1, 2) == "a,b")

  -- hash elements
  local t = {}
  t[123] = "a"
  t[124] = "b"

  assert(table.concat(t) == "")
  assert(table.concat(t, ",", 123, 124) == "a,b")
  assert(table.concat(t, ",", 123, 123) == "a")

  -- numeric values
  assert(table.concat({1, 2, 3}, ",") == "1,2,3")
  assert(table.concat({"a", 2, "c"}, ",") == "a,2,c")

  -- error cases
  assert(pcall(table.concat, "") == false)
  assert(pcall(table.concat, t, false) == false)
  assert(pcall(table.concat, t, ",", 1, 100) == false)
end

-- test indexing with strings that have zeroes embedded in them
do
	local t = {}
	t['start\0end'] = 1
	t['start'] = 2
	assert(t['start\0end'] == 1)
	assert(t['start'] == 2)
end

-- test table freezing
do
  local t = {}
  assert(not table.isfrozen(t))
  t[1] = 1
  t.a = 2

  -- basic freeze test to validate invariants
  assert(table.freeze(t) == t)
  assert(table.isfrozen(t))
  assert(not pcall(rawset, t, 1, 2))
  assert(not pcall(rawset, t, "a", 2))
  assert(not pcall(function() t.a = 3 end))
  assert(not pcall(function() t[1] = 3 end))
  assert(not pcall(setmetatable, t, {}))
  assert(not pcall(table.freeze, t)) -- already frozen

  -- can't freeze tables with protected metatable
  local t = {}
  setmetatable(t, { __metatable = "nope" })
  assert(not pcall(table.freeze, t))
  assert(not table.isfrozen(t))

  -- note that it's valid to freeze a table with a metatable and protect it later, freeze doesn't freeze metatable automatically
  local mt = {}
  local t = setmetatable({}, mt)
  table.freeze(t)
  mt.__metatable = "nope"
  assert(table.isfrozen(t))
  assert(getmetatable(t) == "nope")
end

-- test #t
do
  local t = table.create(10, 1)
  assert(#t == 10)
  t[5] = nil
  assert(#t == 10)
  t[10] = nil
  assert(#t == 9)
  t[9] = nil
  t[8] = nil
  assert(#t == 7)

  t = table.create(10)
  assert(#t == 0)
  t[1] = 1
  assert(#t == 1)
  t[2] = 1
  assert(#t == 2)
  t[3] = 1
  t[4] = 1
  assert(#t == 4)

  t = table.create(10)
  assert(#t == 0)
  table.insert(t, 1)
  assert(#t == 1)
  table.insert(t, 1)
  assert(#t == 2)
  table.insert(t, 1)
  table.insert(t, 1)
  assert(#t == 4)

  t = table.create(10, 1)
  assert(#t == 10)
  table.remove(t)
  assert(#t == 9)
  table.remove(t)
  table.remove(t)
  assert(#t == 7)
end

-- test clone
do
  local t = {a = 1, b = 2, 3, 4, 5}
  local tt = table.clone(t)

  assert(#tt == 3)
  assert(tt.a == 1 and tt.b == 2)

  t.c = 3
  assert(tt.c == nil)

  t = table.freeze({"test"})
  tt = table.clone(t)
  assert(table.isfrozen(t) and not table.isfrozen(tt))

  t = setmetatable({}, {})
  tt = table.clone(t)
  assert(getmetatable(t) == getmetatable(tt))

  t = setmetatable({}, {__metatable = "protected"})
  assert(not pcall(table.clone, t))

  function order(t)
    local r = ''
    for k,v in pairs(t) do
      r ..= tostring(v)
    end
    return v
  end

  t = {a = 1, b = 2, c = 3, d = 4, e = 5, f = 6}
  tt = table.clone(t)
  assert(order(t) == order(tt))

  assert(not pcall(table.clone))
  assert(not pcall(table.clone, 42))
end

-- test boundary invariant maintenance during rehash
do
  local arr = table.create(5, 42)

  arr[1] = nil
  arr.a = 'a' -- trigger rehash

  assert(#arr == 5) -- technically 0 is also valid, but it happens to be 5 because array capacity is 5
end

-- test appending to a sparse array that can shrink during rehash
for tsize = 1,32 do
  local arr = table.create(tsize, 42)

  for i = 1,tsize - 1 do
    arr[i] = nil
  end

  assert(#arr == tsize)
  table.insert(arr, 43)
  assert(arr[tsize] == 42)
  assert(arr[tsize + 1] == 43)
end

-- test sparse appends switching into an array
for tsize = 1,32 do
  local t = {}

  for i = 2,tsize do
    table.insert(t, i, i)
  end

  for i = 2,tsize do
    assert(t[i] == i)
  end
end

-- test boundary invariant maintenance when replacing hash keys
do
  local arr = {}
  arr.a = 'a'
  arr.a = nil
  arr[1] = 1 -- should rehash and resize array part, otherwise # won't find the boundary in array part

  assert(#arr == 1)
end

-- test boundary invariant maintenance when table is filled from the end
do
  local arr = {}
  for i=5,2,-1 do
    arr[i] = i
    assert(#arr == 0)
  end
  arr[1] = 1
  assert(#arr == 5)
end

-- test boundary invariant maintenance when table is filled using SETLIST opcode
do
  local arr = {[2]=2,1}
  assert(#arr == 2)
end

-- test boundary invariant maintenance when table is filled using table.move
do
  local t1 = {1, 2, 3, 4, 5}
  local t2 = {[6] = 6}

  table.move(t1, 1, 5, 1, t2)
  assert(#t2 == 6)
end

-- test boundary invariant in sparse arrays or various kinds
do
  local function obscuredalloc() return {} end

  local bits = 16

  for i = 1, 2^bits - 1 do
      local t1 = obscuredalloc() -- to avoid NEWTABLE guessing correct size

      for k = 1, bits do
          t1[k] = if bit32.extract(i, k - 1) == 1 then true else nil
      end
  end
end

-- test table.unpack fastcall for rejecting large unpacks
do
  local ok, res = pcall(function()
    local a = table.create(7999, 0)
    local b = table.create(8000, 0)

    local at = { table.unpack(a) }
    local bt = { table.unpack(b) }
  end)

  assert(not ok)
end

-- test iteration with lightuserdata keys
do
  function countud()
    local t = {}
    t[makelud(1)] = 1
    t[makelud(2)] = 2

    local count = 0
    for k,v in pairs(t) do
      count += v
    end

    return count
  end

  assert(countud() == 3)
end

-- test iteration with lightuserdata keys with a substituted environment
do
  local env = { makelud = makelud, pairs = pairs }
  setfenv(countud, env)
  assert(countud() == 3)
end

-- test __newindex-as-a-table indirection: this had memory safety bugs in Lua 5.1.0
do
  local hit = false

  local grandparent = {}
  grandparent.__newindex = function(s,k,v)
    assert(k == "foo" and v == 10)
    hit = true
  end

  local parent = {}
  parent.__newindex = parent
  setmetatable(parent, grandparent)

  local child = setmetatable({}, parent)
  child.foo = 10

  assert(hit and child.foo == nil and parent.foo == nil)
end

-- testing next x GC of deleted keys
do
  local co = coroutine.wrap(function (t)
    for k, v in pairs(t) do
        local k1 = next(t)    -- all previous keys were deleted
        assert(k == k1)       -- current key is the first in the table
        t[k] = nil
        local expected = (type(k) == "table" and k[1] or
                          type(k) == "function" and k() or
                          string.sub(k, 1, 1))
        assert(expected == v)
        coroutine.yield(v)
    end
  end)
  local t = {}
  t[{1}] = 1    -- add several unanchored, collectable keys
  t[{2}] = 2
  t[string.rep("a", 50)] = "a"    -- long string
  t[string.rep("b", 50)] = "b"
  t[{3}] = 3
  t[string.rep("c", 10)] = "c"    -- short string
  t[function () return 10 end] = 10
  local count = 7
  while co(t) do
    collectgarbage("collect")   -- collect dead keys
    count = count - 1
  end
  assert(count == 0 and next(t) == nil)    -- traversed the whole table
end
  
-- test error cases for table functions
do
  assert(pcall(table.insert, {}) == false)
  assert(pcall(table.insert, {}, 1, 2, 3) == false)
  assert(pcall(table.insert, table.freeze({1, 2, 3}), 4) == false)
  assert(pcall(table.insert, table.freeze({1, 2, 3}), 1, 4) == false)

  assert(pcall(table.remove, table.freeze({1})) == false)

  assert(pcall(table.concat, {true}) == false)

  assert(pcall(table.create) == false)
  assert(pcall(table.create, -1) == false)
  assert(pcall(table.create, 1e9) == false)

  assert(pcall(table.find, {}, 42, 0) == false)

  assert(pcall(table.clear, table.freeze({})) == false)
end

-- check that namecall lookup doesn't give up on entries missing from cached slot position
do
  for i = 1,10 do
    local t = setmetatable({}, { __index = { foo = 1 }})

    assert(t.foo == 1)

    t[-i] = 2
    t.foo = function(t, i) return -i end

    assert(t:foo(i) == -i)
  end
end

-- check that fast path for table lookup can't be tricked into assuming a light user data with string pointer is a string
assert((function ()
  local t = {}
  t[makelud("hi")] = "no"
  return t.hi
end)() == nil)


-- check that tables with constant keys maintain their insertion/iteration order
-- this is important to maintain for backwards compat
do
  local ordering = {
    foo = 1,
    bar = "string",
    thing = true
  }

  local idx = 1
  for key, val in ordering do
    if idx == 3 then
      assert(key == "foo")
      assert(val == 1)
    elseif idx == 2 then
      assert(key == "bar")
      assert(val == "string")
    elseif idx == 1 then
      assert(key == "thing")
      assert(val == true)
    end

    idx += 1
  end
end

do
  -- any optimization related to constant fields must preserve side effects that may be relied upon
  local should_change = false

  function side_effect()
    should_change = true
  end

  local t = {a = 1, a = side_effect(), a = 3}

  assert(should_change == true)
  assert(t.a == 3)
end

-- constant folding of table properties must respect aliasing: a mutation through
-- one local must be visible when the same table is read through any other local.
do
	-- mutate via alias, read via original
	local t = { a = 32 }
	local copy = t
	copy.a = 1
	assert(t.a == 1)
end

do
	-- mutate via original, read via alias
	local t = { a = 32 }
	local copy = t
	t.a = 1
	assert(copy.a == 1)
end

do
	-- multiple aliases all observe the mutation
	local t = { a = 1 }
	local a1 = t
	local a2 = t
	a2.a = 99
	assert(t.a == 99)
	assert(a1.a == 99)
end

do
	-- tables passed by closure also observe the mutation
	local t = { a = 32 }
	function f()
		return t
	end
	local copy = f()
	copy.a = 1
	assert(t.a == 1)
end

do
	local t = {x = 0}
	while t.x < 10 do
		t.x = t.x + 1
	end
	assert(t.x == 10)
end

do
  local t1 = { a = 1 }
  local t2 = { b = 2 }
  assert(not (t1 == t2))
  assert(t1 ~= t2)
end

do
	local t = { a = 1 }
	local x = t or false
	t.a = 99
	assert(x.a == 99)
end

do
  local function incnext(t, key)
    local k, v = next(t, key)
    if k ~= nil then t[k] = v + 1 end
    return k, v
  end
  local t = { a = 1 }
  for k, v in incnext, t do end
  assert(t.a == 2)
end

do
  local function mutate(x) x.a = 99 end
  local t = { a = 1 }
  mutate((t))
  assert(t.a == 99)
end

do
  local function mutate(x) x.a = 99 end
  local t = { a = 1 }
  mutate(t :: any)
  assert(t.a == 99)
end

do
  local t = { x = 1 }
  local a = (t)
  a.x = 99
  assert(t.x == 99)
end

do
  local t = {x = 1}
  local u = {y = t}
  u.y.x = 99
  assert(t.x == 99)
end

do
  local function foo(u) u.y.x = 99 end
  local t = {x = 1}
  local u = {y = t}
  foo(u)
  assert(t.x == 99)
end

do 
  local mt = { __add = function(t, _) t.x = 99 end }
  local t = { x = 1 }
  setmetatable(t, mt)
  local _ = t + 1
  assert(t.x == 99)
end

do
  local t = {x = 1}
  (if true then t else t)['x'] = 99
  assert(t.x == 99);
  (if false then t else t)['x'] = 1000
  assert(t.x == 1000)
end

do
  local function mutate(x) x.a = 99 end
  local t = { a = 1 }
  mutate(t and t)
  assert(t.a == 99)
end

do
  local function mutate(x) x.a = 99 end
  local t = { a = 1 }
  local x = t or false
  mutate(x)
  assert(t.a == 99)
end

-- freeze a table whose metatable has __mode
do
  local fallback = { value = 123 }
  local mt = setmetatable({ __index = fallback }, { __mode = "v" })
  local object = setmetatable({}, mt)

  table.freeze(mt)
  assert(object.value == 123)

  fallback = nil
  collectgarbage("collect")
  assert(object.value == nil)
end

-- add __mode after freezing
do
  local mode = {}
  local fallback = { value = 123 }
  local mt = setmetatable({ __index = fallback }, mode)
  local object = setmetatable({}, mt)

  table.freeze(mt)
  assert(object.value == 123)

  mode.__mode = "v"
  fallback = nil
  collectgarbage("collect")
  assert(object.value == nil)
end

do
  local t = {}

  t[64] = "item"
  for i = 1,200 do t["key" .. i] = i end

  -- resize the table array part, but force a failure at node reallocation
  setallocationlimit(3000)
  local ok = pcall(table.move, t, 1, 128, 1, t)
  setallocationlimit(0)

  -- table should remain unmodified after that failure
  -- we should see our number/string keys
  assert(not ok)
  assert(t[64] == "item")
  assert(t.key1 == 1)

  -- and the table should remain consistent for iteration
  local seen = {}
  local key = nil

  while true do
    key = next(t, key)
    if key == nil then
      break
    elseif seen[key] then
      assert(false, "found a repeat")
    end

    seen[key] = true
  end
end

do
  local t = table.create(1024, 1)
  t.foo = "foo"
  t.bar = "bar"

  -- make the array sparse
  for i = 257, 1024 do t[i] = nil end

  -- force the reallocation which will shrink the array part and fail
  setallocationlimit(3000)
  local ok = pcall(function() t[1025] = true end)
  setallocationlimit(0)

  assert(not ok)

  assert(t.foo == "foo")
  assert(t.bar == "bar")

  assert(t[1] == 1)
  assert(t[128] == 1)

  assert(t[513] == nil)
end

do
  local t = table.create(1024, 1)

  t.__index = {}

  -- freezing might attempt to restructure the array part
  setallocationlimit(1)
  table.freeze(t)
  setallocationlimit(0)

  -- check allocator path for small blocks
  local t = table.create(2, 1)

  t.__index = {}

  setallocationlimit(1)
  table.freeze(t)
  setallocationlimit(0)
end

return "OK"

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details

-- Generate an error (i.e. throw an exception) inside a tag method which is indirectly called via pcall.
-- This test is meant to detect a regression in handling errors inside a tag method

local status, result

local testtable = {}
setmetatable(testtable, {
    __index = function()
        error("Error")
    end
})

status, result = pcall(function()
    testtable.missingmethod()
end)
assert(status == false)
assert(string.find(result, ":11: Error") ~= nil)

--
local testtable2 = {}
setmetatable(testtable2, {
    __index = function()
        local status, result = pcall(function()
            error("Error")
        end)
        assert(status == false)
        assert(string.find(result, ":26: Error") ~= nil)
        return nil
    end
})

local m2 = testtable2.missingmethod

status, result = pcall(function()
    testtable2.missingmethod()
end)
assert(status == false)
assert(string.find(result, ":37: attempt to call a nil value") ~= nil)

--
local testtable3 = {}
setmetatable(testtable3, { __index = function()
    local status, result = pcall(error, "Error")
    assert(status == false)
    assert(result == "Error")
    return nil
end })

local m3 = testtable3.missingmethod

status, result = pcall(function()
    testtable3.missingmethod()
end)
assert(status == false)
assert(string.find(result, ":54: attempt to call a nil value") ~= nil)

--
local testtable4 = {}
setmetatable(testtable4, {
    __index = function()
        local status, result = pcall(error)
        assert(status == false)
        assert(result == nil)
        return nil
    end
})

local m4 = testtable4.missingmember

status, result = pcall(function()
    testtable4.missingmethod()
end)
assert(status == false)
assert(string.find(result, ":73: attempt to call a nil value") ~= nil)

return('OK')

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
local pack = string.pack
local packsize = string.packsize
local unpack = string.unpack

print "testing pack/unpack"

-- maximum size for integers
local NB = 16

local sizeshort = packsize("h")
local sizeint = packsize("i")
local sizelong = packsize("l")
local sizesize_t = packsize("T")
local sizeLI = packsize("j")
local sizeMI = packsize("l")
local sizefloat = packsize("f")
local sizedouble = packsize("d")
local sizenumber = packsize("n")
local little = (pack("i2", 1) == "\1\0")
local align = packsize("!xXi16")

assert(1 <= sizeshort and sizeshort <= sizeint and sizeint <= sizelong and
       sizefloat <= sizedouble)

print("platform:")
print(string.format(
  "\tshort %d, int %d, long %d, size_t %d, float %d, double %d,\n\z
   \tlua Integer %d, lua Number %d",
   sizeshort, sizeint, sizelong, sizesize_t, sizefloat, sizedouble,
   sizeLI, sizenumber))
print("\t" .. (little and "little" or "big") .. " endian")
print("\talignment: " .. align)


-- check errors in arguments
function checkerror (msg, f, ...)
  local status, err = pcall(f, ...)
  -- print(status, err, msg)
  assert(not status and string.find(err, msg))
end

-- minimum behavior for integer formats
assert(unpack("B", pack("B", 0xff)) == 0xff)
assert(unpack("b", pack("b", 0x7f)) == 0x7f)
assert(unpack("b", pack("b", -0x80)) == -0x80)

assert(unpack("H", pack("H", 0xffff)) == 0xffff)
assert(unpack("h", pack("h", 0x7fff)) == 0x7fff)
assert(unpack("h", pack("h", -0x8000)) == -0x8000)

assert(unpack("L", pack("L", 0xffffffff)) == 0xffffffff)
assert(unpack("l", pack("l", 0x7fffffff)) == 0x7fffffff)
assert(unpack("l", pack("l", -0x80000000)) == -0x80000000)

assert(unpack("J", pack("J", 0xffffffff)) == 0xffffffff)
assert(unpack("j", pack("j", 0x7fffffff)) == 0x7fffffff)
assert(unpack("j", pack("j", -0x80000000)) == -0x80000000)

for i = 1, NB do
  -- small numbers with signal extension ("\xFF...")
  local s = string.rep("\xff", i)
  assert(pack("i" .. i, -1) == s)
  assert(packsize("i" .. i) == #s)
  assert(unpack("i" .. i, s) == -1)

  -- small unsigned number ("\0...\xAA")
  s = "\xAA" .. string.rep("\0", i - 1)
  assert(pack("<I" .. i, 0xAA) == s)
  assert(unpack("<I" .. i, s) == 0xAA)
  assert(pack(">I" .. i, 0xAA) == s:reverse())
  assert(unpack(">I" .. i, s:reverse()) == 0xAA)
end

do
  local lnum = 0x060504030201 -- 48-bit
  local s = pack("<l", lnum)
  assert(unpack("<l", s) == lnum)
  assert(unpack("<i" .. sizeMI + 1, s .. "\0") == lnum)
  assert(unpack("<i" .. sizeMI + 1, s .. "\0") == lnum)

  for i = sizeMI + 1, NB do
    local s = pack("<l", -lnum)
    assert(unpack("<l", s) == -lnum)
    -- strings with (correct) extra bytes
    assert(unpack("<i" .. i, s .. ("\xFF"):rep(i - sizeMI)) == -lnum)
    assert(unpack(">i" .. i, ("\xFF"):rep(i - sizeMI) .. s:reverse()) == -lnum)
    assert(unpack("<I" .. i, s .. ("\0"):rep(i - sizeMI)) == 2^64-lnum)

    -- overflows
    checkerror("does not fit", unpack, "<I" .. i, ("\x00"):rep(i - 1) .. "\1")
    checkerror("does not fit", unpack, ">i" .. i, "\1" .. ("\x00"):rep(i - 1))
  end
end

for i = 1, 4 do
  local lstr = "\1\2\3\4"
  local lnum = 0x04030201
  local n = bit32.band(lnum, bit32.bnot(bit32.lshift(-1, i * 8)))
  local s = string.sub(lstr, 1, i)
  assert(pack("<i" .. i, n) == s)
  assert(pack(">i" .. i, n) == s:reverse())
  assert(unpack(">i" .. i, s:reverse()) == n)
end

-- sign extension
do
  local u = 0xf0
  for i = 1, sizeLI - 1 do
    assert(unpack("<i"..i, "\xf0"..("\xff"):rep(i - 1)) == -16)
    assert(unpack(">I"..i, "\xf0"..("\xff"):rep(i - 1)) == u)
    u = u * 256 + 0xff
  end
end

-- mixed endianness
do
  assert(pack(">i2 <i2", 10, 20) == "\0\10\20\0")
  local a, b = unpack("<i2 >i2", "\10\0\0\20")
  assert(a == 10 and b == 20)
  assert(pack("=i4", 2001) == pack("i4", 2001))
end

print("testing invalid formats")

checkerror("out of limits", pack, "i0", 0)
checkerror("out of limits", pack, "i" .. NB + 1, 0)
checkerror("out of limits", pack, "!" .. NB + 1, 0)
checkerror("%(17%) out of limits %[1,16%]", pack, "Xi" .. NB + 1)
checkerror("invalid format option 'r'", pack, "i3r", 0)
checkerror("16%-byte integer", unpack, "i16", string.rep('\3', 16))
checkerror("not power of 2", pack, "!4i3", 0);
checkerror("missing size", pack, "c", "")
checkerror("variable%-length format", packsize, "s")
checkerror("variable%-length format", packsize, "z")

if packsize("i") == 4 then
  -- result would be 2^31  (2^3 repetitions of 2^28 strings)
  local s = string.rep("c268435456", 2^3)
  checkerror("too large", packsize, s)
  -- one less would be OK... except that we limit string sizes to 1GB
  s = string.rep("c268435456", 2^3 - 1) .. "c268435453"
  checkerror("too large", packsize, s)
  -- but 1GB is reachable
  assert(packsize("c1073741824") == 2^30)
end

-- overflow in packing
for i = 1, 3 do
  local umax = bit32.lshift(1, i * 8) - 1
  local max = bit32.rshift(umax, 1)
  local min = -max-1
  checkerror("overflow", pack, "<I" .. i, -1)
  checkerror("overflow", pack, "<I" .. i, min)
  checkerror("overflow", pack, ">I" .. i, umax + 1)

  checkerror("overflow", pack, ">i" .. i, umax)
  checkerror("overflow", pack, ">i" .. i, max + 1)
  checkerror("overflow", pack, "<i" .. i, min - 1)

  assert(unpack(">i" .. i, pack(">i" .. i, max)) == max)
  assert(unpack("<i" .. i, pack("<i" .. i, min)) == min)
  assert(unpack(">I" .. i, pack(">I" .. i, umax)) == umax)
end

if little then
  assert(pack("f", 24) == pack("<f", 24))
else
  assert(pack("f", 24) == pack(">f", 24))
end

print "testing pack/unpack of floating-point numbers" 

for _, n in ipairs{0, -1.1, 1.9, 1/0, -1/0, 1e20, -1e20, 0.1, 2000.7} do
    assert(unpack("n", pack("n", n)) == n)
    assert(unpack("<n", pack("<n", n)) == n)
    assert(unpack(">n", pack(">n", n)) == n)
    assert(pack("<f", n) == pack(">f", n):reverse())
    assert(pack(">d", n) == pack("<d", n):reverse())
end

-- for non-native precisions, test only with "round" numbers
for _, n in ipairs{0, -1.5, 1/0, -1/0, 1e10, -1e9, 0.5, 2000.25} do
  assert(unpack("<f", pack("<f", n)) == n)
  assert(unpack(">f", pack(">f", n)) == n)
  assert(unpack("<d", pack("<d", n)) == n)
  assert(unpack(">d", pack(">d", n)) == n)
end

print "testing pack/unpack of strings"
do
  local s = string.rep("abc", 1000)
  assert(pack("zB", s, 247) == s .. "\0\xF7")
  local s1, b = unpack("zB", s .. "\0\xF9")
  assert(b == 249 and s1 == s)
  s1 = pack("s", s)
  assert(unpack("s", s1) == s)

  checkerror("does not fit", pack, "s1", s)

  checkerror("contains zeros", pack, "z", "alo\0");

  checkerror("unfinished string", unpack, "zc10000000", "alo")

  for i = 2, NB do
    local s1 = pack("s" .. i, s)
    assert(unpack("s" .. i, s1) == s and #s1 == #s + i)
  end
end

do
  local x = pack("s", "alo")
  checkerror("too short", unpack, "s", x:sub(1, -2))
  checkerror("too short", unpack, "c5", "abcd")
  checkerror("out of limits", pack, "s100", "alo")
end

do
  assert(pack("c0", "") == "")
  assert(packsize("c0") == 0)
  assert(unpack("c0", "") == "")
  assert(pack("<! c3", "abc") == "abc")
  assert(packsize("<! c3") == 3)
  assert(pack(">!4 c6", "abcdef") == "abcdef")
  assert(pack("c3", "123") == "123")
  assert(pack("c0", "") == "")
  assert(pack("c8", "123456") == "123456\0\0")
  assert(pack("c88", "") == string.rep("\0", 88))
  assert(pack("c188", "ab") == "ab" .. string.rep("\0", 188 - 2))
  local a, b, c = unpack("!4 z c3", "abcdefghi\0xyz")
  assert(a == "abcdefghi" and b == "xyz" and c == 14)
  checkerror("longer than", pack, "c3", "1234")
end


-- testing multiple types and sequence
do
  local x = pack("<b h b f d f n i", 1, 2, 3, 4, 5, 6, 7, 8)
  assert(#x == packsize("<b h b f d f n i"))
  local a, b, c, d, e, f, g, h = unpack("<b h b f d f n i", x)
  assert(a == 1 and b == 2 and c == 3 and d == 4 and e == 5 and f == 6 and
         g == 7 and h == 8) 
end

print "testing alignment"
do
  assert(pack(" < i1 i2 ", 2, 3) == "\2\3\0")   -- no alignment by default
  local x = pack(">!8 b Xh i4 i8 c1 Xi8", -12, 100, 200, "\xEC")
  assert(#x == packsize(">!8 b Xh i4 i8 c1 Xi8"))
  assert(x == "\xf4" .. "\0\0\0" ..
              "\0\0\0\100" ..
              "\0\0\0\0\0\0\0\xC8" .. 
              "\xEC" .. "\0\0\0\0\0\0\0")
  local a, b, c, d, pos = unpack(">!8 c1 Xh i4 i8 b Xi8 XI XH", x)
  assert(a == "\xF4" and b == 100 and c == 200 and d == -20 and (pos - 1) == #x)

  x = pack(">!4 c3 c4 c2 z i4 c5 c2 Xi4",
                  "abc", "abcd", "xz", "hello", 5, "world", "xy")
  assert(x == "abcabcdxzhello\0\0\0\0\0\5worldxy\0")
  local a, b, c, d, e, f, g, pos = unpack(">!4 c3 c4 c2 z i4 c5 c2 Xh Xi4", x)
  assert(a == "abc" and b == "abcd" and c == "xz" and d == "hello" and
         e == 5 and f == "world" and g == "xy" and (pos - 1) % 4 == 0)

  x = pack(" b b Xd b Xb x", 1, 2, 3)
  assert(packsize(" b b Xd b Xb x") == 4)
  assert(x == "\1\2\3\0")
  a, b, c, pos = unpack("bbXdb", x)
  assert(a == 1 and b == 2 and c == 3 and pos == #x)

  -- only alignment
  assert(packsize("!8 xXi8") == 8)
  local pos = unpack("!8 xXi8", "0123456701234567"); assert(pos == 9)
  assert(packsize("!8 xXi2") == 2)
  local pos = unpack("!8 xXi2", "0123456701234567"); assert(pos == 3)
  assert(packsize("!2 xXi2") == 2)
  local pos = unpack("!2 xXi2", "0123456701234567"); assert(pos == 3)
  assert(packsize("!2 xXi8") == 2)
  local pos = unpack("!2 xXi8", "0123456701234567"); assert(pos == 3)
  assert(packsize("!16 xXi16") == 16)
  local pos = unpack("!16 xXi16", "0123456701234567"); assert(pos == 17)

  checkerror("invalid next option", pack, "X")
  checkerror("invalid next option", unpack, "XXi", "")
  checkerror("invalid next option", unpack, "X i", "")
  checkerror("invalid next option", pack, "Xc1")
end

do    -- testing initial position
  local x = pack("i4i4i4i4", 1, 2, 3, 4)
  for pos = 1, 16, 4 do
    local i, p = unpack("i4", x, pos)
    assert(i == math.floor(pos/4) + 1 and p == pos + 4)
  end

  -- with alignment
  for pos = 0, 12 do    -- will always round position to power of 2
    local i, p = unpack("!4 i4", x, pos + 1)
    assert(i == math.floor((pos + 3)/4) + 1 and p == i*4 + 1)
  end

  -- negative indices
  local i, p = unpack("!4 i4", x, -4)
  assert(i == 4 and p == 17)
  local i, p = unpack("!4 i4", x, -7)
  assert(i == 4 and p == 17)
  local i, p = unpack("!4 i4", x, -#x)
  assert(i == 1 and p == 5)
  local i, p = unpack("!4 i4", x, 0)
  assert(i == 1 and p == 5)

  -- limits
  for i = 1, #x + 1 do
    assert(unpack("c0", x, i) == "")
  end
  checkerror("out of string", unpack, "c0", x, #x + 2)
 
end

do    -- testing out of range values
  checkerror("out of limits", unpack, "i17", "")
  checkerror("out of limits", unpack, "i987654321", "")
  checkerror("too large", unpack, "i9876543210", "")
  checkerror("too large", unpack, "c9876543210", "")
  checkerror("too large", packsize, "c1" .. string.rep("0", 40))
  checkerror("missing size", unpack, "c-2", "")
end

return "OK"

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print "testing builtin types"

local ignore =
{
	-- these are permanently ignored, as they are only exposed in tests
	"_G.limitedstack",
	"_G.RTTI",
	"_G.collectgarbage",
	"_G.loadstring",

	-- what follows is a set of mismatches that hopefully eventually will go down to 0
	"_G.require", -- need to move to Roblox type defs
}

function verify(real, rtti, path)
	if table.find(ignore, path) then
		return
	end

	if real and rtti then
		if type(real) == "table" then
			assert(type(rtti) == "table", path .. " is not a table in type information")

			local keys = {}

			for k, v in pairs(real) do
				keys[k] = 1
			end

			for k, v in pairs(rtti) do
				keys[k] = 1
			end

			for k, v in pairs(keys) do
				if k ~= "_G" then
					verify(real[k], rtti[k], path .. '.' .. k)
				end
			end
		else
			assert(type(real) == rtti, path .. " has inconsistent types (" .. type(real) .. " vs " .. rtti .. ")")
		end
	else
		if not rtti then
			assert(false, path .. " missing from type information")
		else
			assert(false, path .. " present in type information but absent from VM")
		end
	end
end

verify(getmetatable(_G).__index, RTTI, "_G")

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print('testing userdata direct access')

local function fuzzyeq(a, b)
    return math.abs(a - b) < 0.001
end

-- direct vec2 property reads
local v = vec2(3, 4)
assert(v.X == 3)
assert(v.Y == 4)
assert(v.Magnitude == 5)

local u = v.Unit
assert(fuzzyeq(u.X, 0.6))
assert(fuzzyeq(u.Y, 0.8))

-- repeated reads exercise the cached slot fast path
for i = 1, 20 do
    assert(v.X == 3)
    assert(v.Y == 4)
end

-- direct vertex property reads
local vtx = vertex(vector.create(1, 2, 3), vector.create(0.5, 0, 0.5), vec2(0.25, 0.5))
assert(vtx.pos.X == 1 and vtx.pos.Y == 2 and vtx.pos.Z == 3)
assert(fuzzyeq(vtx.normal.X, 0.5) and vtx.normal.Y == 0 and fuzzyeq(vtx.normal.Z, 0.5))
assert(vtx.uv.X == 0.25 and vtx.uv.Y == 0.5)

-- direct vec2 property writes
v.X = 10
v.Y = 20
assert(v.X == 10)
assert(v.Y == 20)

-- repeated writes exercise cached slot
for i = 1, 20 do
    v.X = i
    v.Y = i * 2
    assert(v.X == i)
    assert(v.Y == i * 2)
end

-- direct vertex property writes
vtx.uv = vec2(0.75, 0.25)
assert(vtx.uv.X == 0.75 and vtx.uv.Y == 0.25)

vtx.pos = vector.create(10, 20, 30)
assert(vtx.pos.X == 10 and vtx.pos.Y == 20 and vtx.pos.Z == 30)

vtx.normal = vector.create(0, 1, 0)
assert(vtx.normal.Y == 1)

-- direct vec2 method calls
local a = vec2(1, 2)
local b = vec2(3, 4)
assert(a:Dot(b) == 11)

local m = a:Min(b)
assert(m.X == 1 and m.Y == 2)

local c = a:Clone()
assert(c.X == 1 and c.Y == 2)

-- repeated calls exercise cached slot
for i = 1, 20 do
    assert(a:Dot(b) == 11)
end

-- direct vertex method calls
local vtxClone = vtx:Clone()
assert(vtxClone.pos.X == vtx.pos.X and vtxClone.pos.Y == vtx.pos.Y and vtxClone.pos.Z == vtx.pos.Z)
assert(vtxClone.uv.X == vtx.uv.X and vtxClone.uv.Y == vtx.uv.Y)

-- polymorphic property reads (shared cached slot)
assert(v.sizeof == 8)
assert(vtx.sizeof == 32)

local function getSizeof(obj)
    return obj.sizeof
end

assert(getSizeof(v) == 8)
assert(getSizeof(vtx) == 32)
assert(getSizeof(v) == 8)

for i = 1, 20 do
    assert(getSizeof(v) == 8)
    assert(getSizeof(vtx) == 32)
end

-- polymorphic method calls (shared cached slot)
local function callClone(obj)
    return obj:Clone()
end

local cv = callClone(v)
assert(cv.X == v.X and cv.Y == v.Y)

local cvtx = callClone(vtx)
assert(cvtx.pos.X == vtx.pos.X)

for i = 1, 20 do
    local r1 = callClone(v)
    assert(r1.X == v.X)
    local r2 = callClone(vtx)
    assert(r2.pos.X == vtx.pos.X)
end

-- fallback to generic property read
-- when a non-userdata value is encountered, direct access falls back to the generic path
local function readField(obj)
    return obj.X
end

local t = {X = 42}
assert(readField(t) == 42)
assert(readField(vec2(7, 8)) == 7)
assert(readField({X = 99}) == 99)

-- fallback to generic property write
local function writeField(obj, val)
    obj.X = val
end

local wt = {}
writeField(wt, 42)
assert(wt.X == 42)

local wv = vec2(0, 0)
writeField(wv, 99)
assert(wv.X == 99)

-- fallback to generic method call
local function callDot(a, b)
    return a:Dot(b)
end

local fakevec = {Dot = function(self, other) return 999 end}
assert(callDot(fakevec, fakevec) == 999)
assert(callDot(vec2(1, 2), vec2(3, 4)) == 11)

-- chained access across types
local vtx3 = vertex(vector.create(5, 6, 7), vector.create(0, 0, 1), vec2(0.125, 0.875))
assert(vtx3.uv.X == 0.125)
assert(vtx3.uv.Y == 0.875)

local mag = vtx3.uv.Magnitude
assert(fuzzyeq(mag, math.sqrt(0.125 * 0.125 + 0.875 * 0.875)))

local dotResult = vtx3.uv:Dot(vec2(1, 0))
assert(dotResult == 0.125)

-- check reentrancy into different form of the instruction
do
    function callReenter(obj)
        return obj:Reenter()
    end

    local fakeObj = { Reenter = function(self) return -1 end }

    reenterCallback = function()
        callReenter(fakeObj)
    end

    -- call userdata path that  will reenter and de-optimize to table path
    local r1 = callReenter(vec2(10, 20))
    assert(r1 == 30)

    -- call table path with a table
    local r2 = callReenter(fakeObj)
    assert(r2 == -1)

    -- call table path with userdata
    local r3 = callReenter(vec2(5, 6))
    assert(r3 == 11)
end

-- check interactions on VM/NCG switch
function guardedReadX(obj, _guard: number)
    return obj.X
end

function guardedWriteX(obj, val, _guard: number)
    obj.X = val
end

function guardedCallDot(a, b, _guard: number)
    return a:Dot(b)
end

do
    guardedReadX(vec2(3, 4), "vm")
    guardedReadX(vec2(3, 4), "vm")
    assert(guardedReadX(vec2(7, 8), 0) == 7)
end

do
    local w = vec2(0, 0)
    guardedWriteX(w, 42, "vm")
    guardedWriteX(w, 99, "vm")

    local v = vec2(10, 20)
    guardedWriteX(v, 55, 0)
    assert(v.X == 55)
end

do
    guardedCallDot(vec2(1, 2), vec2(3, 4), "vm")
    guardedCallDot(vec2(1, 2), vec2(3, 4), "vm")
    assert(guardedCallDot(vec2(1, 2), vec2(3, 4), 0) == 11)
end

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print('testing userdata')

-- int64 is a userdata type defined in C++

-- equality
assert(int64(1) == int64(1))
assert(int64(1) ~= int64(2))

-- relational
assert(not (int64(1) < int64(1)))
assert(int64(1) < int64(2))
assert(int64(1) <= int64(1))
assert(int64(1) <= int64(2))

-- arithmetics
assert(-int64(2) == int64(-2))

assert(int64(1) + int64(2) == int64(3))
assert(int64(1) - int64(2) == int64(-1))
assert(int64(2) * int64(3) == int64(6))
assert(int64(4) / int64(2) == int64(2))
assert(int64(4) % int64(3) == int64(1))
assert(int64(2) ^ int64(3) == int64(8))

assert(int64(1) + 2 == int64(3))
assert(int64(1) - 2 == int64(-1))
assert(int64(2) * 3 == int64(6))
assert(int64(4) / 2 == int64(2))
assert(int64(4) % 3 == int64(1))
assert(int64(2) ^ 3 == int64(8))

-- / and // round in different directions in our test implementation
assert(int64(5) / int64(2) == int64(2))
assert(int64(5) // int64(2) == int64(2))
assert(int64(-5) / int64(2) == int64(-2))
assert(int64(-5) // int64(2) == int64(-3))

-- tostring
assert(tostring(int64(2)) == "2")

-- index/newindex; note, mutable userdatas aren't very idiomatic but we need to test this
do
  local v = int64(42)
  assert(v.value == 42)
  v.value = 4
  assert(v.value == 4)
  assert(v == int64(4))
end

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print "testing UTF-8 library"

local function checkerror (msg, f, ...)
  local s, err = pcall(f, ...)
  assert(not s and string.find(err, msg))
end


local function len (s)
  return #string.gsub(s, "[\x80-\xBF]", "")
end


local justone = "^" .. utf8.charpattern .. "$"

-- 't' is the list of codepoints of 's'
local function checksyntax (s, t)
  -- creates a string "return '\u{t[1]}...\u{t[n]}'"
  local ts = {"return '"}
  for i = 1, #t do ts[i + 1] = string.format("\\u{%x}", t[i]) end
  ts[#t + 2] = "'"
  ts = table.concat(ts)
  -- its execution should result in 's'
  assert(assert(loadstring(ts))() == s)
end

assert(not utf8.offset("alo", 5))
assert(not utf8.offset("alo", -4))

-- 'check' makes several tests over the validity of string 's'.
-- 't' is the list of codepoints of 's'.
local function check (s, t)
  local l = utf8.len(s, 1, -1)
  assert(#t == l and len(s) == l)
  assert(utf8.char(table.unpack(t)) == s)   -- 't' and 's' are equivalent

  assert(utf8.offset(s, 0) == 1)

  checksyntax(s, t)

  -- creates new table with all codepoints of 's'
  local t1 = {utf8.codepoint(s, 1, -1)}
  assert(#t == #t1)
  for i = 1, #t do assert(t[i] == t1[i]) end   -- 't' is equal to 't1'

  for i = 1, l do   -- for all codepoints
    local pi = utf8.offset(s, i)        -- position of i-th char
    local pi1 = utf8.offset(s, 2, pi)   -- position of next char
    assert(string.find(string.sub(s, pi, pi1 - 1), justone))
    assert(utf8.offset(s, -1, pi1) == pi)
    assert(utf8.offset(s, i - l - 1) == pi)
    assert(pi1 - pi == #utf8.char(utf8.codepoint(s, pi, pi)))
    for j = pi, pi1 - 1 do
      assert(utf8.offset(s, 0, j) == pi)
    end
    for j = pi + 1, pi1 - 1 do
      assert(not utf8.len(s, j))
    end
   assert(utf8.len(s, pi, pi) == 1)
   assert(utf8.len(s, pi, pi1 - 1) == 1)
   assert(utf8.len(s, pi, -1) == l - i + 1)
   assert(utf8.len(s, pi1, -1) == l - i)
   assert(utf8.len(s, 1, pi) == i)
  end

  local i = 0
  for p, c in utf8.codes(s) do
    i = i + 1
    assert(c == t[i] and p == utf8.offset(s, i))
    assert(utf8.codepoint(s, p, p) == c)
  end
  assert(i == #t)

  i = 0
  for c in string.gmatch(s, utf8.charpattern) do
    i = i + 1
    assert(c == utf8.char(t[i]))
  end
  assert(i == #t)

  for i = 1, l do
    assert(utf8.offset(s, i) == utf8.offset(s, i - l - 1, #s + 1))
  end

end


do    -- error indication in utf8.len
  local function check (s, p)
    local a, b = utf8.len(s)
    assert(not a and b == p)
  end
  check("abc\xE3def", 4)
  check("\xF4\x9F\xBF", 1)
  check("\xF4\x9F\xBF\xBF", 1)
  -- spurious continuation bytes
  check("汉字\x80", #("汉字") + 1)
  check("\x80hello", 1)
  check("hel\x80lo", 4)
  check("汉字\xBF", #("汉字") + 1)
  check("\xBFhello", 1)
  check("hel\xBFlo", 4)
end

-- errors in utf8.codes
do
  local function errorcodes (s)
    checkerror("invalid UTF%-8 code",
      function ()
        for c in utf8.codes(s) do assert(c) end
      end)
  end
  errorcodes("ab\xff")
  errorcodes("\244\144\128\128") -- "\u{110000}" in Lua 5.4
  errorcodes("in\x80valid")
  errorcodes("\xbfinvalid")
  errorcodes("αλφ\xBFα")

  -- calling interation function with invalid arguments
  local f = utf8.codes("")
  assert(f("", 2) == nil)
  assert(f("", -1) == nil)
  assert(f("", math.mininteger) == nil)

end

-- error in initial position for offset
checkerror("position out of range", utf8.offset, "abc", 1, 5)
checkerror("position out of range", utf8.offset, "abc", 1, -4)
checkerror("position out of range", utf8.offset, "", 1, 2)
checkerror("position out of range", utf8.offset, "", 1, -1)
checkerror("continuation byte", utf8.offset, "𦧺", 1, 2)
checkerror("continuation byte", utf8.offset, "𦧺", 1, 2)
checkerror("continuation byte", utf8.offset, "\x80", 1)

-- error in indices for len
checkerror("out of string", utf8.len, "abc", 0, 2)
checkerror("out of string", utf8.len, "abc", 1, 4)


local s = "hello World"
local t = {string.byte(s, 1, -1)}
for i = 1, utf8.len(s) do assert(t[i] == string.byte(s, i)) end
check(s, t)

check("汉字/漢字", {27721, 23383, 47, 28450, 23383,})

do
  local s = "áéí\128"
  local t = {utf8.codepoint(s,1,#s - 1)}
  assert(#t == 3 and t[1] == 225 and t[2] == 233 and t[3] == 237)
  checkerror("invalid UTF%-8 code", utf8.codepoint, s, 1, #s)
  checkerror("out of range", utf8.codepoint, s, #s + 1)
  t = {utf8.codepoint(s, 4, 3)}
  assert(#t == 0)
  checkerror("out of range", utf8.codepoint, s, -(#s + 1), 1)
  checkerror("out of range", utf8.codepoint, s, 1, #s + 1)
  -- surrogates
  assert(utf8.codepoint("\u{D7FF}") == 0xD800 - 1)
  assert(utf8.codepoint("\u{E000}") == 0xDFFF + 1)
  assert(pcall(utf8.codepoint, "\u{D800}") == false) -- allowed in Luau 5.4 when called with lax=true
  assert(pcall(utf8.codepoint, "\u{DFFF}") == false) -- allowed in Luau 5.4 when called with lax=true
  assert(pcall(utf8.codepoint, "\253\191\191\191\191\191") == false) -- 0x7FFFFFFF in Lua 5.4 when called with lax=true
end

assert(utf8.char() == "")
assert(utf8.char(0, 97, 98, 99, 1) == "\0abc\1")

assert(utf8.codepoint(utf8.char(0x10FFFF)) == 0x10FFFF)
assert(pcall(utf8.char, 0x7FFFFFFF) == false) -- valid in Lua 5.4

checkerror("value out of range", utf8.char, 0x7FFFFFFF + 1)
checkerror("value out of range", utf8.char, -1)

local function invalid (s)
  checkerror("invalid UTF%-8 code", utf8.codepoint, s)
  assert(not utf8.len(s))
end

-- UTF-8 representation for 0x11ffff (value out of valid range)
invalid("\xF4\x9F\xBF\xBF")

-- surrogates
invalid("\u{D800}")
invalid("\u{DFFF}")

-- overlong sequences
invalid("\xC0\x80")          -- zero
invalid("\xC1\xBF")          -- 0x7F (should be coded in 1 byte)
invalid("\xE0\x9F\xBF")      -- 0x7FF (should be coded in 2 bytes)
invalid("\xF0\x8F\xBF\xBF")  -- 0xFFFF (should be coded in 3 bytes)


-- invalid bytes
invalid("\x80")  -- continuation byte
invalid("\xBF")  -- continuation byte
invalid("\xFE")  -- invalid byte
invalid("\xFF")  -- invalid byte


-- empty string
check("", {})

-- minimum and maximum values for each sequence size
s = "\0 \x7F\z
     \xC2\x80 \xDF\xBF\z
     \xE0\xA0\x80 \xEF\xBF\xBF\z
     \xF0\x90\x80\x80  \xF4\x8F\xBF\xBF"
s = string.gsub(s, " ", "")
check(s, {0,0x7F, 0x80,0x7FF, 0x800,0xFFFF, 0x10000,0x10FFFF})

local x = "日本語a-4\0éó"
check(x, {26085, 26412, 35486, 97, 45, 52, 0, 233, 243})


-- Supplementary Characters
check("𣲷𠜎𠱓𡁻𠵼ab𠺢",
      {0x23CB7, 0x2070E, 0x20C53, 0x2107B, 0x20D7C, 0x61, 0x62, 0x20EA2,})

check("𨳊𩶘𦧺𨳒𥄫𤓓\xF4\x8F\xBF\xBF",
      {0x28CCA, 0x29D98, 0x269FA, 0x28CD2, 0x2512B, 0x244D3, 0x10ffff})


local i = 0
for p, c in string.gmatch(x, "()(" .. utf8.charpattern .. ")") do
  i = i + 1
  assert(utf8.offset(x, i) == p)
  assert(utf8.len(x, p) == utf8.len(x) - i + 1)
  assert(utf8.len(c) == 1)
  for j = 1, #c - 1 do
    assert(utf8.offset(x, 0, p + j - 1) == p)
  end
end

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
-- This file is based on Lua 5.x tests -- https://github.com/lua/lua/tree/master/testes
print('testing vararg')

local unpack = table.unpack

_G.arg = nil

function f(a, ...)
  local arg = { n=select('#',...), ... }
  if a then
    assert(#arg == #a)
  else
    assert(#arg == 0)
  end
  for i=1,#arg do assert(a[i]==arg[i]) end
  return arg.n
end

function c12 (...)
  local x = {...}; x.n = table.getn(x)
  local res = (x.n==2 and x[1] == 1 and x[2] == 2)
  if res then res = 55 end
  return res, 2
end

function vararg (...) return { n=select('#',...), ... } end

local call = function (f, args) return f(unpack(args, 1, args.n)) end

assert(f() == 0)
assert(f({1,2,3}, 1, 2, 3) == 3)
assert(f({"alo", nil, 45, f, nil}, "alo", nil, 45, f, nil) == 5)

assert(c12(1,2)==55)
a,b = assert(call(c12, {1,2}))
assert(a == 55 and b == 2)
a = call(c12, {1,2;n=2})
assert(a == 55 and b == 2)
a = call(c12, {1,2;n=1})
assert(not a)
assert(c12(1,2,3) == false)
local G = {foo=1,bar=2,foobar=3}
local a = vararg(call(next, {G,nil;n=2}))
local b,c = next(G)
assert(a[1] == b and a[2] == c and a.n == 2)
a = vararg(call(call, {c12, {1,2}}))
assert(a.n == 2 and a[1] == 55 and a[2] == 2)
a = call(print, {'+'})
assert(a == nil)

local t = {1, 10}
function t:f (...)
  local arg = { n=select('#',...), ... }
  return self[arg[1]]+arg.n
end
assert(t:f(1,4) == 3 and t:f(2) == 11)
print('+')

lim = 20
local i, a = 1, {}
while i <= lim do a[i] = i+0.3; i=i+1 end

function f(a, b, c, d, ...)
  local more = {...}
  assert(a == 1.3 and more[1] == 5.3 and
         more[lim-4] == lim+0.3 and not more[lim-3])
end

function g(a,b,c)
  assert(a == 1.3 and b == 2.3 and c == 3.3)
end

call(f, a)
call(g, a)

a = {}
i = 1
while i <= lim do a[i] = i; i=i+1 end
assert(call(math.max, a) == lim)

print("+")


-- new-style varargs

function oneless (a, ...) return ... end

function f (n, a, ...)
  local b
  assert(arg == nil)
  if n == 0 then
    local b, c, d = ...
    return a, b, c, d, oneless(oneless(oneless(...)))
  else
    n, b, a = n-1, ..., a
    assert(b == ...)
    return f(n, a, ...)
  end
end

a,b,c,d,e = assert(f(10,5,4,3,2,1))
assert(a==5 and b==4 and c==3 and d==2 and e==1)

a,b,c,d,e = f(4)
assert(a==nil and b==nil and c==nil and d==nil and e==nil)

-- select tests
a = {select(3, unpack{10,20,30,40})}
assert(table.getn(a) == 2 and a[1] == 30 and a[2] == 40)
a = {select(1)}
assert(next(a) == nil)
a = {select(-1, 3, 5, 7)}
assert(a[1] == 7 and a[2] == nil)
a = {select(-2, 3, 5, 7)}
assert(a[1] == 5 and a[2] == 7 and a[3] == nil)
pcall(select, 10000)
pcall(select, -10000)

-- select(_, ...) has special optimizations so it needs extra testing
function selectone(n, ...)
    local e = select(n, ...)
    return e
end

function selectmany(n, ...)
    return table.concat({select(n, ...)}, ',')
end

assert(selectone('#') == 0)
assert(selectmany('#') == "0")

assert(selectone('#', 10, 20, 30) == 3)
assert(selectmany('#', 10, 20, 30) == "3")

assert(selectone(1, 10, 20, 30) == 10)
assert(selectmany(1, 10, 20, 30) == "10,20,30")

assert(selectone(2, 10, 20, 30) == 20)
assert(selectmany(2, 10, 20, 30) == "20,30")

assert(selectone(3, 10, 20, 30) == 30)
assert(selectmany(3, 10, 20, 30) == "30")

assert(selectone(4, 10, 20, 30) == nil)
assert(selectmany(4, 10, 20, 30) == "")

assert(selectone(-2, 10, 20, 30) == 20)
assert(selectmany(-2, 10, 20, 30) == "20,30")

assert(selectone('3', 10, 20, 30) == 30)
assert(selectmany('3', 10, 20, 30) == "30")

-- varargs for main chunks
f = loadstring[[ return {...} ]]
x = f(2,3)
assert(x[1] == 2 and x[2] == 3 and x[3] == nil)


f = loadstring[[
  local x = {...}
  for i=1,select('#', ...) do assert(x[i] == select(i, ...)) end
  assert(x[select('#', ...)+1] == nil)
  return true
]]

assert(f("a", "b", nil, {}, assert))
assert(f())

return('OK')


end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print('testing vectors')

-- detect vector size
local vector_size = if pcall(function() return vector.create(0, 0, 0).w end) then 4 else 3

function ecall(fn, ...)
	local ok, err = pcall(fn, ...)
	assert(not ok)
	return err:sub((err:find(": ") or -1) + 2, #err)
end

-- equality
assert(vector.create(1, 2, 3) == vector.create(1, 2, 3))
assert(vector.create(0, 1, 2) == vector.create(-0, 1, 2))
assert(vector.create(1, 2, 3) ~= vector.create(1, 2, 4))

-- the 4th component is only visible to equality when vectors are 4-wide
if vector_size == 4 then
	assert(vector.create(1, 2, 3) ~= vector.create(1, 2, 3, 9))
	assert(not (vector.create(1, 2, 3) == vector.create(1, 2, 3, 9)))
else
	assert(vector.create(1, 2, 3) == vector.create(1, 2, 3, 9))
	assert(not (vector.create(1, 2, 3) ~= vector.create(1, 2, 3, 9)))
end

-- rawequal
assert(rawequal(vector.create(1, 2, 3), vector.create(1, 2, 3)))
assert(rawequal(vector.create(0, 1, 2), vector.create(-0, 1, 2)))
assert(not rawequal(vector.create(1, 2, 3), vector.create(1, 2, 4)))

-- type & tostring
assert(type(vector.create(1, 2, 3)) == "vector")

if vector_size == 4 then
	assert(tostring(vector.create(1, 2, 3, 4)) == "1, 2, 3, 4")
	assert(tostring(vector.create(-1, 2, 0.5, 0)) == "-1, 2, 0.5, 0")
else
	assert(tostring(vector.create(1, 2, 3)) == "1, 2, 3")
	assert(tostring(vector.create(-1, 2, 0.5)) == "-1, 2, 0.5")
end

local t = {}

-- basic table access
t[vector.create(1, 2, 3)] = 42
assert(t[vector.create(1, 2, 3)] == 42)
assert(t[vector.create(1, 2, 4)] == nil)

-- negative zero should hash the same as zero
assert(t[vector.create(0, 0, 0)] == nil)
t[vector.create(0, 0, 0)] = "hello"
assert(t[vector.create(0, 0, 0)] == "hello")
assert(t[vector.create(0, -0, 0)] == "hello")

-- test arithmetic instructions
assert(vector.create(1, 2, 4) + vector.create(8, 16, 24) == vector.create(9, 18, 28));
assert(vector.create(1, 2, 4) - vector.create(8, 16, 24) == vector.create(-7, -14, -20));

local val = 1/'8'

assert(vector.create(1, 2, 4) * vector.create(8, 16, 24) == vector.create(8, 32, 96));
assert(vector.create(1, 2, 4) * 8 == vector.create(8, 16, 32));
assert(vector.create(1, 2, 4) * (1 / val) == vector.create(8, 16, 32));
assert(8 * vector.create(8, 16, 24) == vector.create(64, 128, 192));
assert(vector.create(1, 2, 4) * '8' == vector.create(8, 16, 32));
assert('8' * vector.create(8, 16, 24) == vector.create(64, 128, 192));

assert(vector.create(1, 2, 4) * -0.125 == vector.create(-0.125, -0.25, -0.5))
assert(-0.125 * vector.create(1, 2, 4) == vector.create(-0.125, -0.25, -0.5))

assert(vector.create(1, 2, 4) * 100 == vector.create(100, 200, 400))
assert(100 * vector.create(1, 2, 4) == vector.create(100, 200, 400))

if vector_size == 4 then
	assert(vector.create(1, 2, 4, 8) / vector.create(8, 16, 24, 32) == vector.create(1/8, 2/16, 4/24, 8/32));
	assert(8 / vector.create(8, 16, 24, 32) == vector.create(1, 1/2, 1/3, 1/4));
	assert('8' / vector.create(8, 16, 24, 32) == vector.create(1, 1/2, 1/3, 1/4));
else
	assert(vector.create(1, 2, 4) / vector.create(8, 16, 24, 1) == vector.create(1/8, 2/16, 4/24));
	assert(8 / vector.create(8, 16, 24) == vector.create(1, 1/2, 1/3));
	assert('8' / vector.create(8, 16, 24) == vector.create(1, 1/2, 1/3));
end

assert(vector.create(1, 2, 4) / 8 == vector.create(1/8, 1/4, 1/2));
assert(vector.create(1, 2, 4) / (1 / val) == vector.create(1/8, 2/8, 4/8));
assert(vector.create(1, 2, 4) / '8' == vector.create(1/8, 1/4, 1/2));

assert(-vector.create(1, 2, 4) == vector.create(-1, -2, -4));

-- test floor division
assert(vector.create(1, 3, 5) // 2 == vector.create(0, 1, 2))
assert(vector.create(1, 3, 5) // val == vector.create(8, 24, 40))

if vector_size == 4 then
	assert(10 // vector.create(1, 2, 3, 4) == vector.create(10, 5, 3, 2))
	assert(vector.create(10, 9, 8, 7) // vector.create(1, 2, 3, 4) == vector.create(10, 4, 2, 1))
else
	assert(10 // vector.create(1, 2, 3) == vector.create(10, 5, 3))
	assert(vector.create(10, 9, 8) // vector.create(1, 2, 3) == vector.create(10, 4, 2))
end

-- test NaN comparison
local nanv = vector.create(0/0, 0/0, 0/0)
assert(nanv ~= nanv);

-- __index
assert(vector.create(1, 2, 2).Magnitude == 3)
assert(vector.create(0, 0, 0)['Dot'](vector.create(1, 2, 4), vector.create(5, 6, 7)) == 45)
assert(vector.create(2, 0, 0).Unit == vector.create(1, 0, 0))

-- __namecall
assert(vector.create(1, 2, 4):Dot(vector.create(5, 6, 7)) == 45)
assert(ecall(function() vector.create(1, 2, 4):Dot() end) == "missing argument #2 (vector expected)")
assert(ecall(function() vector.create(1, 2, 4):Dot("a") end) == "invalid argument #2 (vector expected, got string)")

local function doDot1(a: vector, b)
	return a:Dot(b)
end

local function doDot2(a: vector, b)
	return (a:Dot(b))
end

local v124 = vector.create(1, 2, 4)

assert(doDot1(v124, vector.create(5, 6, 7)) == 45)
assert(doDot2(v124, vector.create(5, 6, 7)) == 45)
assert(ecall(function() doDot1(v124, "a") end) == "invalid argument #2 (vector expected, got string)")
assert(ecall(function() doDot2(v124, "a") end) == "invalid argument #2 (vector expected, got string)")
assert(select("#", doDot1(v124, vector.create(5, 6, 7))) == 1)
assert(select("#", doDot2(v124, vector.create(5, 6, 7))) == 1)

-- can't use vector with NaN components as table key
assert(pcall(function() local t = {} t[vector.create(0/0, 2, 3)] = 1 end) == false)
assert(pcall(function() local t = {} t[vector.create(1, 0/0, 3)] = 1 end) == false)
assert(pcall(function() local t = {} t[vector.create(1, 2, 0/0)] = 1 end) == false)
assert(pcall(function() local t = {} rawset(t, vector.create(0/0, 2, 3), 1) end) == false)

assert(vector.create(1, 0, 0):Cross(vector.create(0, 1, 0)) == vector.create(0, 0, 1))
assert(vector.create(0, 1, 0):Cross(vector.create(1, 0, 0)) == vector.create(0, 0, -1))

-- validate component access (both cases)
assert(vector.create(1, 2, 3).x == 1)
assert(vector.create(1, 2, 3).X == 1)
assert(vector.create(1, 2, 3).y == 2)
assert(vector.create(1, 2, 3).Y == 2)
assert(vector.create(1, 2, 3).z == 3)
assert(vector.create(1, 2, 3).Z == 3)

-- additional checks for 4-component vectors
if vector_size == 4 then
	assert(vector.create(1, 2, 3, 4).w == 4)
	assert(vector.create(1, 2, 3, 4).W == 4)
end

-- negative zero should hash the same as zero
-- note: our earlier test only really checks the low hash bit, so in absence of perfect avalanche it's insufficient
do
	local larget = {}
	for i = 1, 2^14 do
	    larget[vector.create(0, 0, i)] = true
	end

	larget[vector.create(0, 0, 0)] = 42

	assert(larget[vector.create(0, 0, 0)] == 42)
	assert(larget[vector.create(0, 0, -0)] == 42)
	assert(larget[vector.create(0, -0, 0)] == 42)
	assert(larget[vector.create(-0, 0, 0)] == 42)
end

local function numvectemporary()
  local proptab = {}

  proptab.vec3compsum = function(vec: vector)
    local num = vec.X + vec.Y
    local tmp = vec / num
    local num2 = num * 2
    return tmp, num2
  end

  local a, b = proptab.vec3compsum(vector.create(2, 6, 0))

  assert(a.X == 0.25)
  assert(a.Y == 0.75)
  assert(b == 16)
end

numvectemporary()

assert(is_native_if_supported())

return 'OK'

end
local function _f(...)
-- This file is part of the Luau programming language and is licensed under MIT License; see LICENSE.txt for details
print('testing vector library')

local function noinline(x, ...) local s, r = pcall(function(y) return y end, x) return r end
local function noinlinevector(a, b, c) return noinline(vector.create(a, b, c)) end

-- detect vector size
local vector_size = if pcall(function() return vector.create(0, 0, 0).w end) then 4 else 3

function ecall(fn, ...)
    local ok, err = pcall(fn, ...)
    assert(not ok)
    return err:sub((err:find(": ") or -1) + 2, #err)
end

-- in a different thread to not deoptimize native execution
pcall(function()
    -- make sure we cover both builtin and C impl
    assert(vector.create(1, 2) == vector.create("1", "2"))
    assert(vector.create(1, 2, 4) == vector.create("1", "2", "4"))
    assert(not is_native_if_supported())
end)

-- 'create'
local v12 = vector.create(1, 2)
local v123 = vector.create(1, 2, 3)
assert(v12.x == 1 and v12.y == 2 and v12.z == 0)
assert(v123.x == 1 and v123.y == 2 and v123.z == 3)

-- testing 'dot' with error handling and different call kinds to mostly check details in the codegen
assert(vector.dot(vector.create(1, 2, 4), vector.create(5, 6, 7)) == 45)
assert(ecall(function() vector.dot(vector.create(1, 2, 4)) end) == "missing argument #2 to 'dot' (vector expected)")
assert(ecall(function() vector.dot(vector.create(1, 2, 4), 2) end) == "invalid argument #2 to 'dot' (vector expected, got number)")

local function doDot1(a: vector, b)
    return vector.dot(a, b)
end

local function doDot2(a: vector, b)
    return (vector.dot(a, b))
end

local v124 = vector.create(1, 2, 4)

assert(doDot1(v124, vector.create(5, 6, 7)) == 45)
assert(doDot2(v124, vector.create(5, 6, 7)) == 45)
assert(ecall(function() doDot1(v124, "a") end) == "invalid argument #2 to 'dot' (vector expected, got string)")
assert(ecall(function() doDot2(v124, "a") end) == "invalid argument #2 to 'dot' (vector expected, got string)")
assert(select("#", doDot1(v124, vector.create(5, 6, 7))) == 1)
assert(select("#", doDot2(v124, vector.create(5, 6, 7))) == 1)

-- 'cross' tests and next ones will only test basic results
assert(vector.cross(vector.create(1, 0, 0), vector.create(0, 1, 0)) == vector.create(0, 0, 1))
assert(vector.cross(vector.create(0, 1, 0), vector.create(1, 0, 0)) == vector.create(0, 0, -1))
assert(vector.cross(noinlinevector(1, 0, 0), vector.create(0, 1, 0)) == vector.create(0, 0, 1))
assert(vector.cross(noinlinevector(0, 1, 0), vector.create(1, 0, 0)) == vector.create(0, 0, -1))
assert(select("#", vector.cross(vector.zero, vector.one)) == 1)

-- 'normalize'
assert(vector.normalize(vector.create(0.5, 0, 0)) == vector.create(1, 0, 0))
assert(vector.normalize(noinlinevector(0.5, 0, 0)) == vector.create(1, 0, 0))
assert(select("#", vector.normalize(vector.one)) == 1)

-- 'magnitude'
assert(vector.magnitude(vector.create(1, 2, 2)) == 3)
assert(vector.magnitude(noinlinevector(1, 2, 2)) == 3)
assert(select("#", vector.magnitude(vector.one)) == 1)

-- 'abs'
assert(vector.abs(-vector.one) == vector.one)
assert(vector.abs(vector.create(math.huge, 0, 0)).x == math.abs(math.huge))
assert(vector.abs(vector.create(0/0, 0, 0)).x ~= 0/0)
assert(vector.abs(noinline(-vector.one)) == vector.one)
assert(vector.abs(noinlinevector(math.huge, 0, 0)).x == math.abs(math.huge))
assert(vector.abs(noinlinevector(0/0, 0, 0)).x ~= 0/0)
assert(select("#", vector.abs(vector.one)) == 1)

-- 'floor'
assert(vector.floor(vector.create(1, 2, 3)) == vector.create(1, 2, 3))
assert(vector.floor(vector.create(1.5, 2.4, 3)) == vector.create(1, 2, 3))
assert(vector.floor(vector.create(-1.5, -2.4, -3)) == vector.create(-2, -3, -3))
assert(vector.floor(noinlinevector(1, 2, 3)) == vector.create(1, 2, 3))
assert(vector.floor(noinlinevector(1.5, 2.4, 3)) == vector.create(1, 2, 3))
assert(vector.floor(noinlinevector(-1.5, -2.4, -3)) == vector.create(-2, -3, -3))
assert(select("#", vector.floor(vector.one)) == 1)

-- 'ceil'
assert(vector.ceil(vector.create(1, 2, 3)) == vector.create(1, 2, 3))
assert(vector.ceil(vector.create(1.5, 2.4, 3)) == vector.create(2, 3, 3))
assert(vector.ceil(vector.create(-1.5, -2.4, -3)) == vector.create(-1, -2, -3))
assert(vector.ceil(noinlinevector(1, 2, 3)) == vector.create(1, 2, 3))
assert(vector.ceil(noinlinevector(1.5, 2.4, 3)) == vector.create(2, 3, 3))
assert(vector.ceil(noinlinevector(-1.5, -2.4, -3)) == vector.create(-1, -2, -3))
assert(select("#", vector.ceil(vector.one)) == 1)

-- 'sign'
assert(vector.sign(vector.zero) == vector.zero)
assert(vector.sign(vector.one) == vector.one)
assert(vector.sign(vector.create(-10, 0, 10)) == vector.create(-1, 0, 1))
assert(vector.sign(vector.create(math.huge, 0, -math.huge)) == vector.create(1, 0, -1))
assert(vector.sign(noinline(vector.zero)) == vector.zero)
assert(vector.sign(noinline(vector.one)) == vector.one)
assert(vector.sign(noinlinevector(-10, 0, 10)) == vector.create(-1, 0, 1))
assert(vector.sign(noinlinevector(math.huge, 0, -math.huge)) == vector.create(1, 0, -1))
-- negative zero and nan are consistent with math library, even if implementation defined
assert(vector.sign(vector.create(-0, 0, 0)).x == math.sign(-0))
assert(vector.sign(vector.create(0/0, 0, 0)).x == math.sign(0/0))
assert(vector.sign(noinlinevector(-0, 0, 0)).x == math.sign(-0))
assert(vector.sign(noinlinevector(0/0, 0, 0)).x == math.sign(0/0))
assert(select("#", vector.sign(vector.one)) == 1)

-- 'angle'
assert(math.abs(vector.angle(vector.create(1, 2, 3), vector.create(4, 5, 6)) - 0.2257259) < 0.00001)
assert(math.abs(vector.angle(noinlinevector(1, 2, 3), vector.create(4, 5, 6)) - 0.2257259) < 0.00001)
assert(select("#", vector.angle(vector.zero, vector.one)) == 1)
assert(select("#", vector.angle(vector.one, -vector.one, vector.zero)) == 1)

do
    -- random (non-unit) vectors
    local rand = {
        vector.create(-1.05, -0.04, 1.06),
        vector.create(-0.75, 1.71, 1.29),
        vector.create(1.94, 0.76, -0.93),
        vector.create(0.02, -1.58, 0.20),
        vector.create(1.64, -0.76, -0.73),
        vector.create(-2.44, 0.66, 1.06),
        vector.create(-2.61, 1.01, 0.50),
        vector.create(1.21, -2.28, -0.45),
        vector.create(-0.31, -0.12, 1.96),
        vector.create(1.16, -0.07, -1.93)
    }

    -- numeric answers to the tests below (in degrees)
    local ans = {
        -105.1702,
        -69.49491,
        0.0,
        -102.9083,
        0.0,
        0.0,
        180.0,
        -0.02797646,
        -90.0,
        165.8858
    }

    for i,v in ans do
        ans[i] = math.rad(ans[i])
    end
    
    local function fuzzyeq(x, y, eps) return x == y or math.abs(x - y) < (eps or 1e-6) end

    assert(fuzzyeq(vector.angle(rand[10], rand[1]), math.abs(ans[10])))
    assert(fuzzyeq(vector.angle(rand[2], rand[3]), math.abs(ans[1])))
    assert(fuzzyeq(vector.angle(rand[4], rand[5]), math.abs(ans[2])))
    assert(fuzzyeq(vector.angle(vector.zero, rand[6]), math.abs(ans[3])))
    assert(fuzzyeq(vector.angle(vector.one, rand[7]), math.abs(ans[4])))
    assert(fuzzyeq(vector.angle(vector.zero, vector.zero), math.abs(ans[5])))
    assert(fuzzyeq(vector.angle(rand[8], rand[8]), math.abs(ans[6])))
    assert(fuzzyeq(vector.angle(-rand[8], rand[8]), math.abs(ans[7])))
    assert(fuzzyeq(vector.angle(rand[9], rand[9] + vector.create(0, 1, 0) * 0.001), math.abs(ans[8]), 1e-3)) -- slightly more generous eps
    assert(fuzzyeq(vector.angle(vector.create(1, 0, 0), vector.create(0, 1, 0)), math.abs(ans[9])))

    assert(fuzzyeq(vector.angle(rand[10], rand[1], rand[2]), ans[10]))
    assert(fuzzyeq(vector.angle(rand[2], rand[3], rand[4]), ans[1]))
    assert(fuzzyeq(vector.angle(vector.zero, rand[6], rand[10]), ans[3]))
    assert(fuzzyeq(vector.angle(vector.one, rand[7], rand[10]), ans[4]))
    assert(fuzzyeq(vector.angle(vector.zero, vector.zero, vector.zero), ans[5]))
    assert(fuzzyeq(vector.angle(rand[8], rand[8], rand[10]), ans[6]))
    assert(fuzzyeq(vector.angle(rand[9], rand[9] + vector.create(0, 1, 0) * 0.001, rand[10]), ans[8], 1e-3)) -- slightly more generous eps
    assert(fuzzyeq(vector.angle(vector.create(1, 0, 0), vector.create(0, 1, 0), rand[10]), ans[9]))
end

-- 'min'/'max'
assert(vector.max(vector.create(-1, 2, 0.5)) == vector.create(-1, 2, 0.5))
assert(vector.min(vector.create(-1, 2, 0.5)) == vector.create(-1, 2, 0.5))
assert(vector.max(noinlinevector(-1, 2, 0.5)) == vector.create(-1, 2, 0.5))
assert(vector.min(noinlinevector(-1, 2, 0.5)) == vector.create(-1, 2, 0.5))

assert(ecall(function() vector.min() end) == "missing argument #1 to 'min' (vector expected)")
assert(ecall(function() vector.max() end) == "missing argument #1 to 'max' (vector expected)")

assert(select("#", vector.max(vector.zero, vector.one)) == 1)
assert(select("#", vector.min(vector.zero, vector.one)) == 1)

assert(vector.max(vector.create(-1, 2, 3), vector.create(3, 2, 1)) == vector.create(3, 2, 3))
assert(vector.min(vector.create(-1, 2, 3), vector.create(3, 2, 1)) == vector.create(-1, 2, 1))

assert(vector.max(vector.create(1, 2, 3),vector.create(2, 3, 4),vector.create(3, 4, 5),vector.create(4, 5, 6)) == vector.create(4, 5, 6))
assert(vector.min(vector.create(1, 2, 3),vector.create(2, 3, 4),vector.create(3, 4, 5),vector.create(4, 5, 6)) == vector.create(1, 2, 3))

assert(vector.max(noinlinevector(-1, 2, 3), vector.create(3, 2, 1)) == vector.create(3, 2, 3))
assert(vector.min(noinlinevector(-1, 2, 3), vector.create(3, 2, 1)) == vector.create(-1, 2, 1))

assert(vector.max(noinlinevector(1, 2, 3),vector.create(2, 3, 4),vector.create(3, 4, 5),vector.create(4, 5, 6)) == vector.create(4, 5, 6))
assert(vector.min(noinlinevector(1, 2, 3),vector.create(2, 3, 4),vector.create(3, 4, 5),vector.create(4, 5, 6)) == vector.create(1, 2, 3))

assert(vector.min(vector.create(0/0, 0, 0), vector.create(2, 0, 0)).x ~= 0/0)
assert(vector.min(vector.create(1, 0, 0), vector.create(0/0, 0, 0)).x == 1)
assert(vector.max(vector.create(0/0, 0, 0), vector.create(2, 0, 0)).x ~= 0/0)
assert(vector.max(vector.create(1, 0, 0), vector.create(0/0, 0, 0)).x == 1)

assert(vector.min(noinlinevector(0/0, 0, 0), vector.create(2, 0, 0)).x ~= 0/0)
assert(vector.min(noinlinevector(1, 0, 0), vector.create(0/0, 0, 0)).x == 1)
assert(vector.max(noinlinevector(0/0, 0, 0), vector.create(2, 0, 0)).x ~= 0/0)
assert(vector.max(noinlinevector(1, 0, 0), vector.create(0/0, 0, 0)).x == 1)

-- clamp
assert(vector.clamp(vector.create(1, 1, 1), vector.create(0, 1, 2), vector.create(3, 3, 3)) == vector.create(1, 1, 2))
assert(vector.clamp(vector.create(1, 1, 1), vector.create(-1, -1, -1), vector.create(0, 1, 2)) == vector.create(0, 1, 1))
assert(vector.clamp(noinlinevector(1, 1, 1), vector.create(0, 1, 2), vector.create(3, 3, 3)) == vector.create(1, 1, 2))
assert(vector.clamp(noinlinevector(1, 1, 1), vector.create(-1, -1, -1), vector.create(0, 1, 2)) == vector.create(0, 1, 1))
assert(select("#", vector.clamp(vector.zero, vector.zero, vector.one)) == 1)

-- lerp
assert(vector.lerp(vector.zero, vector.one, 0) == vector.zero)
assert(vector.lerp(vector.zero, vector.one, 1) == vector.one)
assert(vector.lerp(vector.create(1, 2, 3), vector.create(3, 2, 1), 0.5) == vector.create(2, 2, 2))
assert(vector.lerp(vector.create(-1, -1, -3), vector.zero, 0.5) == vector.create(-0.5, -0.5, -1.5))
assert(vector.lerp(vector.create(10, 8, 3), vector.create(-3, 8, 3), 0.43) == vector.create(4.41, 8, 3))
assert(vector.lerp(noinline(vector.zero), vector.one, 0) == vector.zero)
assert(vector.lerp(noinline(vector.zero), vector.one, 1) == vector.one)
assert(vector.lerp(noinlinevector(1, 2, 3), vector.create(3, 2, 1), 0.5) == vector.create(2, 2, 2))
assert(vector.lerp(noinlinevector(-1, -1, -3), vector.zero, 0.5) == vector.create(-0.5, -0.5, -1.5))
assert(vector.lerp(noinlinevector(10, 8, 3), vector.create(-3, 8, 3), 0.43) == vector.create(4.41, 8, 3))
assert(ecall(function() return vector.lerp(vector.zero, vector.one, vector.one) end) == "invalid argument #3 to 'lerp' (number expected, got vector)")

if vector_size == 4 then
    assert(vector.lerp(vector.zero, vector.one, 0.5) == vector.create(0.5, 0.5, 0.5, 0.5))
    assert(vector.lerp(vector.one, vector.zero, 0.5) == vector.create(0.5, 0.5, 0.5, 0.5))
    assert(vector.lerp(vector.one, vector.zero, 0.5) == vector.create(0.5, 0.5, 0.5, 0.5))
    assert(vector.lerp(noinline(vector.zero), vector.one, 0.5) == vector.create(0.5, 0.5, 0.5, 0.5))
    assert(vector.lerp(noinline(vector.one), vector.zero, 0.5) == vector.create(0.5, 0.5, 0.5, 0.5))
    assert(vector.lerp(noinline(vector.one), vector.zero, 0.5) == vector.create(0.5, 0.5, 0.5, 0.5))
else
    assert(vector.lerp(vector.zero, vector.one, 0.5) == vector.create(0.5, 0.5, 0.5))
    assert(vector.lerp(vector.one, vector.zero, 0.5) == vector.create(0.5, 0.5, 0.5))
    assert(vector.lerp(vector.one, vector.zero, 0.5) == vector.create(0.5, 0.5, 0.5))
    assert(vector.lerp(noinline(vector.zero), vector.one, 0.5) == vector.create(0.5, 0.5, 0.5))
    assert(vector.lerp(noinline(vector.one), vector.zero, 0.5) == vector.create(0.5, 0.5, 0.5))
    assert(vector.lerp(noinline(vector.one), vector.zero, 0.5) == vector.create(0.5, 0.5, 0.5))
end

-- validate component access
assert(vector.create(1, 2, 3).x == 1)
assert(vector.create(1, 2, 3).X == 1)
assert(vector.create(1, 2, 3)['X'] == 1)
assert(vector.create(1, 2, 3).y == 2)
assert(vector.create(1, 2, 3).Y == 2)
assert(vector.create(1, 2, 3)['Y'] == 2)
assert(vector.create(1, 2, 3).z == 3)
assert(vector.create(1, 2, 3).Z == 3)
assert(vector.create(1, 2, 3)['Z'] == 3)
assert(noinlinevector(1, 2, 3).x == 1)
assert(noinlinevector(1, 2, 3).X == 1)
assert(noinlinevector(1, 2, 3)['X'] == 1)
assert(noinlinevector(1, 2, 3).y == 2)
assert(noinlinevector(1, 2, 3).Y == 2)
assert(noinlinevector(1, 2, 3)['Y'] == 2)
assert(noinlinevector(1, 2, 3).z == 3)
assert(noinlinevector(1, 2, 3).Z == 3)
assert(noinlinevector(1, 2, 3)['Z'] == 3)

local function getcomp(v: vector, field: string)
    return v[field]
end

assert(getcomp(vector.create(1, 2, 3), 'x') == 1)
assert(getcomp(vector.create(1, 2, 3), 'y') == 2)
assert(getcomp(vector.create(1, 2, 3), 'z') == 3)

assert(ecall(function() return vector.create(1, 2, 3).zz end) == "attempt to index vector with 'zz'")

-- additional checks for 4-component vectors
if vector_size == 4 then
	assert(vector.create(1, 2, 3, 4).w == 4)
	assert(vector.create(1, 2, 3, 4).W == 4)
	assert(vector.create(1, 2, 3, 4)['W'] == 4)
end

assert(is_native_if_supported())

return 'OK'

end
local function _f(...)
-- tests for while-local syntax

-- basic loop: binding re-evaluated each iteration, exits when falsy
do
    local counter = 3
    local seen = {}
    local function next()
        counter = counter - 1
        if counter < 0 then
            return nil
        end
        return counter
    end

    while local x = next() do
        table.insert(seen, x)
    end

    assert(#seen == 3)
    assert(seen[1] == 2)
    assert(seen[2] == 1)
    assert(seen[3] == 0)
end

-- loop that never runs: condition falsy on first evaluation (nil)
do
    local entered = false
    while local x = nil do
        entered = true
    end
    assert(not entered)
end

-- loop that never runs: condition falsy on first evaluation (false)
do
    local entered = false
    while local x = false do
        entered = true
    end
    assert(not entered)
end

-- binding is truthy inside the body even when 0 (0 is truthy in Luau)
do
    local iterations = 0
    local limit = 2
    while local n = (iterations < limit) and iterations or false do
        assert(type(n) == "number")
        iterations = iterations + 1
    end
    assert(iterations == 2)
end

-- scoping: binding not visible after the loop ends
do
    local x = "outer"
    local ran = false
    while local x = (not ran) and "inner" or false do
        assert(x == "inner")
        ran = true
    end
    assert(x == "outer")
end

-- scoping: binding not visible in its own condition (reads the outer x each iteration)
do
    local x = 2
    local count = 0
    while local y = x > 0 do
        assert(y == true)
        x = x - 1
        count = count + 1
        if count > 10 then
            error("loop did not terminate")
        end
    end
    assert(count == 2)
end

-- break exits the loop
do
    local count = 0
    while local x = true do
        count = count + 1
        if count == 3 then
            break
        end
    end
    assert(count == 3)
end

-- continue skips to the next iteration (and re-evaluates the condition)
do
    local counter = 5
    local sum = 0
    local function next()
        counter = counter - 1
        if counter < 0 then
            return nil
        end
        return counter
    end

    while local x = next() do
        if x % 2 == 0 then
            continue
        end
        sum = sum + x
    end
    -- odd values produced by next(): 3, 1 => sum 4
    assert(sum == 4)
end

-- each iteration captures a fresh binding in a closure
do
    local closures = {}
    local counter = 3
    local function next()
        counter = counter - 1
        if counter < 0 then
            return nil
        end
        return counter
    end

    while local x = next() do
        table.insert(closures, function()
            return x
        end)
    end

    assert(#closures == 3)
    assert(closures[1]() == 2)
    assert(closures[2]() == 1)
    assert(closures[3]() == 0)
end

-- nested while-local loops with independent bindings
do
    local total = 0
    local i = 2
    local function nextI()
        i = i - 1
        if i < 0 then
            return nil
        end
        return i
    end

    while local a = nextI() do
        local j = 2
        local function nextJ()
            j = j - 1
            if j < 0 then
                return nil
            end
            return j
        end
        while local b = nextJ() do
            total = total + a + b
        end
    end
    -- a in {1,0}, b in {1,0} for each a => (1+1)+(1+0)+(0+1)+(0+0) = 4
    assert(total == 4)
end

-- mutating the binding inside the body does not affect the next iteration's condition
do
    local counter = 3
    local observed = {}
    local function next()
        counter = counter - 1
        if counter < 0 then
            return nil
        end
        return counter
    end

    while local x = next() do
        table.insert(observed, x)
        x = 999
    end
    assert(#observed == 3)
    assert(observed[1] == 2)
end

-- while const basic
do
    local counter = 3
    local seen = {}
    local function next()
        counter = counter - 1
        if counter < 0 then
            return nil
        end
        return counter
    end

    while const x = next() do
        table.insert(seen, x)
    end

    assert(#seen == 3)
    assert(seen[1] == 2)
    assert(seen[2] == 1)
    assert(seen[3] == 0)
end

-- while const: loop that never runs when condition is falsy on first evaluation
do
    local entered = false
    while const x = nil do
        entered = true
    end
    assert(not entered)
end

-- while const: binding scoped to the loop body only
do
    local x = "outer"
    local ran = false
    while const x = (not ran) and "inner" or false do
        assert(x == "inner")
        ran = true
    end
    assert(x == "outer")
end

-- backwards compatibility for context-sensitive const: `const` is still a usable identifier
do
    local const = 2
    local count = 0
    while const > 0 do
        const = const - 1
        count = count + 1
    end
    assert(count == 2)
end

return "OK"

end
local function _f(...)
-- Allocation and collection inside hot loops. Outputs depend only on values,
-- never on addresses, and collection is forced at deterministic points.
local function alloc(n)
  local total = 0
  for i = 1, n do
    local t = {i, i + 1, i + 2}
    local s = "v" .. i
    total += t[1] + #s
    if i % 10 == 0 then collectgarbage("collect") end
  end
  return total
end
for _ = 1, 4 do alloc(100) end
print(alloc(50))

local function grow(n)
  local acc = 0
  for i = 1, n do
    local t = {}
    for j = 1, (i % 5) + 1 do
      t[j] = j * 2
    end
    acc += #t + t[1]
    if i % 15 == 0 then collectgarbage("collect") end
  end
  return acc
end
for _ = 1, 4 do grow(80) end
print(grow(40))

local function churn(n)
  local n2 = 0
  for i = 1, n do
    local t = {i}
    local u = {i + 1}
    n2 += #t + #u + t[1] + u[1]
    t = nil
    u = nil
    if i % 25 == 0 then collectgarbage("collect") end
  end
  return n2
end
for _ = 1, 4 do churn(120) end
print(churn(60))

end
local function _f(...)
-- Metatables and metamethods change while the loop is hot, invalidating any
-- cached lookup or guard.
local function make(v)
  return setmetatable({v = v}, {
    __index = function(_, k) return #k + v end,
    __newindex = function(t, k, x) rawset(t, k, x * 2) end,
  })
end

local function use(mode, n)
  local acc = 0
  local o = make(mode)
  for i = 1, n do
    o.v = o.v + (i % 3)
    if i % 10 == 0 then
      if mode % 2 == 0 then
        setmetatable(o, {
          __index = function(_, k) return #k end,
          __newindex = function(t, k, x) rawset(t, k, x + 1) end,
        })
      else
        setmetatable(o, {
          __index = function(_, k) return #k + mode end,
          __newindex = function(t, k, x) rawset(t, k, x - 1) end,
        })
      end
    end
    acc += o.x + o.v
  end
  return acc
end
for i = 1, 4 do use(i, 40) end
print(use(1, 20), use(2, 20))

local function replace_index(n)
  local t = setmetatable({}, {__index = function(_, k) return #k end})
  local acc = 0
  for i = 1, n do
    if i % 8 == 0 then
      setmetatable(t, {__index = function(_, k) return #k + i end})
    end
    acc += t.abc
  end
  return acc
end
for _ = 1, 4 do replace_index(40) end
print(replace_index(24))

end
local function _f(...)
-- Nested loops with loop-carried values, continue, break and mixed loop forms.
local function nest(n, m)
  local acc = 0
  for i = 1, n do
    local row = 0
    for j = 1, m do
      if (i + j) % 5 == 0 then continue end
      row += i * j
      if row > 100 then break end
    end
    acc += row
  end
  return acc
end
for _ = 1, 4 do nest(20, 15) end
print(nest(10, 8))

local function while_nest(n)
  local i, sum = 0, 0
  while i < n do
    i += 1
    local j = 0
    repeat
      j += 1
      sum += i * j
    until j >= (i % 7) + 1
  end
  return sum
end
for _ = 1, 4 do while_nest(30) end
print(while_nest(12))

local function mixed(n)
  local total = 0
  for i = 1, n do
    for j = 1, 3 do
      local x = i * j
      if (i + j) % 2 == 0 then x = x + 0.5 end
      total += x
    end
  end
  return total
end
for _ = 1, 4 do mixed(50) end
print(mixed(25))

end
local function _f(...)
-- calls of a function by itself (native fast path): arguments, results,
-- depth, errors, coroutines, other closures of the same function
local function fib(n) if n < 2 then return n end return fib(n - 1) + fib(n - 2) end
print(fib(20))
local function check(t) if t[2] then return t[1] + check(t[2]) - check(t[3]) end return t[1] end
local function tree(i, d) if d > 0 then return { i, tree(2 * i - 1, d - 1), tree(2 * i, d - 1) } end return { i } end
print(check(tree(1, 12)))
-- fewer / more arguments than parameters
local function f(a, b, c) if a == 0 then return b, c end return f(a - 1) end
print(f(5, 1, 2))
local function g(a, b) if a == 0 then return b end return g(a - 1, b, "extra", "more") end
print(g(10, "b"))
-- several results, results dropped, results kept by a call
local function m(n) if n == 0 then return 1, 2, 3 end local x, y, z = m(n - 1) return z, x, y end
print(m(7))
local function d(n) if n == 0 then return 1, 2, 3 end d(n - 1) return n end
print(d(5))
local function k(n) if n == 0 then return 4, 5 end return n, k(n - 1) end
print(k(3))
-- deep recursion, then too deep
local function depth(n) if n == 0 then return 0 end return 1 + depth(n - 1) end
print(depth(5000))
print(pcall(depth, 1e7))
-- an error deep inside
local function boom(n) if n == 0 then error("bottom") end return boom(n - 1) + 1 end
print(pcall(boom, 300))
-- inside coroutines, yielding from the recursion
local function walk(n) if n == 0 then coroutine.yield("leaf") return 1 end return walk(n - 1) + walk(n - 1) end
local co = coroutine.wrap(function() return walk(4) end)
local leaves = 0
while true do local r = co() if r ~= "leaf" then print(leaves, r) break end leaves = leaves + 1 end
-- other closures of the same function (each calls its own upvalue)
local function make(sc)
  local function h(n) if n == 0 then return sc end return h(n - 1) + sc end
  return h
end
local h1, h2 = make(1), make(10)
print(h1(5), h2(5))
-- a function that calls itself through a variable that changes
local r
local function s(n) if n == 0 then return "s" end return r(n - 1) end
local function t2(n) if n == 0 then return "t" end return s(n - 1) end
r = s print(s(4)) r = t2 print(s(5))
-- recursion through a method
local obj = { n = 0 }
function obj:count(x) if x == 0 then return self.n end self.n = self.n + x return self:count(x - 1) end
print(obj:count(10))

end
local function _f(...)
-- table constructors of collectable values while the collector runs
local keep = {}
local function node(i, a, b) return { i, a, b, "s" .. (i % 7), function() return i end } end
local function build(d, i) if d == 0 then return node(i, nil, nil) end return node(i, build(d - 1, i * 2), build(d - 1, i * 2 + 1)) end
local function check(t) if t[2] then return t[1] + check(t[2]) - check(t[3]) + #t[4] + t[5]() else return t[1] + #t[4] + t[5]() end end
local total = 0
for r = 1, 60 do
  local t = build(10, r)
  if r % 10 == 0 then keep[#keep + 1] = t end
  local junk = {} for j = 1, 300 do junk[j] = { j, {j}, "x" .. j } end
  total = total + check(t)
end
collectgarbage()
local s = 0 for _, t in ipairs(keep) do s = s + check(t) end
print(total, s, #keep)
local grow = {} for i = 1, 2000 do grow[i] = { {i}, {i + 1}, tostring(i) } if i % 100 == 0 then collectgarbage() end end
local c = 0 for i = 1, #grow do c = c + grow[i][1][1] + grow[i][2][1] + #grow[i][3] end print(c)

end
local function _f(...)
-- Frequent side exits: the type of a hot value changes on every iteration.
local function mixed(n)
  local acc = 0
  for i = 1, n do
    local x
    if i % 2 == 0 then
      x = i * 1.5
    elseif i % 3 == 0 then
      x = "s" .. i
    else
      x = {i}
    end
    if type(x) == "number" then
      acc += x
    elseif type(x) == "string" then
      acc += #x
    else
      acc += x[1]
    end
  end
  return acc
end
for _ = 1, 4 do mixed(100) end
print(mixed(50))

local function branches(n)
  local s = 0
  for i = 1, n do
    local x = i
    if i % 2 == 0 then x = x * 2 end
    if i % 3 == 0 then x = x + 0.5 end
    if i % 5 == 0 then x = x // 2 end
    s += x
  end
  return s
end
for _ = 1, 4 do branches(100) end
print(branches(60))

local function pair(n)
  local s = 0
  for i = 1, n do
    local a = (i % 2 == 0) and i or ("x" .. i)
    local b = (i % 3 == 0) and {i} or (i + 0.5)
    s += (type(a) == "number" and a or #a)
    s += (type(b) == "table" and b[1] or b)
  end
  return s
end
for _ = 1, 4 do pair(100) end
print(pair(40))

end
local function _f(...)
-- small array parts allocated with their table
local t = {1, 2, 3}
for i = 4, 40 do t[i] = i end
print(#t, t[1], t[3], t[40])
local u = {1, 2, 3, 4, 5, 6, 7, 8}
for i = 8, 2, -1 do table.remove(u) end
print(#u, u[1]) table.insert(u, 1, 0) table.insert(u, 9) print(#u, u[1], u[2], u[3])
local c = table.clone({7, 8, 9}) c[4] = 10 print(#c, c[1], c[4])
local f = table.freeze({1, 2}) print(pcall(function() f[1] = 5 end), f[1])
local mt = {1, 2, __index = function(_, k) return k * 2 end}
local s = setmetatable({}, mt) print(s[21], mt[1], mt[2])
local m2 = setmetatable({5, 6}, {__len = function() return 99 end}) print(#m2, m2[2], rawlen(m2))
local h = {1, 2} h.x = "a" h.y = "b" h[3] = 3 print(h[1], h[3], h.x)
local e = {} for i = 1, 5 do e[i] = {i} end print(e[5][1])
local function churn(n) local keep = {} for i = 1, n do local x = {i, i + 1, i + 2} if i % 1000 == 0 then keep[#keep + 1] = x x[10] = i end end return #keep, keep[1][1], keep[1][10] end
collectgarbage() local base = collectgarbage("count")
print(churn(200000))
collectgarbage() collectgarbage() local after = collectgarbage("count")
print("memory back to baseline:", after - base < 64)
local w = setmetatable({}, {__mode = "v"}) w[1] = {1} w[2] = {2, 3} collectgarbage() print(w[1], w[2])
local big = {} for i = 1, 20000 do big[i] = {i % 7, i % 5} end local sum = 0 for i = 1, #big do sum = sum + big[i][1] + big[i][2] end print(sum)
print(table.concat({1, 2, 3, 4}, ","), select("#", table.unpack({1, 2, 3})))

end
local function _f(...)
-- Table shape and contents change during the hot loop: array growth, hash
-- stores, raw access and table.insert/remove.
local function mutate(n)
  local t = {1, 2, 3, a = 4}
  local acc = 0
  for i = 1, n do
    t[1] = i
    t[2] = t[1] + 1
    t.a = t.a + i
    acc += t[1] + t[2] + t.a
    if i % 9 == 0 then table.insert(t, i) end
    if i % 11 == 0 then table.remove(t) end
  end
  return acc, #t, t[1], t[#t]
end
for _ = 1, 4 do mutate(50) end
print(mutate(20))

local function resize(n)
  local t = {}
  local acc = 0
  for i = 1, n do
    table.insert(t, i)
    if i % 5 == 0 then
      local v = table.remove(t)
      acc += v or 0
    end
    if i % 7 == 0 then t[#t + 1] = i * 2 end
  end
  return acc, #t, t[1], t[#t]
end
for _ = 1, 4 do resize(50) end
print(resize(20))

local function raws(n)
  local t = {x = 1}
  local acc = 0
  for i = 1, n do
    rawset(t, "x", rawget(t, "x") + i)
    acc += t.x
    if i % 13 == 0 then t.y = i end
  end
  return acc, t.x, t.y
end
for _ = 1, 4 do raws(60) end
print(raws(30))

end
local function _f(...)
-- #t inline (the cached border, moved up by appends) and table.insert(t, v)
local function a(n) local t = {} for i = 1, n do t[#t + 1] = i * 2 end return #t, t[1], t[n] end
print(a(5000))
local function b(n) local t = {} for i = 1, n do table.insert(t, i) end return #t, t[n] end
print(b(5000))
-- removals and refills
local function c(n)
  local t, s = {}, 0
  for i = 1, n do
    t[#t + 1] = i
    if i % 3 == 0 then t[#t] = nil end
    if i % 7 == 0 then table.insert(t, -i) end
    s = s + #t
  end
  return s, #t
end
print(c(6000))
-- holes: any border is fine, but the same one the interpreter finds
local function d(n)
  local t = {}
  for i = 1, 64 do t[i] = i end
  t[10] = nil
  local s = 0
  for i = 1, n do s = s + #t end
  return s
end
print(d(1000))
-- a hash part, keys past the array
local function e(n) local t = { x = 1 } for i = 1, n do t[#t + 1] = i if i % 50 == 0 then t["k" .. i] = i end end return #t end
print(e(3000))
-- table.insert with a position, into tables with metatables, frozen
local function f(n) local t = {} for i = 1, n do table.insert(t, 1, i) end return #t, t[1], t[n] end
print(f(500))
local mt = setmetatable({}, { __newindex = function(t, k, v) rawset(t, k, v * 10) end })
local function g(n) for i = 1, n do table.insert(mt, i) end return #mt, mt[1], mt[n] end
print(g(400))
local fr = table.freeze({ 1, 2, 3 })
print(pcall(function() for i = 1, 300 do if i == 250 then table.insert(fr, i) end end end))
local ok = 0
local function h(n) local t = {} for i = 1, n do table.insert(t, i) if i == n - 10 then t = setmetatable({}, { __len = function() return 99 end }) end ok = ok + #t end return ok end
print(h(2000))

end
local function _f(...)
local function inv(n)
  local k, s = 3, 0
  for i = 1, n do
    s = s + k
    if i % 5 == 0 then k = k + 1 end
  end
  return s, k
end
print(inv(20000))
local function field(n)
  local cfg = {step = 2}
  local s = 0
  for i = 1, n do
    s = s + cfg.step
    if i % 7 == 0 then cfg.step = cfg.step + 1 end
  end
  return s
end
print(field(20000))
local function grow(n)
  local t = {1, 2, 3}
  local s = 0
  for i = 1, n do
    s = s + t[1] + #t
    if i % 9 == 0 then t[#t + 1] = i end
  end
  return s, #t
end
print(grow(5000))
local M1 = {__index = function() return 1 end}
local M2 = {__index = function() return 2 end}
local function meta(n)
  local o = setmetatable({}, M1)
  local s = 0
  for i = 1, n do
    s = s + o.x
    if i % 11 == 0 then setmetatable(o, (i % 22 == 0) and M1 or M2) end
  end
  return s
end
print(meta(10000))
local function branchy(n)
  local a, b, s = 0, 0, 0
  for i = 1, n do
    if i % 3 == 0 then a = a + i elseif i % 3 == 1 then b = b - i else s = s + a + b end
  end
  return a, b, s
end
print(branchy(30000))

end
local function _f(...)
local s = "hello world, this is a string for byte tests"
local function bytesum(n)
  local acc = 0
  for i = 1, n do acc = acc + string.byte(s, (i % #s) + 1) end
  return acc
end
print(bytesum(100000))
local function subs(n)
  local last
  for i = 1, n do last = string.sub(s, (i % 10) + 1, (i % 10) + 5) end
  return last
end
print(subs(100000))
local function bits(n)
  local h = 0
  for i = 1, n do
    h = bit32.bxor(bit32.band(h * 31 + i, 0xffffffff), bit32.rshift(h, 7))
    h = bit32.lrotate(h, 3)
  end
  return h
end
print(bits(100000))
local function mm(n)
  local lo, hi, t = math.huge, -math.huge, 0
  for i = 1, n do
    local x = math.sin(i) * 100
    lo = math.min(lo, x); hi = math.max(hi, x); t = t + math.cos(x)
  end
  return math.floor(lo), math.floor(hi), math.floor(t)
end
print(mm(100000))
local function types(n)
  local c = 0
  local vals = {1, "a", true, {}, 2.5}
  for i = 1, n do if type(vals[(i % 5) + 1]) == "string" then c = c + 1 end end
  return c
end
print(types(100000))
local b = buffer.create(256)
local function buf(n)
  local acc = 0
  for i = 1, n do
    buffer.writeu8(b, i % 256, i % 251)
    acc = acc + buffer.readu8(b, (i * 7) % 256)
  end
  return acc
end
print(buf(100000))
-- declines: byte of a number arg changes type mid-run
local mixed = {}
for i = 1, 200 do mixed[i] = (i < 150) and "abc" or 12345 end
local function decl(n)
  local c = 0
  for i = 1, n do c = c + (string.byte(tostring(mixed[(i % 200) + 1]), 1) or 0) end
  return c
end
print(decl(10000))
print(pcall(function() local t = 0 for i = 1, 100 do t = t + string.byte(nil) end end))

end
local function _f(...)
local function run(n) local s = 0 for i = 1, n do local acc = i local g = function() acc = acc + 1 return acc end s = s + g() + acc end return s end
print(run(10000))
local function mk(start) local c = start return function() c = c + 1 return c end end
local function counters(n) local s = 0 for i = 1, n do local f = mk(i) s = s + f() + f() end return s end
print(counters(10000))
local function keep(n)
  local fs = {}
  for i = 1, n do local j = i * 2 fs[(i % 16) + 1] = function() j = j + 1 return j end end
  local s = 0 for k = 1, 16 do s = s + fs[k]() + fs[k]() end
  return s
end
print(keep(5000))
local function outer(n)
  local total = 0
  local bump = function(d) total = total + d end
  for i = 1, n do bump(i) total = total + 1 if i % 100 == 0 then bump(-50) end end
  return total
end
print(outer(10000))
local function shared(n)
  local s = 0
  for i = 1, n do
    local x = i
    local get = function() return x end
    local set = function(v) x = v end
    set(get() * 2)
    s = s + get() + x
  end
  return s
end
print(shared(10000))
local function escape(n)
  local last
  for i = 1, n do
    local v = i
    if i % 1000 == 0 then last = function() return v end end
    v = v + 1
  end
  return last()
end
print(escape(10000))
local function brk(n)
  local f
  for i = 1, n do
    local k = i
    f = function() return k end
    if i == n - 3 then break end
    k = k * 10
  end
  return f()
end
print(brk(5000))
local function deep(n)
  local s = 0
  for i = 1, n do
    local a = i
    local function lvl1() local b = a + 1 local function lvl2() a = a + b return a end return lvl2() end
    s = s + lvl1() + a
  end
  return s
end
print(deep(5000))

end
local function _f(...)
math.randomseed(42)
local function rnd(n)
  local s = 0
  for i = 1, n do s = s + math.random(1, 100) + math.floor(math.random() * 10) end
  return s
end
print(rnd(100000))
local function fmt(n)
  local last, len = nil, 0
  for i = 1, n do last = string.format("%d:%s:%.2f", i, "x", i / 3); len = len + #last end
  return last, len
end
print(fmt(20000))
local function strs(n)
  local c = 0
  for i = 1, n do
    local s = string.rep("ab", (i % 5) + 1)
    c = c + #string.upper(s) + (string.find(s, "ba", 1, true) or 0)
  end
  return c
end
print(strs(20000))
local parts = {"a", "b", "c", 1, 2}
local function cat(n) local c = 0 for i = 1, n do c = c + #table.concat(parts, ",") end return c end
print(cat(20000))
local function clk(n) local t = 0 for i = 1, n do t = t + (os.clock() >= 0 and 1 or 0) end return t end
print(clk(20000))
local function err(n)
  local s = 0
  for i = 1, n do s = s + #string.rep("x", i == n - 2 and -1 or 2) end
  for i = 1, n do s = s + #string.format("%d", i == n - 2 and "oops" or i) end
  return s
end
print(pcall(err, 1000))
local function deep(n, d)  -- stack growth inside the C call path
  if d > 0 then return deep(n, d - 1) end
  local s = 0
  for i = 1, n do s = s + #string.format("%s%s%s", i, i, i) end
  return s
end
print(deep(5000, 150))

end
local function _f(...)
local function f(x) if x % 50 == 0 then error("bad " .. x) end return x * 2 end
local function pc(n) local s, errs = 0, 0 for i = 1, n do local ok, v = pcall(f, i) if ok then s = s + v else errs = errs + 1 end end return s, errs end
print(pc(10000))
local function xp(n) local s = 0 for i = 1, n do local ok, v = xpcall(f, function(e) return #e end, i) s = s + v end return s end
print(xp(5000))
local function sorts(n) local total = 0 for r = 1, n do local t = {5, 3, 9, 1, r % 7} local desc = r % 2 == 0 table.sort(t, function(a, b) if desc then return a > b end return a < b end) total = total + t[1] * 10 + t[5] end return total end
print(sorts(3000))
local function subs(n) local c = 0 for i = 1, n do local s = string.gsub("a1b2c3", "%d", function(d) c = c + tonumber(d) return "" end) c = c + #s end return c end
print(subs(3000))
local function upv(n) local x, y = 0, 0 local bump = function() x = x + 1 y = y + x end for i = 1, n do pcall(bump) x = x + i end return x, y end
print(upv(5000))
local function grow(n)
  local t = {} for i = 1, 8 do t[i] = i end
  local h = {a = 1, b = 2}
  local s = 0
  for i = 1, n do
    s = s + t[1] + h.a
    pcall(function() for k = 1, 20 do t[#t + 1] = k h["k" .. (i * 20 + k)] = k end end)
    s = s + t[1] + h.a + #t % 7
  end
  return s, #t
end
print(grow(500))
local function deep(d) if d == 0 then return 0 end return 1 + deep(d - 1) end
local function stack(n) local s = 0 for i = 1, n do local ok, v = pcall(deep, 150 + i % 50) s = s + v end return s end
print(stack(2000))
local function multi(...) return ... end
local function mret(n) local s = 0 for i = 1, n do local t = {pcall(multi, i, i + 1, (i % 3 == 0) and i or nil)} s = s + #t end return s end
print(mret(3000))
local function inl(n) local s = 0 local function w(i) return pcall(multi, i, 1) end for i = 1, n do local ok, a, b = w(i) s = s + a + b end return s end
print(inl(5000))
local co = coroutine.wrap(function()
  local s = 0
  for i = 1, 3000 do
    local ok, v = pcall(function() if i % 1000 == 0 then return coroutine.yield(i) end return i end)
    s = s + v
  end
  return "sum " .. s
end)
print(co()) print(co(1)) print(co(2)) print(co(3))
local function err(n) local s = 0 for i = 1, n do local t = {3, 2, 1} table.sort(t, function(a, b) if i == n then error("cmp " .. i) end return a < b end) s = s + t[1] end return s end
print(pcall(err, 500))
local function nested(n) local s = 0 for i = 1, n do pcall(function() for j = 1, 30 do s = s + j end end) end return s end
print(nested(2000))
local function rtypes(n)
  local s = 0 local t = {1, 2, 3}
  for i = 1, n do
    local r = table.find(t, i % 5)
    s = s + (r or 100)
    local ok, v = pcall(function() if i % 9 == 0 then return "x" end return i end)
    if type(v) == "string" then s = s + 1 else s = s + v end
    s = s + #tostring(table.find(t, i % 4))
  end
  return s
end
print(rtypes(5000))

end
local function _f(...)
-- C functions called by value (not as builtins) that change tables
local lib = { rs = rawset, sm = setmetatable, ti = table.insert, fr = table.freeze }
local function a(n) local t = {1, 2, 3} local s = 0 for i = 1, n do s = s + t[1] lib.rs(t, 1, t[1] + 1) end return s, t[1] end
print(a(3000))
local function b(n) local t = {5} local s = 0 for i = 1, n do s = s + (t[1] or 0) if i == 2000 then lib.sm(t, { __index = function() return 100 end }) lib.rs(t, 1, nil) end end return s end
print(b(3000))
local function c(n) local t = {} local s = 0 for i = 1, n do lib.ti(t, i) s = s + #t + (t[1] or 0) end return s end
print(c(3000))
local function d(n) local t = { x = 1 } local s = 0 for i = 1, n do s = s + t.x lib.rs(t, "x", i) end return s end
print(d(3000))
local function e(n) local t = {1} local s = 0 local ok = true for i = 1, n do if i == 1500 then lib.fr(t) end ok = pcall(function() t[1] = i end) and ok s = s + t[1] end return s, ok end
print(e(3000))
local function f(n) local t = {3, 1, 2} local s = 0 for i = 1, n do t[1] = (i * 7) % 5 table.sort(t) s = s + t[1] * 100 + t[3] end return s end
print(f(3000))
local function g(n) local t, u = {1, 2, 3}, {9, 9, 9} local s = 0 for i = 1, n do s = s + t[2] u[2] = i table.move(u, 1, 3, 1, t) end return s end
print(g(3000))
local function h(n) local t = {1, 2} local s = 0 for i = 1, n do s = s + (t[1] or -1) if i % 100 == 0 then table.clear(t) else t[1] = i end end return s end
print(h(3000))
local function k(n) local t = {} local s = 0 for i = 1, n do s = s + #t table.insert(t, 1, i) if #t > 10 then table.remove(t) end s = s + t[1] end return s end
print(k(3000))
local function m(n) local t = {} local s = 0 for i = 1, n do s = s + (getmetatable(t) and 1 or 0) if i == 1000 then setmetatable(t, {}) end end return s end
print(m(3000))

end
local function _f(...)
local scale = 3
local function run(n)
  local s = 0
  for i = 1, n do
    local k = i % 5
    local f = function(x) return x * k + scale end   -- value captures + upvalue
    s = s + f(i)
  end
  return s
end
print(run(100000))
local function keep(n)
  local fs = {}
  for i = 1, n do local j = i fs[(i % 10) + 1] = function() return j end end
  local s = 0 for i = 1, 10 do s = s + fs[i]() end
  return s
end
print(keep(10000))
local function nocap(n) local s = 0 for i = 1, n do local f = function(x) return x + 1 end s = s + f(i) end return s end
print(nocap(100000))
local function sorter(n)
  local total = 0
  for r = 1, n do
    local t = {5, 3, 9, 1}
    local desc = r % 2 == 0
    table.sort(t, function(a, b) if desc then return a > b end return a < b end)
    total = total + t[1]
  end
  return total
end
print(sorter(2000))
local function byref(n) local s = 0 for i = 1, n do local acc = i local g = function() acc = acc + 1 return acc end s = s + g() end return s end
print(byref(10000))

end
local function _f(...)
local words = {"apple", "banana", "cherry", "apple", "date", "fig", "banana"}
local function f(n)
  local eq, ne, lt, le, nk = 0, 0, 0, 0, 0
  for i = 1, n do
    local a, b = words[(i % 7) + 1], words[((i * 3) % 7) + 1]
    if a == b then eq = eq + 1 end
    if a ~= b then ne = ne + 1 end
    if a < b then lt = lt + 1 end
    if a <= b then le = le + 1 end
    if a ~= "apple" then nk = nk + 1 end
  end
  return eq, ne, lt, le, nk
end
print(f(100000))
local t1, t2 = {}, {}
local mt = {__eq = function(a, b) return true end}
local e1, e2 = setmetatable({}, mt), setmetatable({}, mt)
local objs = {t1, t2, t1, e1, e2, true, false, true, print, print, 1, "1"}
local function g(n)
  local c = 0
  for i = 1, n do
    local a, b = objs[(i % 12) + 1], objs[((i * 5) % 12) + 1]
    if a == b then c = c + 1 end
  end
  return c
end
print(g(100000))

end
local function _f(...)
local P = {}
P.__index = P
P.__lt = function(a, b) return a.v < b.v end
P.__le = function(a, b) return a.v <= b.v end
P.__eq = function(a, b) return a.v == b.v end
local function new(v) return setmetatable({v = v}, P) end
local Q = {__lt = function(a, b) return a.k < b.k end}   -- no __le: a <= b is not (b < a)
local function q(k) return setmetatable({k = k}, Q) end
local Weird = {__eq = function(a, b) return false end, __lt = function(a, b) if a.n > 5 then return nil end return 1 end}

local items = {} for i = 1, 300 do items[i] = new((i * 37) % 101) end
local function count(n)
  local lt, le, eq, self_eq = 0, 0, 0, 0
  for r = 1, n do
    for i = 2, #items do
      local a, b = items[i - 1], items[i]
      if a < b then lt = lt + 1 end
      if a <= b then le = le + 1 end
      if a == b then eq = eq + 1 end
      if not (a > b) then lt = lt + 1 end
      if a ~= b then eq = eq + 2 end
      if a == a then self_eq = self_eq + 1 end
    end
  end
  return lt, le, eq, self_eq
end
print(count(5))
local qs = {} for i = 1, 200 do qs[i] = q(i % 13) end
local function qcount(n) local c = 0 for r = 1, n do for i = 2, #qs do if qs[i-1] <= qs[i] then c = c + 1 end if qs[i] >= qs[i-1] then c = c + 10 end end end return c end
print(qcount(5))
local w = {} for i = 1, 100 do w[i] = setmetatable({n = i % 10}, Weird) end
local function wcount(n) local c = 0 for r = 1, n do for i = 1, #w do local x = w[i] if x == x then c = c + 1 end if x < w[1] then c = c + 2 end end end return c end
print(wcount(5))
-- plain tables (no metatable): identity
local plain = {} for i = 1, 100 do plain[i] = (i % 3 == 0) and plain[1] or {} end
local function pcount(n) local c = 0 for r = 1, n do for i = 1, #plain do if plain[i] == plain[1] then c = c + 1 end end end return c end
print(pcount(5))
-- metatable without __eq on one side
local M = {} local mixed = {} for i = 1, 100 do mixed[i] = (i % 2 == 0) and setmetatable({}, M) or setmetatable({v = i}, P) end
local function mcount(n) local c = 0 for r = 1, n do for i = 2, #mixed do if mixed[i] == mixed[i - 1] then c = c + 1 end if mixed[i] == mixed[i] then c = c + 2 end end end return c end
print(mcount(5))
-- metatable changes while running
local function flip(n) local c = 0 local a, b = new(1), new(2) for i = 1, n do if i == n // 2 then P.__lt = function(x, y) return x.v > y.v end end if a < b then c = c + 1 end end return c end
print(flip(1000))
local function errs() local t = {} for i = 1, 100 do local ok, e = pcall(function() return items[1] < {} end) t[#t+1] = tostring(ok) end return t[1] .. t[100] end
print(errs())

end
local function _f(...)
-- concat results cached per site: must match string.format through GCs
local bad = 0
local function run(n, m, gcevery, pre)
  local acc = 0
  for i = 1, n do
    local k = pre .. (i % m)
    if k ~= string.format("%s%d", pre, i % m) then bad = bad + 1 end
    acc = acc + #k
    if gcevery > 0 and i % gcevery == 0 then collectgarbage() end
    if i % 7 == 0 then local junk = {} for j = 1, 20 do junk[j] = tostring(j * i) .. "x" end end
  end
  return acc
end
print(run(20000, 100, 0, "a"), run(20000, 5000, 0, "b"), run(20000, 300, 997, "c"), run(30000, 50000, 1501, "d"))
-- string .. string, number .. string, floats, -0
local function mix(n)
  local t = {}
  for i = 1, n do
    local a = (i % 3 == 0) and -0.0 or (i % 17) * 0.5
    local s = a .. "|" 
    local r = "q" .. s
    t[#t + 1] = r
    if i % 10 == 0 then local g = {} for j = 1, 30 do g[j] = {j} end end
  end
  return table.concat(t, ",", 1, 40), #t
end
print(mix(20000))
-- an operand string freed and its address reused between uses
local function fresh(n)
  local c = 0
  for i = 1, n do
    local p = string.rep("p", 1 + i % 5) .. tostring(i % 11)
    local k = p .. 7
    if k ~= p .. "7" then bad = bad + 1 end
    c = c + #k
    if i % 500 == 0 then collectgarbage() end
  end
  return c
end
print(fresh(20000), bad)

end
local function _f(...)
-- constants that compare equal but differ: -0 / 0, and NaN
local function f(n) local s, z1, z2, nn = 0, 0, 0, 0 for i = 1, n do local a, b = -0.0, 0.0 z1 = 1 / a z2 = 1 / b s = s + (i % 2 == 0 and a or b) nn = 0/0 end return z1, z2, 1 / s, nn ~= nn end
print(f(3000))
local function g(n) local t = {} for i = 1, n do t[i % 4 + 1] = (i % 2 == 0) and -0.0 or 0.0 end return tostring(t[1]), tostring(t[2]), tostring(t[3]), tostring(t[4]) end
print(g(3001))
local function h(n) local c = 0 for i = 1, n do local x = i * 0.0 local y = -i * 0.0 if 1 / x > 0 then c = c + 1 end if 1 / y < 0 then c = c + 10 end end return c end
print(h(3000))

end
local function _f(...)
local p = {x = 1, y = 2, vx = 0.5, vy = -0.25, name = "p"}
local function step(o, n)
  for i = 1, n do
    o.x = o.x + o.vx
    o.y = o.y + o.vy
    if o.x > 100 then o.vx = -o.vx end
  end
  return o.x, o.y
end
print(step(p, 100000))
-- shape change mid-run: rehash moves fields
for k = 1, 20 do p["extra" .. k] = k end
print(step(p, 100000))
-- a different object with other layout
local q = {vy = 1, vx = 2, y = 3, x = 4}
print(step(q, 1000))
-- missing field -> interpreter
local r = {x = 1, y = 2, vx = 1}
print(pcall(step, r, 10))
-- globals
G1 = 0
for i = 1, 100000 do G1 = G1 + i end
print(G1)
-- metatable present but fields exist
local mt = setmetatable({x = 1, y = 1, vx = 1, vy = 1}, {__index = function() return 0 end})
print(step(mt, 1000))
-- read-only table
local ro = table.freeze({x = 1, y = 1, vx = 1, vy = 1})
print(pcall(step, ro, 10))

end
local function _f(...)
-- fields carried in registers across iterations (several per table), a
-- hoisted check that a method isn't the object's own field
local obj = { a = 1, b = 2, c = 3 }
local function f(n) for i = 1, n do obj.a = obj.b + obj.c obj.b = obj.a - 1 end return obj.a, obj.b, obj.c end
print(f(5000))
-- two names for one table: stores through either
local t1 = { x = 1, y = 2 }
local t2 = t1
local function g(n) for i = 1, n do t1.x = t2.y + 1 t2.y = t1.x * 0.5 end return t1.x, t2.y end
print(g(3000))
-- an exit in the middle: memory holds what the iteration stored
local o2 = { p = 0, q = 0 }
local function h(n)
  for i = 1, n do
    o2.p = o2.p + i
    if i == n - 7 then return o2.p, o2.q end
    o2.q = o2.q + o2.p
  end
end
print(h(4000))
print(o2.p, o2.q)
-- methods: the object gains a field of the method's name mid-loop
local P = {} P.__index = P
function P:v() return self.k * 2 end
local p = setmetatable({ k = 3 }, P)
local function m(n)
  local s = 0
  for i = 1, n do
    s = s + p:v()
    if i == n // 2 then rawset(p, "v", function() return 100 end) end
  end
  return s
end
print(m(4000))
local q = setmetatable({ k = 5 }, P)
local function m2(n) local s = 0 for i = 1, n do s = s + q:v() if i == 3000 then P.v = function(self) return -self.k end end end return s end
print(m2(5000))
-- new objects that never escape, and ones that do
local Pt = {} Pt.__index = Pt
function Pt.new(x, y) return setmetatable({ x = x, y = y }, Pt) end
function Pt:sum() return self.x + self.y end
local keep = {}
local function k(n)
  local s = 0
  for i = 1, n do
    local o = Pt.new(i, -i * 0.5)
    s = s + o.x + o:sum()
    if i % 1000 == 0 then keep[#keep + 1] = o end
  end
  return s, #keep, keep[#keep].y, getmetatable(keep[1]) == Pt
end
print(k(10000))

end
local function _f(...)
local rows = {} for i = 1, 200 do rows[i] = {i, i * 2, i * 3} end
local function sum_ipairs(n) local s = 0 for r = 1, n do for _, row in ipairs(rows) do for _, v in ipairs(row) do s = s + v end end end return s end
print(sum_ipairs(20))
local function sum_pairs(n) local s = 0 for r = 1, n do for _, row in ipairs(rows) do for k, v in pairs(row) do s = s + v * k end end end return s end
print(sum_pairs(20))
local function sum_plain(n) local s = 0 for r = 1, n do for _, row in rows do for _, v in row do s = s + v end end end return s end
print(sum_plain(20))
local mixed = {} for i = 1, 100 do mixed[i] = (i % 7 == 0) and {i, x = 1} or {i, i} end
local function mix(n) local s = 0 for r = 1, n do for _, t in ipairs(mixed) do for k, v in pairs(t) do s = s + v end end end return s end
print(mix(20))
local ragged = {} for i = 1, 100 do local t = {} for j = 1, (i % 5) do t[j] = j end ragged[i] = t end
local function rag(n) local s = 0 for r = 1, n do for _, t in ipairs(ragged) do for _, v in ipairs(t) do s = s + v end end end return s end
print(rag(20))

end
local function _f(...)
-- GC objects stored into old tables while the collector runs incrementally
local keep = {}
for i = 1, 64 do keep[i] = 0 end
local holder = {a = 0, b = 0}
local strs = {"x", "y", "z", "w"}
local function fill(n)
  for i = 1, n do
    local t = {re = i, im = -i}          -- DUPTABLE + field stores
    keep[(i % 64) + 1] = t               -- array store of a new table (barrier)
    holder.a = t                         -- field store of a new table (barrier)
    holder.b = strs[(i % 4) + 1]         -- field store of a string
  end
end
for r = 1, 30 do
  fill(20000)
  local junk = {} for j = 1, 2000 do junk[j] = {j} end
end
collectgarbage()
local s = 0
for i = 1, 64 do s = s + keep[i].re + keep[i].im * 2 end
print(s, holder.a.re, holder.b)
-- length
local function lens(t, n)
  local s = 0
  for i = 1, n do s = s + #t + #"hello" end
  return s
end
print(lens({1, 2, 3}, 1000), lens({}, 1000))
-- NEWTABLE in a loop with array writes
local function mk(n)
  local last
  for i = 1, n do local t = {} ; last = t end
  return last ~= nil
end
print(mk(100000))
-- many allocations: memory must stay bounded
local before = collectgarbage("count")
local function churn(n) local x for i = 1, n do x = {k = i} end return x.k end
print(churn(3000000))
print(collectgarbage("count") - before < 20000)

end
local function _f(...)
local arr = {} for i = 1, 1000 do arr[i] = i * 0.5 end
local function sum_ipairs(t) local s = 0 for _, v in ipairs(t) do s = s + v end return s end
local function sum_pairs(t) local s = 0 for k, v in pairs(t) do s = s + v + (type(k) == "number" and k or 0) end return s end
local function sum_plain(t) local s = 0 for k, v in t do s = s + v end return s end
for r = 1, 3 do print(sum_ipairs(arr), sum_pairs(arr), sum_plain(arr)) end
local mixed = {} for i = 1, 500 do mixed[i] = i end
mixed.x = 10; mixed.y = 20
print(sum_pairs(mixed))
local holes = {} for i = 1, 600 do holes[i] = i end
holes[300] = nil
print(sum_ipairs(holes), sum_pairs(holes))
local kinds = {} for i = 1, 400 do kinds[i] = (i < 300) and i or tostring(i) end
local function count(t) local c = 0 for _, v in ipairs(t) do if type(v) == "number" then c = c + 1 end end return c end
print(count(kinds))
local nested = {} for i = 1, 100 do nested[i] = {i, i + 1} end
local function deep(t) local s = 0 for _, p in ipairs(t) do for _, q in ipairs(p) do s = s + q end end return s end
print(deep(nested))

end
local function _f(...)
local vals = {1, -1, 0, -0.0, 0/0, 1/0, -1/0, 2.5, 7, 3, 21, 1e300}
local function a(n) local x, y = 0, 0 for i = 1, n do local v = vals[i % #vals + 1]
  if v < 2 then x = x + v else y = y - v end
  if v <= 0 then x = x * 0.5 end
  if not (v < 1) then y = y + 1 end
  if v == 7 then x = x + 100 elseif v ~= v then y = y + 0.25 elseif v >= 3 then x = x - 3 else y = y * 1.0001 end
  if v == 0 then x = -x end
end return x, y end
print(a(5000))
local function b(n) local s = 0 for i = 1, n do
  local t
  if i % 5 == 0 then t = i * 2 local u = t + 1 s = s + u else t = -i end
  s = s + t
  if i % 3 ~= 1 then if i % 2 == 0 then s = s + 1 else s = s - 1 end else s = s * 0.999 end
end return s end
print(b(30000))
local function c(n) local s, cnt = 0, 0 for i = 1, n do
  if i % 7 == 0 then s = s + i elseif i % 3 == 0 then s = s - i else s = s + 1 end
  if s > 1000 then cnt = cnt + 1 s = s - 1000 end
end return s, cnt end
print(c(100000))
-- not convertible: calls, strings, break, type changes
local function d(n) local s, str, z = 0, "", 0 for i = 1, n do
  if i % 4 == 0 then s = s + math.abs(-i) else s = s - 1 end
  if i % 9 == 0 then str = "x" .. (i % 10) end
  if i % 11 == 0 then z = "s" else z = 1 end
  if s > 1e9 then break end
end return s, str, z end
print(d(20000))
local function e(n) local s = 0 for i = 1, n do
  local m = i % 6
  if m == 1 then s = s + 1 elseif m == 2 then s = s + 2 elseif m == 3 then s = s + 3 elseif m == 4 then s = s + 4 else s = s - 9 end
end return s end
print(e(60000))
-- a value in an arm read after an exit elsewhere
local t = {} for i = 1, 100 do t[i] = i end
local function f(n) local acc, last = 0, 0 for i = 1, n do
  if i % 2 == 0 then last = i * 3 else last = i end
  acc = acc + (t[i % 120 + 1] or last)
end return acc, last end
print(f(20000))

end
local function _f(...)
local function fmt(i) return string.format("%d-%s", i, "x") end
local function label(i) return "n" .. i .. "!" end
local function run(n) local c = 0 for i = 1, n do c = c + #fmt(i) + #label(i) end return c end
print(run(50000))
local function bad(i) if i == 900 then return string.rep("x", "oops") end return string.rep("x", 2) end
local function run2(n) local c = 0 for i = 1, n do c = c + #bad(i) end return c end
print(pcall(run2, 1000))
local function cbad(i) return "v" .. (i == 950 and {} or i) end
local function run3(n) local c = 0 for i = 1, n do c = c + #cbad(i) end return c end
print(pcall(run3, 1000))
local mt = {__index = function() return 0 end}
local function newkeys(n) local t = setmetatable({}, mt) for i = 1, n do t[i] = i; t["k" .. (i % 10)] = i end return #t, t.k3 end
print(newkeys(10000))
local ni = {__newindex = function(t, k, v) rawset(t, k, v * 2) end}
local function newidx(n) local t = setmetatable({}, ni) for i = 1, n do t[i] = i end return t[n] end
print(newidx(1000))
local function frozen(n) local t = table.freeze({1, 2}) for i = 1, n do if i == n then t[3] = 1 end end end
print(pcall(frozen, 1000))

end
local function _f(...)
local function A(i, j)
  local ij = i + j - 1
  return 1.0 / (ij * (ij - 1) * 0.5 + i)
end
local function run(n)
  local s = 0
  for i = 1, n do s = s + A(i, 3) end
  return s
end
for k = 1, 5 do print(run(100000)) end
-- upvalue (mutable) + math
local scale = 2
local function g(x) return math.sqrt(x) * scale + math.floor(x / 3) + math.abs(-x) end
local function run2(n)
  local s = 0
  for i = 1, n do s = s + g(i) end
  return s
end
print(run2(100000)); scale = 3; print(run2(100000))
-- exit inside the inlined callee (type change on the 2nd call)
local function h(t, i) if t[i] > 5 then return t[i] * 2 end return t[i] end
local function run3(t)
  local s = 0
  for i = 1, #t do s = s + h(t, i) end
  return s
end
local t = {} for i = 1, 1000 do t[i] = i % 10 end
print(run3(t))
t[500] = 0.5; print(run3(t))
local u = {} for i = 1, 1000 do u[i] = i % 10 end
print(run3(u))
-- nested inline, missing params
local function k1(a, b) return (b or 0) + a end
local function k2(a) return k1(a) * 2 end
local s = 0 for i = 1, 100000 do s = s + k2(i) end print(s)
-- callee changes
local fns = {function(x) return x + 1 end, function(x) return x * 2 end}
local function run4(f) local s = 0 for i = 1, 1000 do s = s + f(i) end return s end
print(run4(fns[1]), run4(fns[2]), run4(fns[1]))

end
local function _f(...)
-- nested while/repeat loops of varying trip counts (inner loops get their
-- own traces before the outer ones)
local function fannkuch(n)
  local p, q, s, sign, maxflips, sum = {}, {}, {}, 1, 0, 0
  for i = 1, n do p[i] = i; q[i] = i; s[i] = i end
  repeat
    local q1 = p[1]
    if q1 ~= 1 then
      for i = 2, n do q[i] = p[i] end
      local flips = 1
      repeat
        local qq = q[q1]
        if qq == 1 then
          sum = sum + sign * flips
          if flips > maxflips then maxflips = flips end
          break
        end
        q[q1] = q1
        if q1 >= 4 then
          local i, j = 2, q1 - 1
          repeat q[i], q[j] = q[j], q[i]; i = i + 1; j = j - 1; until i >= j
        end
        q1 = qq; flips = flips + 1
      until false
    end
    if sign == 1 then
      p[2], p[1] = p[1], p[2]; sign = -1
    else
      p[2], p[3] = p[3], p[2]; sign = 1
      for i = 3, n do
        local sx = s[i]
        if sx ~= 1 then s[i] = sx - 1; break end
        if i == n then return sum, maxflips end
        s[i] = i
        local t = p[1]; for j = 1, i do p[j] = p[j + 1] end; p[i + 1] = t
      end
    end
  until false
end
for n = 5, 8 do print(n, fannkuch(n)) end
-- a side path that gives the table a metatable: the loop's own checks of
-- it must run again
local log = {}
local function f(n)
  local t = {}
  for i = 1, 64 do t[i] = 0 end
  local i = 1
  while i <= n do
    local k = i % 64 + 1
    t[k] = t[k] + 1
    if i == n - 50 then
      setmetatable(t, { __newindex = function(tt, kk, v) log[#log + 1] = kk rawset(tt, kk, v) end })
      t[k] = nil
    end
    local j = 0
    while j < (i % 3) do j = j + 1 t[k] = (t[k] or 0) + j end
    i = i + 1
  end
  local c = 0
  for x = 1, 64 do c = c + (t[x] or 0) end
  return c, #log
end
print(f(3000))
-- inner loops that only ever run once or twice
local function g(n)
  local s = 0
  for i = 1, n do
    local k = i % 2
    repeat s = s + k k = k - 1 until k < 0
    local m = 0
    while m < (i % 3) do m = m + 1 s = s + m end
  end
  return s
end
print(g(20000))

end
local function _f(...)
local function s1(a, b, x0) local x = x0 for i = a, b do x = x + i end return x end
local function s2(a, b, st, x0) local x = x0 for i = a, b, st do x = x - (i * 3 - 7) end return x end
local function s3(n, x0) local x = x0 for i = 1, n do x = 5 + x end return x end
print(s1(1, 30000, 0), s1(-30000, 30000, 7), s1(1, 30000, -0.0), s1(1, 30000, 0.5), s1(1, 30000, 2^52), s1(1, 30000, 2^50), s1(1, 30000, -2^53), s1(1, 30000, 1/0))
print(s2(1, 30000, 1, 0), s2(30000, 1, -1, 3), s2(-1000000000, 1000000000, 100000, 1), s2(1, 30000, 2, 2^51 - 1))
print(s3(30000, 1), s3(30000, 2^53 - 10), s3(30000, 0/0))
print(s1(1, 1000000000, 0) == 500000000500000000, s1(1000000000 - 20000, 1000000000, 2^51))
-- a side trace that sets x huge, then the body re-entered
local t = {} for i = 1, 50 do t[i] = i end
local function side(n) local x = 0 for i = 1, n do x = x + i if t[i % 64 + 1] == nil and i > 20000 then x = x + 2^53 + 2^52 * 0.5 x = x .. "" x = tonumber(x) end end return x end
print(side(30000))
local function side2(n) local x = 0 for i = 1, n do x = x + i if t[i % 64 + 1] == nil then x = x * 1.5 x = x .. "" x = tonumber(x) end end return x end
print(side2(30000))
-- nested forms
local function n1(n, x0) local x = x0 for i = 1, n do x = (x + i) + 1 end return x end
local function n2(n, x0) local x = x0 for i = 1, n do x = x - i - 2 + i * 4 end return x end
local function n3(n, x0) local x = x0 for i = n, 1, -3 do x = 7 - (i - x) end return x end
local function bad1(n, x0) local x = x0 for i = 1, n do x = x + x - i end return x end
local function bad2(n, x0) local x = x0 for i = 1, 60 do x = 2 * x + i end return x end
local function bad3(n, x0) local x = x0 for i = 1, n do x = -x + i end return x end
print(n1(30000, 0), n1(30000, 2^51 - 5), n2(30000, -3), n3(30000, 1), n3(30000, 0.25))
print(bad1(40, 1), bad2(0, 3), bad3(30001, 5))
-- upvalue accumulators
local function mk() local c = 0 return function(s) c = c + s + 1 return c end, function() return c end end
local inc, get = mk()
local function drive(n) local x = 0 for i = 1, n do x = inc(i) end return x end
print(drive(30000), get())
local inc2, get2 = mk()
local function drive2(n) local x = 0 for i = 1, n do x = inc2(i) if i == 25000 then inc2(0.5) end end return x end
print(drive2(30000), get2())
local co = coroutine.wrap(function() local inc3, get3 = mk() for k = 1, 3 do drive(1) for i = 1, 20000 do inc3(i) end coroutine.yield(get3()) end end)
print(co(), co(), co())

end
local function _f(...)
local t = {} for i = 1, 1024 do t[i] = i * 1.5 end
local function sum(a, b, st) local s = 0 for i = a, b, st do s = s + (t[(i % 1024) + 1] or -1) + (t[i % 64 + 3] or -2) end return s end
print(sum(1, 30000, 1), sum(30000, 1, -1), sum(-5000, 5000, 3), sum(0.5, 3000.5, 1), sum(1, 3000, 0.5))
print(sum(2^31 - 100, 2^31 + 100, 1), sum(-2^31 - 100, -2^31 + 100, 1), sum(2^30 - 50, 2^30 + 50, 7))
print(sum(1, 100000, 70000), sum(1, 2^33, 2^31), sum(1e9, 1e9 + 3000, 1))
local function neg(n) local s = 0 for i = -n, n do s = s + (t[(i % 8) + 1]) + (t[(i - 3) % 16 + 1]) end return s end
print(neg(5000))
local function nest(n) local s = 0 for i = 1, n do for j = 1, 9 do s = s + t[((i + j) % 32) + 1] end end return s end
print(nest(3000))

end
local function _f(...)
-- integer conversions whose entry checks fail: the loops rerun as floats
local function acc(n, x0) local x = x0 for i = 1, n do x = x + i * 0.5 end return x end
print(acc(3000, 0), acc(3000, 0))

print(acc(80000000, 0), acc(3000, 2^60), acc(3000, 0.1))

local function wide(a, b) local s = 0 for i = a, b do s = s + i if i > a + 100000 then break end end return s end
print(wide(1, 3000), wide(3000000000, 3000200000), wide(-2^40, -2^40 + 5000))
local function modl(n, x0) local x = x0 for i = 1, n do x = (x * 3 + i) % 1000003 end return x end
print(modl(3000, 1), modl(3000, 5000000), modl(3000, 7))

end
local function _f(...)
local function up(a, b, st) local s, n = 0, 0 for i = a, b, st do s = s + i n = n + 1 end return s, n end
print(up(1, 3000.5, 1), up(1, 3000.9, 2), up(0.5, 3000, 1), up(-3000.5, 2.5, 1))
print(up(3000, 1, -1), up(3000.7, 1.2, -1), up(3000, -3000.5, -3), up(5, 1, 1), up(1, 5, -1))
print(up(1, 2^40, 2^30), up(1, 1e12, 1e11), up(2^30 - 5, 2^30 + 3000, 1), up(-2^31, -2^31 + 2000, 1))
local ok = pcall(function() local c = 0 for i = 1, math.huge do c = c + 1 if c == 5000 then error("x") end end end) print(ok)
local function nan(b) local c = 0 for i = 1, b do c = c + 1 end return c end print(nan(0/0), nan(2500.0000001), nan(-0.0))
local function brk(n) local s = 0 for i = 1, n do s = s + i if i * i > 5000000 then break end end return s end print(brk(10000))

end
local function _f(...)
local function mk(body, m) return loadstring((body:gsub("MOD", tostring(m))))() end
local lcg_src = "return function(n, x0) local x = x0 for i = 1, n do x = (x * 1103 + i * 7 - 5000) % MOD end return x end"
local sq_src = "return function(n, x0) local x = x0 for i = 1, n do x = (x * x + 3) % MOD end return x end"
local neg_src = "return function(n, x0) local x = x0 for i = n, 1, -1 do x = (-x - i * 3) % MOD end return x end"
for _, m in ipairs({1000003, 97, 2147483647, 65536, 1009, 2, 3}) do
  local f = mk(lcg_src, m)
  print(m, f(20000, 1), f(20000, -7), f(20000, -0.0), f(20000, 0.5), f(20000, m + 5), f(20000, -(m - 1)), f(20000, 1/0), f(20000, 0/0))
end
for _, m in ipairs({65521, 67108863, 94906267, 2147483647}) do local f = mk(sq_src, m) print(m, f(20000, 2), f(20000, -3)) end
for _, m in ipairs({1000003, 7}) do local f = mk(neg_src, m) print(m, f(20000, 5), f(20000, -5)) end
-- exits reading x mid-loop, a side trace and body re-entry
local t = {} for i = 1, 50 do t[i] = i end
local function mixed(n) local x, s = 1, 0 for i = 1, n do x = (x + i * 3) % 1000003 if t[i % 60 + 1] == nil then s = s + x .. "" s = tonumber(s) end end return x, s end
local function mixed2(n) local x, s = 1, 0 for i = 1, n do x = (x + i * 3) % 13 if t[i % 60 + 1] == nil then s = s + x .. "" s = tonumber(s) end end return x, s end
print(mixed(30000)) print(mixed2(30000))
local function outside(n) local x, acc = 7, 0 for i = 1, n do acc = acc + x / 2 x = (x + i) % 1000 end return x, acc end
print(outside(30000))
local function brk(n) local x = 3 for i = 1, n do x = (x * 31 + i) % 100003 if x == 4242 then break end end return x end
print(brk(200000))

end
local function _f(...)
local function nest(n)
  local s = 0
  for i = 1, n do
    for j = 1, (i % 17) + 3 do s = s + i * j end
    s = s - i
  end
  return s
end
print(nest(20000))
local function alloc(n)
  local keep = {}
  for i = 1, n do
    local t = {}
    for j = 1, 6 do t[j] = i + j end
    keep[(i % 100) + 1] = t
  end
  local s = 0 for i = 1, 100 do s = s + keep[i][6] end
  return s, collectgarbage("count") > 0
end
print(alloc(30000))
local function changing(n)
  local s = 0
  local vals = {}
  for i = 1, n do
    local v = (i > n / 2) and "x" or i
    for j = 1, 5 do
      if type(v) == "number" then s = s + v * j else s = s + #v * j end
    end
  end
  return s
end
print(changing(20000))
local function brk(n)
  local s = 0
  for i = 1, n do
    local j = 0
    while true do
      j = j + 1
      if j * j > i then break end
      s = s + j
    end
  end
  return s
end
print(brk(20000))
local function three(n)
  local s = 0
  for a = 1, n do for b = 1, 4 do for c = 1, 3 do s = s + a * b + c end end end
  return s
end
print(three(5000))
local function heap(n)
  local ra = {} for i = 1, n do ra[i] = (i * 7919) % 1000 end
  local l, ir = math.floor(n / 2) + 1, n
  while true do
    local rra
    if l > 1 then l = l - 1 rra = ra[l] else rra = ra[ir] ra[ir] = ra[1] ir = ir - 1 if ir == 1 then ra[1] = rra break end end
    local i, j = l, l * 2
    while j <= ir do
      if j < ir and ra[j] < ra[j + 1] then j = j + 1 end
      if rra < ra[j] then ra[i] = ra[j] i = j j = j + i else j = ir + 1 end
    end
    ra[i] = rra
  end
  local ok = true for i = 1, n - 1 do if ra[i] > ra[i + 1] then ok = false end end
  return ok, ra[1], ra[n]
end
print(heap(5000))

end
local function _f(...)
local function test()


local Complex={type="package"}

local function complex(x,y)
 return setmetatable({ re=x, im=y }, Complex.metatable)
end

function Complex.conj(x,y)
 return complex(x.re,-x.im)
end

function Complex.norm2(x)
 local n=Complex.mul(x,Complex.conj(x))
 return n.re
end

function Complex.abs(x)
 return sqrt(Complex.norm2(x))
end

function Complex.add(x,y)
 return complex(x.re+y.re,x.im+y.im)
end

function Complex.mul(x,y)
 return complex(x.re*y.re-x.im*y.im,x.re*y.im+x.im*y.re)
end

Complex.metatable={
	__add = Complex.add,
	__mul = Complex.mul,
}

local function abs(x)
 return math.sqrt(Complex.norm2(x))
end

xmin=-2.0	xmax=2.0	ymin=-2.0	ymax=2.0
N=(arg and arg[1]) or 64

function level(x,y)
 local c=complex(x,y)
 local l=0
 local z=c
 repeat
  z=z*z+c
  l=l+1
 until abs(z)>2.0 or l>255
 return l-1
end

dx=(xmax-xmin)/N
dy=(ymax-ymin)/N

print("P2")
print("# mandelbrot set",xmin,xmax,ymin,ymax,N)
print(N,N,255)
local S = 0
for i=1,N do
 local x=xmin+(i-1)*dx
 for j=1,N do
  local y=ymin+(j-1)*dy
  S = S + level(x,y)
 end
 -- if i % 10 == 0 then print(collectgarbage("count")) end
end
print(S)

print("S", S) do return end assert(N ~= 64 or S == 109250)


end
for r = 1, 8 do test() end

end
local function _f(...)
-- two names for one table: a store through b must be seen through a
local function f(a, b, n)
  local s = 0
  for i = 1, n do
    s = s + a.x
    b.x = b.x + 1
  end
  return s, a.x
end
local t = {x = 0}
print(f(t, t, 1000))
print(f(t, {x = 0}, 1000))
-- array: invariant index load, store through a variable index
local function g(arr, n)
  local s = 0
  for i = 1, n do
    s = s + arr[1]
    arr[(i % 3) + 1] = arr[(i % 3) + 1] + 1
  end
  return s
end
print(g({1, 2, 3}, 1000))
-- same slot written by an inlined call
local function bump(o) o.v = o.v + 2 end
local function h(o, n)
  local s = 0
  for i = 1, n do
    s = s + o.v
    bump(o)
  end
  return s, o.v
end
print(h({v = 1}, 1000))
-- field and array of the same table
local function k(o, n)
  for i = 1, n do
    o[1] = o[1] + o.w
    o.w = o.w + 1
  end
  return o[1], o.w
end
print(k({5, w = 1}, 1000))
-- exits mid-loop must see stored memory
local function m(o, n)
  for i = 1, n do
    o.c = o.c + 1
    if o.c == 500 then o.flag = true end
  end
  return o.c, o.flag
end
print(m({c = 0, flag = false}, 1000))
-- loads in an inner inlined function of two different tables, same layout
local function sum2(p, q) return p.a + q.a end
local function z(p, q, n)
  local s = 0
  for i = 1, n do p.a = p.a + 1; s = s + sum2(p, q) end
  return s
end
local P = {a = 1}
print(z(P, P, 100), z(P, {a = 5}, 100))

end
local function _f(...)
local C = {}
local function cx(r, i) return setmetatable({re = r, im = i}, C) end
C.__add = function(a, b) return cx(a.re + b.re, a.im + b.im) end
C.__mul = function(a, b) return cx(a.re * b.re - a.im * b.im, a.re * b.im + a.im * b.re) end
C.__sub = function(a, b) if type(b) == "number" then return cx(a.re - b, a.im) end return cx(a.re - b.re, a.im - b.im) end
C.__unm = function(a) return cx(-a.re, -a.im) end
local function iter(n)
  local z, c = cx(0, 0), cx(0.25, 0.5)
  local s = 0
  for i = 1, n do
    z = z * z + c
    if z.re * z.re + z.im * z.im > 4 then z = cx(0, 0) end
    s = s + z.re
  end
  return s
end
print(iter(100000))
local function more(n)
  local z, s = cx(1, 1), 0
  for i = 1, n do local w = -z - 0.5; s = s + w.re + w.im end
  return s
end
print(more(100000))
-- a metamethod with a side effect on an existing table: must stay correct
local log = {n = 0}
local L = {}
L.__add = function(a, b) log.n = log.n + 1; return a.v + b end
local function side(n) local o = setmetatable({v = 1}, L) local s = 0 for i = 1, n do s = s + (o + i) end return s, log.n end
print(side(10000))
-- operand types change
local vals = {}
for i = 1, 300 do vals[i] = (i % 3 == 0) and cx(i, 0) or i end
local function mixed(n) local s = 0 for i = 1, n do local v = vals[(i % 300) + 1] local r = v + 1 s = s + (type(r) == "table" and r.re or r) end return s end
print(pcall(mixed, 30000))

end
local function _f(...)
local Point = {}
Point.__index = Point
function Point.new(x, y) return setmetatable({x = x, y = y}, Point) end
function Point:len2() return self.x * self.x + self.y * self.y end
function Point:add(o) self.x = self.x + o.x; self.y = self.y + o.y end
local function run(n)
  local p, q, s = Point.new(1, 2), Point.new(0.5, -0.25), 0
  for i = 1, n do p:add(q); s = s + p:len2() end
  return s
end
print(run(100000))
-- method shadowed by an own field halfway
local function run2(n)
  local p, s = Point.new(1, 1), 0
  for i = 1, n do
    if i == n // 2 then p.len2 = function() return 1000 end end
    s = s + p:len2()
  end
  return s
end
print(run2(10000))
-- string methods (C functions with fast builtins)
local str = "the quick brown fox"
local function run3(n)
  local c = 0
  for i = 1, n do c = c + str:byte((i % #str) + 1) + #str:sub(2, 5) end
  return c
end
print(run3(100000))
-- local alias of a C builtin
local sin, floor = math.sin, math.floor
local function run4(n) local s = 0 for i = 1, n do s = s + floor(sin(i) * 100) end return s end
print(run4(100000))
-- method on an object whose class changes
local A = {} A.__index = A function A:v() return 1 end
local B = {} B.__index = B function B:v() return 2 end
local objs = {setmetatable({}, A), setmetatable({}, B)}
local function run5(n) local s = 0 for i = 1, n do s = s + objs[(i % 10 < 7) and 1 or 2]:v() end return s end
print(run5(100000))

end
local function _f(...)
local function nots(n)
  local c, flag = 0, false
  for i = 1, n do flag = not flag; if not flag then c = c + 1 end; if not nil then c = c + 1 end end
  return c
end
print(nots(100000))
local function pows(n) local s = 0 for i = 1, n do s = s + (i % 7) ^ 1.5 + 2 ^ (i % 5) end return s end
print(pows(100000))
local function cats(n)
  local last, len = "", 0
  for i = 1, n do last = "k" .. i .. ":" .. (i % 3); len = len + #last end
  return last, len
end
print(cats(50000))
print(pcall(function() local s = "" for i = 1, 100 do s = "a" .. (i == 90 and {} or i) end end))
-- upvalue stores: closed (counter shared by closures) and open on the frame
local count = 0
local function bump() count = count + 1 end
local function run(n) for i = 1, n do bump() end return count end
print(run(100000))
local function opened(n)
  local acc = 0
  local function add(x) acc = acc + x end
  for i = 1, n do add(i) end
  return acc
end
print(opened(100000))
local function strs(n)
  local total = 0
  local function emit(s) total = total + #s end
  for i = 1, n do emit("v" .. i) end
  return total
end
print(strs(50000))

end
local function _f(...)
local byte, unpack, sqrt = string.byte, table.unpack, math.sqrt
local function count(...) return select("#", ...) end
local function mres(n)
  local s = 0
  for i = 1, n do
    local a, b, c = string.byte("xyz", 1, 3)
    s = s + a + b + c + select("#", string.byte("abcd", 1, i % 4 + 1))
    local q = {byte("hello", 1, -1)}
    s = s + #q + count(byte("ab", 1, i % 2 + 1)) + count(sqrt(i))
    local t = {i, i + 1, i + 2}
    local x, y, z = unpack(t)
    s = s + x + y + z + count(unpack(t, 1, i % 3 + 1)) + count(string.find("hello world", "(o)(r)"))
  end
  return s
end
print(mres(5000))

end
local function _f(...)
local function g(x) return x * 2 end
local function two(x) return x, x + 1 end
local function f(a, b) return a + (b or 0) end
local function run(n)
  local s = 0
  for i = 1, n do
    s = s + f(g(i))            -- multret result passed on
    s = s + f(two(i))          -- two results as two args
    s = s + math.floor(i / 3)  -- builtin result
  end
  return s
end
print(run(100000))
local function tail(x) return g(x) end      -- return of a call's results
local function run2(n) local s = 0 for i = 1, n do s = s + tail(i) end return s end
print(run2(100000))
local function r3(x) return math.abs(x) end -- return of a builtin's results
local function run3(n) local s = 0 for i = 1, n do s = s + r3(-i) end return s end
print(run3(100000))
local function run4(n) local s = 0 for i = 1, n do s = s + select("#", two(i)) + math.max(two(i)) end return s end
print(run4(1000))

end
local function _f(...)
local t = {} for i = 1, 100 do t[i] = i * 3 end
local function sum(a, b, step) local s = 0 for i = a, b, step do local v = t[i] if v then s = s + v end end return s end
print(sum(1, 100, 1), sum(100, 1, -1), sum(1, 100, 7), sum(0.5, 99.5, 1), sum(1.5, 50, 0.5))
local function shifted(n, off) local s = 0 for i = 1, n do s = s + (t[i + off] or -1) end return s end
print(shifted(100, 0), shifted(100, 0.5), shifted(100, -50), shifted(100, 2^31), shifted(100, 2^31 - 60), shifted(100, -2^31))
local function big(n) local s = 0 for i = 2^31 - 5, 2^31 + 5 do s = s + (t[i] or 1) end for i = 2^53 - 6, 2^53 - 1 do s = s + (t[i] or 2) end return s end
print(big(1))
local function prod(n) local s = 0 for i = 1, n do for j = 1, 10 do s = s + (t[i * j] or 0) end end return s end
print(prod(20))
local function fl(n) local s = 0 for i = 1, n do s = s + (t[math.floor(i / 2) + 1] or 0) + (t[i // 3 + 1] or 0) + (t[math.ceil(i * 0.7)] or 0) end return s end
print(fl(150))
local function negz(n) local s = 0 local z = -0.0 for i = 1, n do s = s + (t[i + z] or 0) end return s end
print(negz(100))
local function outside(n, k) local s = 0 for i = 1, n do s = s + (t[k] or 5) k = k + 0.25 end return s end
print(outside(100, 1), outside(100, 2))
local function inf(n) local s = 0 local x = 2^1023 for i = 1, n do local ok, v = pcall(function() return t[x * 4] end) s = s + (v or 1) end return s end
print(inf(100))

end
local function _f(...)
local function fixed(n)
  local s = 0
  for i = 1, n do
    for j = 1, 4 do s = s + i * j end
  end
  return s
end
print(fixed(100000))
local function varying(n)
  local s = 0
  for i = 1, n do
    for j = 1, (i % 5) do s = s + j end   -- trip count 0..4 changes every iteration
  end
  return s
end
print(varying(100000))
local function down(n)
  local s = 0
  for i = 1, n do
    for j = 3, 1, -1 do s = s + j * i end
    local k = 0
    while k < 3 do k = k + 1; s = s - k end
  end
  return s
end
print(down(100000))
local function triangle(n)   -- n-body style pairs
  local b = {}
  for i = 1, 5 do b[i] = {x = i, v = 0} end
  for step = 1, n do
    for i = 1, 5 do
      local bi = b[i]
      for j = i + 1, 5 do
        local d = b[j].x - bi.x
        bi.v = bi.v + d * 0.001
        b[j].v = b[j].v - d * 0.001
      end
    end
    for i = 1, 5 do b[i].x = b[i].x + b[i].v end
  end
  return b[1].x, b[5].x
end
print(triangle(20000))
local function long(n)   -- inner loop too long to unroll
  local s = 0
  for i = 1, n do for j = 1, 200 do s = s + j end end
  return s
end
print(long(2000))

end
local function _f(...)
-- pairs over hash parts in traces (keys of each type, order, changes)
local t = {}
for i = 1, 200 do t["k" .. i] = i end
for i = 1, 50 do t[i] = -i end
t[true] = 1000 t[2.5] = 2000 t[-7] = 3000
local function walk(tab)
  local n, s, h = 0, 0, 0
  for k, v in pairs(tab) do
    n = n + 1
    s = s + v
    local kk = type(k) == "string" and #k or (type(k) == "number" and k or 7)
    h = (h * 31 + kk * 3 + v) % 1000003
  end
  return n, s, h
end
for r = 1, 30 do walk(t) end
print(walk(t))
-- values cleared while iterating (allowed), the iteration goes on
local function clear(n)
  local u = {}
  for i = 1, n do u["x" .. i] = i end
  local c = 0
  for k, v in pairs(u) do
    if v % 3 == 0 then u[k] = nil end
    c = c + v
  end
  local left = 0
  for _ in pairs(u) do left = left + 1 end
  return c, left
end
for r = 1, 20 do clear(100) end
print(clear(300))
-- nested, early exit, only a hash part, an empty one
local m = { a = { x = 1, y = 2 }, b = { x = 3 }, c = {} }
local function nested(n)
  local s = 0
  for r = 1, n do
    for _, inner in pairs(m) do
      for k2, v2 in pairs(inner) do s = s + v2 + #k2 end
    end
    for k, v in pairs(t) do if v == 3000 then s = s + 1 break end end
  end
  return s
end
print(nested(300))
-- three loop variables, values of changing types
local mixed = { p = 1, q = "two", r = true, s = 4.5 }
local function types(n)
  local cnt = {}
  for r = 1, n do
    for k, v, extra in pairs(mixed) do
      local ty = type(v)
      cnt[ty] = (cnt[ty] or 0) + 1
      if extra ~= nil then cnt.bad = true end
    end
    if r == n // 2 then mixed.q = 2 end
  end
  return cnt.number, cnt.string, cnt.boolean, cnt.bad
end
print(types(400))

end
local function _f(...)
-- math.random() inline in traces: same sequence as the library function
math.randomseed(7)
local s, mn, mx = 0, 1, 0
for i = 1, 30000 do
  local r = math.random()
  s = s + r
  if r < mn then mn = r end
  if r > mx then mx = r end
  if i % 5000 == 0 then print(i, string.format("%.17g", r)) end
end
print(string.format("%.17g %.17g %.17g", s, mn, mx))
-- mixed with the library's other forms (they share the state)
local acc = 0
for i = 1, 3000 do
  acc = acc + math.random() + math.random(10) + math.random(3, 5)
end
print(string.format("%.17g", acc))
-- assert: its value, its message, a failing one after the loop got hot
local function f(t, n)
  local c = 0
  for i = 1, n do
    local v = assert(t[(i % 3) + 1], "missing")
    assert(i > 0)
    c = c + v
    if i == n - 5 and t.fail then assert(t.fail == 1, "boom " .. i) end
  end
  return c
end
print(f({1, 2, 3}, 1000))
print(pcall(f, {1, 2, 3, fail = 2}, 1000))
print(pcall(f, {1, false, 3}, 1000))
print(pcall(f, {1, nil, 3}, 1000))
print(pcall(function() for i = 1, 1000 do assert(i < 900, "stop") end end))
print(pcall(function() local x = true for i = 1, 1000 do if i == 950 then x = false end assert(x) end end))
-- branchless selects: NaN and signed zeros on both sides
local vals = {1, -1, 0, -0.0, 0/0, 1e300, -1e300, 2.5, 7, 3}
local function g(n)
  local a, b, c, d, e = 0, 0, 0, 0, 0
  for i = 1, n do
    local x, y = vals[i % #vals + 1], vals[(i * 3) % #vals + 1]
    local p = x if y < x then p = y end a = a + (p == p and p or 0.5)
    local q = x if not (x < y) then q = y end b = b + (q == q and q or 0.25)
    local r = x if x <= y then r = -y end c = c + (r == r and r or 1)
    local s = y if x == y then s = 1 / x end d = d + (s == s and (s > 0 and 1 or s < 0 and -1 or 0) or 2)
    local t = y if x ~= y then t = x end e = e + (t == t and t or 3)
  end
  return a, b, c, d, e
end
print(g(5000))
-- heapsort: a loop whose recorded iteration may be its last
local function heapsort(n, ra)
  local j, i, rra
  local l = math.floor(n / 2) + 1
  local ir = n
  while 1 do
    if l > 1 then l = l - 1 rra = ra[l]
    else
      rra = ra[ir] ra[ir] = ra[1] ir = ir - 1
      if ir == 1 then ra[1] = rra return end
    end
    i = l j = l * 2
    while j <= ir do
      if (j < ir) and (ra[j] < ra[j + 1]) then j = j + 1 end
      if rra < ra[j] then ra[i] = ra[j] i = j j = j + i else j = ir + 1 end
    end
    ra[i] = rra
  end
end
for k = 1, 4 do
  local a = {}
  for i = 1, 3000 do a[i] = math.random() end
  heapsort(3000, a)
  local ok = true
  for i = 1, 2999 do if a[i] > a[i + 1] then ok = false end end
  print(k, ok, string.format("%.17g %.17g", a[1], a[3000]))
end

end
local function _f(...)
-- function traces: recursion run by traces (calls push frames, returns
-- pop into the caller's continuation)
local function BottomUpTree(item, depth)
  if depth > 0 then
    local i = item + item
    depth = depth - 1
    local left, right = BottomUpTree(i - 1, depth), BottomUpTree(i, depth)
    return { item, left, right }
  else
    return { item }
  end
end
local function ItemCheck(tree)
  if tree[2] then
    return tree[1] + ItemCheck(tree[2]) - ItemCheck(tree[3])
  else
    return tree[1]
  end
end
local total = 0
for d = 1, 12 do
  for k = 1, 30 do total = total + ItemCheck(BottomUpTree(k, d)) end
end
print(total)
-- types changing inside the recursion
local function sum(t, i)
  if i > #t then return 0 end
  local v = t[i]
  if type(v) == "string" then v = #v end
  return v + sum(t, i + 1)
end
local mixed = {}
for i = 1, 300 do mixed[i] = (i % 7 == 0) and ("x"):rep(i % 5) or i * 0.5 end
for r = 1, 50 do total = total + sum(mixed, 1) end
print(total)
-- the function variable reassigned during the recursion
local f
local calls = 0
local function g(n) calls = calls + 1 if n <= 0 then return 0 end return 1 + f(n - 1) end
local function h(n) calls = calls + 1 if n <= 0 then return 100 end if n == 50 then f = g end return 2 + f(n - 1) end
for r = 1, 40 do f = h local x = h(200) total = total + x end
print(total, calls)
-- deep: the stack and CallInfo array grow while traced
local function deep(n) if n == 0 then return 0 end return deep(n - 1) + 1 end
for r = 1, 5 do total = total + deep(2000 * r) end
print(total)
print(pcall(deep, 1e6))
-- errors thrown from inside, caught outside; then it runs on
local function boom(n, at) if n == at then error("at " .. n) end if n == 0 then return 0 end return boom(n - 1, at) + 1 end
for r = 1, 60 do local ok, e = pcall(boom, 100, r % 3 == 0 and 50 or -1) if not ok then total = total + 1 else total = total + e end end
print(total)
-- yields from inside the recursion
local function walk(n) if n == 0 then coroutine.yield(1) return 1 end return walk(n - 1) + walk(n - 1) end
for r = 1, 20 do
  local co = coroutine.wrap(function() return walk(6) end)
  local leaves, res = 0, nil
  while true do local v = co() if v == 1 and leaves < 64 then leaves = leaves + 1 else res = v break end end
  total = total + leaves + res
end
print(total)
-- mutual recursion and several results
local even, odd
function even(n) if n == 0 then return true, 0 end local b, c = odd(n - 1) return b, c + 1 end
function odd(n) if n == 0 then return false, 0 end local b, c = even(n - 1) return b, c + 1 end
for r = 1, 100 do local b, c = even(r) total = total + c + (b and 1 or 0) end
print(total)
local function fib(n) if n < 2 then return n end return fib(n - 1) + fib(n - 2) end
print(fib(24))
-- fewer arguments than parameters, upvalues of the recursion
local acc = 0
local function count(n, step) step = step or 1 acc = acc + step if n <= 0 then return acc end return count(n - 1) end
for r = 1, 50 do total = total + count(100, 2) end
print(total, acc)

end
local function _f(...)
-- side traces running their loop's body again with the loop-carried values
-- handed over in registers (or spill slots)
local function a(n)
  local x, y, t, s = 0, 1.5, {}, "s"
  local i = 1
  while i <= n do
    if i % 3 == 0 then x = x + i elseif i % 5 == 0 then x = 7 y = y * 0.5 else y = y + 1 end
    if i % 7 == 0 then t = { i } s = "q" .. (i % 4) end
    i = i + 1
  end
  return x, y, t[1], s
end
print(a(5000))
-- a carried value changing type on a side path (no register hand-off)
local function b(n)
  local v, c = 0, 0
  for i = 1, n do
    if i % 11 == 0 then v = "str" elseif i % 13 == 0 then v = 3 else
      if type(v) == "number" then v = v + 1 else v = 1 end
    end
    c = c + (type(v) == "string" and 1 or 0)
  end
  return v, c
end
print(b(10000))
-- many carried values (some spilled)
local function c(n)
  local a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14 = 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14
  for i = 1, n do
    if i % 2 == 0 then a1, a2, a3 = a2 + 1, a3 * 0.5, a1 - 1 else a4, a5 = a5 + a1, a4 - a2 end
    if i % 9 == 0 then a6, a7, a8, a9 = a7, a8, a9, a6 + 1 end
    if i % 17 == 0 then a10, a11, a12, a13, a14 = a14, a10 + 1, a11, a12 * 1.0001, a13 end
    a1 = a1 % 1000 a5 = a5 % 977 a4 = a4 % 991
  end
  return a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14
end
print(c(20000))
-- fannkuch's swap loop: side traces through an inner repeat loop
local function flips(perm)
  local q, n = {}, #perm
  for i = 1, n do q[i] = perm[i] end
  local q1, f = q[1], 0
  while q1 ~= 1 do
    q[q1] = q1
    if q1 >= 4 then
      local i, j = 2, q1 - 1
      repeat q[i], q[j] = q[j], q[i]; i = i + 1; j = j - 1 until i >= j
    end
    local qq = q[q1]
    q1 = qq
    f = f + 1
    if f > 100 then break end
  end
  return f
end
local tot = 0
for r = 1, 3000 do
  local p = { 1, 2, 3, 4, 5, 6, 7, 8, 9 }
  for k = 9, 2, -1 do local j = (r * 7 + k * 13) % k + 1 p[k], p[j] = p[j], p[k] end
  tot = tot + flips(p)
end
print(tot)

end
local function _f(...)
local function classify(x)
  if x % 3 == 0 then return x * 2 elseif x % 3 == 1 then return -x end
  return 1
end
local function run(n)
  local s = 0
  for i = 1, n do s = s + classify(i) end
  return s
end
for k = 1, 3 do print(run(100000)) end
local function find(t, v)
  for i = 1, #t do if t[i] == v then return i end end
  return nil
end
local arr = {} for i = 1, 200 do arr[i] = i * 3 end
local function many(n) local s = 0 for i = 1, n do s = s + (find(arr, (i % 50) * 3) or 0) end return s end
print(many(20000))

end
local function _f(...)
local function f(t, n)
  local a, b, c = 0, 0, 0
  for i = 1, n do
    local v = t[(i % #t) + 1]
    if v > 50 then a = a + v elseif v > 20 then b = b + 1 else c = c - v end
  end
  return a, b, c
end
local t = {}
for i = 1, 97 do t[i] = (i * 37) % 100 end
for k = 1, 5 do print(f(t, 100000)) end
local function g(n)
  local x, s = 1, 0
  while x < n do
    if x % 3 == 0 then s = s + x else s = s - 1 end
    x = x + 1
  end
  return s
end
print(g(100000), g(1000))

end
local function _f(...)
local P = {} P.__index = P
local function new(x, y) return setmetatable({x = x, y = y}, P) end
function P.len2(p) return p.x * p.x + p.y * p.y end
local function run(n)
  local s, keep = 0, {}
  for i = 1, n do
    local p = new(i, i + 1)
    local q = new(p.x * 2, p.y)
    q.y = q.y + 0.5
    if i % 97 == 0 then
      keep[#keep + 1] = q
      if getmetatable(q) == P then s = s + 1 end
      s = s + p.x
    end
    s = s + q:len2() + p.x
  end
  return s, #keep, keep[3].x, keep[3].y, getmetatable(keep[3]) == P
end
print(run(3000))
local function inner(i)
  local t = new(i, -i)
  if t.x % 50 == 0 then return t end
  return t.x + t.y
end
local function viainline(n)
  local s, got = 0, 0
  for i = 1, n do
    local r = inner(i)
    if type(r) == "table" then got = got + r.x + r.y + (getmetatable(r) == P and 1000 or 0) else s = s + r end
  end
  return s, got
end
print(viainline(3000))
local function consts(n)
  local s = 0
  for i = 1, n do
    local c = {a = 1, b = 2}
    c.a = c.a + i
    s = s + c.a + c.b
    if i == n - 7 then s = s + #tostring(next(c) ~= nil) end
  end
  return s
end
print(consts(2000))
local function empties(n) local s = 0 for i = 1, n do local e = {} if i % 300 == 0 then e[1] = i s = s + #e end s = s + i end return s end
print(empties(2000))
local function exits(n)
  local s = 0
  for i = 1, n do
    local v = {x = i, y = i * 2}
    local w = {x = v.y, y = v.x}
    if w.x > 3000 then s = s + w.y - v.x end
    s = s + w.x
    if i % 13 == 0 then local saved = w s = s + saved.y * 2 end
  end
  return s
end
print(exits(4000))
LUAEOF=1

end
local function _f(...)
local V = {} V.__index = V
local function v2(x, y) return setmetatable({x = x, y = y}, V) end
V.__add = function(a, b) return v2(a.x + b.x, a.y + b.y) end
V.__mul = function(a, k) return v2(a.x * k, a.y * k) end
local function walk(n, stop)
  local start = v2(1, 2)
  local p = start
  local vel = v2(0.5, -0.25)
  for i = 1, n do
    p = p + vel * 1.0
    if i == stop then break end
  end
  return p.x, p.y, p == start, getmetatable(p) == V
end
print(walk(1000, -1))
print(walk(1000, 1))
print(walk(1000, 2))
print(walk(1000, 600))
local function ident(n)
  local s = 0
  for r = 1, n do
    local c = v2(r, r)
    local z = c
    local k = 0
    repeat
      z = z * 0.5 + c
      k = k + 1
      if k == 1 and r % 7 == 0 then s = s + (rawequal(z, c) and 1000 or 1) end
    until z.x > 3 * r or k > 20
    s = s + k + (rawequal(z, c) and 100000 or 0)
  end
  return s
end
print(ident(300))
local function firstexit(n)
  local s = 0
  for r = 1, n do
    local c = v2(r, -r)
    local z = c
    for k = 1, 10 do
      if r % 11 == 0 and k == 1 then s = s + (z == c and 7 or 3) + z.x end
      z = z + v2(1, 1)
    end
    s = s + z.x - z.y
  end
  return s
end
print(firstexit(500))
local W = {} W.__index = W
local function mt(n)
  local p = v2(0, 0)
  for i = 1, n do
    p = v2(p.x + 1, p.y)
    if i == n // 2 then setmetatable(p, W) end
  end
  return p.x, getmetatable(p) == W
end
print(mt(1000))
local function kept(n)
  local all = {}
  local p = v2(0, 0)
  for i = 1, n do
    p = v2(p.x + 1, p.y + 2)
    if i % 100 == 0 then all[#all + 1] = p end
  end
  return #all, all[3].x, all[3].y, getmetatable(all[3]) == V
end
print(kept(1000))

end
local function _f(...)
-- stores into tables in loops: addresses hoisted, values carried in registers
local function a(n) local t = {0, 0, 0} for i = 1, n do t[2] = t[2] + i t[3] = t[3] - 1 end return t[1], t[2], t[3] end
print(a(30000))
local function b(n) local t = {x = 0, y = 1.5} for i = 1, n do t.x = t.x + i t.y = t.y * 1.0001 end return t.x, t.y end
print(b(30000))
-- storage moves mid-loop (new keys, growth)
local function c(n) local t = {0} local s = 0 for i = 1, n do t[1] = t[1] + 1 if i % 1000 == 0 then t[#t + 1] = i t["k" .. i] = i end s = s + t[1] end return s, #t end
print(c(30000))
local function d(n) local t = {1, 2} for i = 1, n do t[1] = t[2] + i t[2] = t[1] - i if i == 20000 then table.insert(t, 1, 0) end end return t[1], t[2], t[3] end
print(d(30000))
-- two tables that may be the same one
local function e(n, p, q) for i = 1, n do p[1] = p[1] + 1 q[1] = q[1] * 2 % 1000 end return p[1], q[1] end
local s = {1} print(e(30000, s, s)) print(e(30000, {1}, {1}))
-- side traces reading values their parent holds in registers
local function f(n) local x, y, z = 0, 1.5, "a" local t = {0} for i = 1, n do x = x + i y = y + 0.25 if i % 3 == 0 then t[1] = t[1] + x z = (i % 2 == 0) and "e" or "o" elseif i % 5 == 0 then t[1] = t[1] - y end end return x, y, z, t[1] end
print(f(30000))
local function g(n) local acc, tab = 0, {1, 2, 3} for i = 1, n do local k = i % 3 + 1 if tab[k] > 1 then acc = acc + tab[k] tab[k] = tab[k] - 1 else tab[k] = tab[k] + 5 acc = acc - 1 end end return acc, tab[1], tab[2], tab[3] end
print(g(30000))

end
local function _f(...)
-- s:byte(i) inline, s:sub(i, j) direct (with a per-site cache)
local strs = { "hello world", "", "x", "abcdefghijklmnopqrstuvwxyz", "\0\1\255z" }
local idx = { 1, 2, -1, -3, 0, 5, 30, -40, 2.7, -2.2, 1e10, -1e10 }
local function bytes(n)
  local s, nils = 0, 0
  for r = 1, n do
    local str = strs[(r % #strs) + 1]
    local i = idx[(r % #idx) + 1]
    local b = str:byte(i)
    if b then s = s + b else nils = nils + 1 end
    s = s + (str:byte() or 0) + (string.byte(str, 2) or 0)
  end
  return s, nils
end
print(bytes(6000))
local function subs(n)
  local len, last, h = 0, "", 0
  for r = 1, n do
    local str = strs[(r % #strs) + 1]
    local i = idx[(r % #idx) + 1]
    local j = idx[((r * 7) % #idx) + 1]
    local a = str:sub(i, j)
    local b = str:sub(i)
    local c = string.sub(str, 2, -2)
    len = len + #a + #b + #c
    last = a .. "|" .. b .. "|" .. c
    if r % 1000 == 0 then collectgarbage() end
    for k = 1, #a do h = (h * 31 + a:byte(k)) % 1000003 end
  end
  return len, last, h
end
print(subs(6000))
-- substrings kept and compared after collections
local keep = {}
local function k(n)
  for r = 1, n do
    local s = ("item" .. (r % 37)):sub(2, -1)
    if r % 50 == 0 then keep[#keep + 1] = s collectgarbage() end
  end
  local same = 0
  for i = 2, #keep do if keep[i] == ("item" .. ((i * 50) % 37)):sub(2) then same = same + 1 end end
  return #keep, same
end
print(k(5000))

end
local function _f(...)
-- %.Nf formatting (exact integer path), upper / lower / reverse in traces
local vals = { 0, -0.0, 0.5, 1.5, 2.5, 0.125, 2.675, 1.005, -3.14159, 1e15, 2^53, 2^63, 1e-7, 5e-324, 123.456 }
local function f(n)
  local h, last = 0, ""
  for i = 1, n do
    local v = vals[(i % #vals) + 1] * ((i % 3) + 1)
    local s = string.format("%.2f %.0f %.5f %f %8.3f %-6.1f %+.2f %.9f", v, v, v, v, v, v, v, v)
    for k = 1, #s, 3 do h = (h * 31 + s:byte(k)) % 1000003 end
    last = s
  end
  return h, last
end
print(f(3000))
local words = { "Hello", "WORLD", "MiXeD cAsE 123", "", "\0a\0B", ("Ab"):rep(200) }
local function g(n)
  local h = 0
  for i = 1, n do
    local w = words[(i % #words) + 1]
    local u, l, r = w:upper(), string.lower(w), w:reverse()
    h = (h + #u * 7 + #l * 3 + #r) % 1000003
    if u:byte(1) then h = (h + u:byte(1) + (l:byte(-1) or 0) + (r:byte(1) or 0)) % 1000003 end
    if i % 700 == 0 then collectgarbage() end
  end
  return h, ("abc"):upper(), ("ABC"):lower(), ("abc"):reverse(), words[3]:upper(), words[6]:upper():sub(1, 4)
end
print(g(5000))

end
local function _f(...)
-- table reads with a string key known only at run time (inline lookup)
local keys = {}
for i = 1, 300 do keys[i] = "k" .. i end
local t = {}
for i = 1, 300, 2 do t[keys[i]] = i end
local function sum(tab, n)
  local s, miss = 0, 0
  for i = 1, n do
    local v = tab[keys[(i % 300) + 1]]
    if v then s = s + v else miss = miss + 1 end
  end
  return s, miss
end
print(sum(t, 30000))
-- the table grows and rehashes while read
local function grow(n)
  local g, s = {}, 0
  for i = 1, n do
    local k = keys[(i % 300) + 1]
    g[k] = (g[k] or 0) + 1
    s = s + g[k]
  end
  return s
end
print(grow(20000))
-- many keys in few buckets (long chains), keys that are numbers too
local mixed = { [1] = "one", [2.5] = "two and a half", x = "ex", [true] = "yes" }
for i = 1, 100 do mixed["s" .. i] = i end
local function m(n)
  local c = 0
  for i = 1, n do
    local k = (i % 3 == 0) and ("s" .. (i % 100 + 1)) or (i % 3 == 1 and "x" or "nope")
    local v = mixed[k]
    if type(v) == "number" then c = c + v elseif v then c = c + 1000 end
  end
  return c
end
print(m(9000))
-- a metatable's __index for the missing ones
local base = { a = 1, b = 2 }
local obj = setmetatable({ c = 3 }, { __index = base })
local names = { "a", "b", "c", "d" }
local function idx(n)
  local s = 0
  for i = 1, n do local v = obj[names[(i % 4) + 1]] s = s + (v or 10) end
  return s
end
print(idx(8000))
-- empty table, single-node table
local e1, e2 = {}, { only = 5 }
local function em(n) local s = 0 for i = 1, n do s = s + (e1[keys[(i % 300) + 1]] or 1) + (e2[i % 2 == 0 and "only" or "other"] or 2) end return s end
print(em(6000))

end
local function _f(...)
local function append(n)
  local t = {}
  for i = 1, n do t[#t + 1] = i * 2 end
  return #t, t[n]
end
print(append(100000))
local function ins(n)
  local t = {}
  for i = 1, n do table.insert(t, i) end
  local s = 0
  for i = 1, #t do s = s + t[i] end
  return s
end
print(ins(100000))
local function lists(n)
  local s = 0
  for i = 1, n do local t = {i, i + 1, i + 2}; s = s + t[1] + t[3] end
  return s
end
print(lists(100000))
local function keys(n)
  local t, s = {}, 0
  for i = 1, n do
    t[i + 0.5] = i
    t["k" .. (i % 10)] = i
    s = s + (t[i + 0.5] or 0) + (t.missing or 0) + (t.k3 or 0)
  end
  return s
end
print(keys(20000))
local function holes(n)
  local t = {}
  for i = 1, n do t[i] = i end
  for i = 1, n, 2 do t[i] = nil end
  local c = 0
  for i = 1, n do if t[i] then c = c + 1 end end
  return c
end
print(holes(10000))
local function bad(n)
  local t = {}
  for i = 1, n do t[i] = i; if i == n - 3 then t[nil] = 1 end end
end
print(pcall(bad, 1000))
local function nan(n)
  local t = {}
  for i = 1, n do t[i] = i; if i == n - 3 then t[0/0] = 1 end end
end
print(pcall(nan, 1000))

end
local function _f(...)
-- tostring of numbers in traces (direct formatting, a per-site cache that
-- must not outlive the strings it holds)
local vals = { 0, -0.0, 1, -1, 0.5, 1e300, -1e-300, 1 / 0, -1 / 0, 123456789012, 2 ^ 53, 3.14159 }
local function a(n)
  local len, last = 0, ""
  for i = 1, n do
    local s = tostring(vals[(i % #vals) + 1])
    len = len + #s
    last = s
  end
  return len, last
end
print(a(5000))
-- collections while the cache is warm: the strings it hands out are live
local function b(n)
  local t, s = {}, 0
  for i = 1, n do
    local k = tostring((i % 300) + 0.25)
    if i % 997 == 0 then collectgarbage() end
    if i % 3 == 0 then t[#t + 1] = k end
    s = s + #k
  end
  local c = 0
  for _, v in ipairs(t) do if tonumber(v) then c = c + 1 end end
  return s, c, #t, t[#t]
end
print(b(30000))
-- strings that became garbage, then the same numbers again
local function c(n)
  local s = 0
  for r = 1, 5 do
    for i = 1, n do s = s + #tostring(i * 1.5) end
    collectgarbage()
    collectgarbage()
  end
  return s
end
print(c(2000))
-- results used as table keys and compared
local seen, dup = {}, 0
for i = 1, 4000 do
  local k = tostring(i % 50)
  if seen[k] then dup = dup + 1 else seen[k] = true end
end
print(dup, tostring(0 / 0) == tostring(0 / 0))

end
local function _f(...)
local function run(n)
  local x = 0
  local function get() return x end
  local s = 0
  for i = 1, n do x = x + 1; s = s + get() end
  return s
end
for k = 1, 4 do print(run(1000)) end

end
local function _f(...)
local function mk() local c = 0 return function(n) for i = 1, n do c = c + i end return c end end
local f = mk() print(f(3000), f(5000))
-- upvalue changes type mid-loop
local function mk2() local c = 0 return function(n) for i = 1, n do c = c + 1 if i == 2500 then c = tostring(c) .. "" c = tonumber(c) end end return c end end
print(mk2()(4000))
-- closures created in the loop (upvalues close every iteration)
local fs = {} local acc = 0
for i = 1, 3000 do local v = i acc = acc + v local g = function() v = v + 1 return v end fs[i % 7 + 1] = g acc = acc + g() end
print(acc, fs[1](), fs[3]())
-- open upvalue on a live slot, written in the loop and read by a callee
local function outer(n) local x = 0 local function rd() return x end local s = 0 for i = 1, n do x = x + 2 s = s + rd() end return s, x end
print(outer(4000))
-- upvalue holding a table / string (gc stores)
local function mk3() local t = {} return function(n) for i = 1, n do t = {i} end return t[1] end end
print(mk3()(3000))
local function mk4() local s = "" return function(n) for i = 1, n do s = (i % 10 == 0) and "a" or "b" end return s end end
print(mk4()(3001))
-- two closures sharing one upvalue, one in a coroutine
local function pair() local c = 0 return function(n) for i = 1, n do c = c + 1 end return c end, function() return c end end
local inc, get = pair()
local co = coroutine.wrap(function() for k = 1, 3 do inc(2000) coroutine.yield(get()) end end)
print(co(), co(), co(), get())

end
local function _f(...)
local function sum(...)
  local s = 0
  for i = 1, select("#", ...) do s = s + select(i, ...) end
  return s
end
local function first(a, ...) local b, c = ... return a + (b or 0) + (c or 0) end
local function count(...) return select("#", ...) end
local function pack(...) local t = {...} return #t end
local function fwd(...) return first(...) end
local function two(x, y, ...) return x * 2 + y + count(...) end
local function run(n)
  local s = 0
  for i = 1, n do
    s = s + first(i) + first(i, 1) + first(i, 1, 2) + first(i, 1, 2, 3)
    s = s + count() + count(i) + count(i, nil, i) + pack(i, i, i)
    s = s + fwd(i, 2, 3) + two(i, 1) + two(i, 1, 5, 6, 7)
    s = s + sum(i, 1, 2) + select(2, i, 10, 20) + select("#", i, i)
  end
  return s
end
print(run(3000))
-- the loop in the vararg function itself
print(sum(table.unpack((function() local t = {} for i = 1, 300 do t[i] = i end return t end)())))
local function avg(...) local n = select("#", ...) local s = 0 for i = 1, n do local v = select(i, ...) if type(v) == "number" then s = s + v end end return s / n end
local acc = 0
for k = 1, 200 do acc = acc + avg(k, 2, 3, "x", 5) + avg(1, 2) end
print(acc)
local function va_loop(...) local s = 0 for i = 1, 2000 do local a, b = ... s = s + (a or 1) * i + (b or 0) end return s end
print(va_loop(3, 4), va_loop(5), va_loop())
local function strs(n) local s = 0 for i = 1, n do s = s + #string.format("%d %d", i, i) + count(string.byte("abc", 1, 3)) end return s end
print(strs(2000))
local function bad(n) local s = 0 for i = 1, n do local ok = pcall(first, i, "x") if not ok then s = s + 1 end s = s + (i % 7 == 0 and first(i, "1") or 0) end return s end
print(pcall(bad, 100))

end
local function _f(...)
local V = vector.create
local function fmt(v) return string.format("%.4f %.4f %.4f", v.x, v.y, v.z) end
local function integrate(n)
  local p, vel = V(0, 0, 0), V(1, 2, 3)
  local g = V(0, -9.8, 0)
  for i = 1, n do
    vel = vel + g * 0.001
    p = p + vel * 0.001
    if p.Y < -10 then p = p - V(0, p.y, 0) end
  end
  return p, vel
end
local p, vel = integrate(20000)
print(fmt(p), fmt(vel))
local function ops(n)
  local acc = V(0, 0, 0)
  local s = 0
  for i = 1, n do
    local a = V(i, i * 0.5, -i)
    local b = V(1, 2, 4)
    acc = acc + a / b - (2 * a) // 3 + (-b) * (1 / i) + 2 / b
    s = s + a.x * b.z - a.Z
    if a == V(i, i * 0.5, -i) then s = s + 1 end
    if a ~= b then s = s + 1 end
  end
  return acc, s
end
local acc, s = ops(5000)
print(fmt(acc), s)
local function lib(n)
  local s = 0
  local k = vector.create(1, 1, 1)
  for i = 1, n do
    local a = V(i % 7, i % 5, i % 3)
    s = s + vector.magnitude(a) + vector.dot(a, k)
    local c = vector.cross(a, k)
    s = s + c.x + vector.normalize(k).y
    local fl = vector.floor(a * 0.7)
    s = s + fl.x + fl.y + fl.z
  end
  return s
end
print(string.format("%.6f", lib(5000)))
local function store(n)
  local t = {}
  for i = 1, n do t[i] = V(i, -i, i * 2) end
  local sum = V(0, 0, 0)
  for i = 1, n do sum = sum + t[i] end
  local o = {pos = V(1, 2, 3)}
  for i = 1, n do o.pos = o.pos * 1.0001 end
  return sum, o.pos
end
local sum, pos = store(3000)
print(fmt(sum), fmt(pos))
local function many(n)
  local a, b, c, d, e = V(1,0,0), V(0,1,0), V(0,0,1), V(1,1,1), V(2,2,2)
  local f, g, h = V(3,1,2), V(0.5,0.5,0.5), V(-1,-2,-3)
  for i = 1, n do
    a, b, c, d, e, f, g, h = b + c * 0.5, c - a, d + e, e * 0.25, f + g, g + h, h * 0.9, a + b
  end
  return fmt(a) .. " " .. fmt(h)
end
print(many(1000))
local function bad(n) local v = V(1, 2, 3) local ok, err = pcall(function() return v + 1 end) return tostring(ok) end
print(bad(1))

end
local function _f(...)
local co = coroutine.wrap(function()
  local s = 0
  for i = 1, 3000 do
    local ok, v = pcall(function() if i % 7 == 0 then return coroutine.yield(i) end return i end)
    s = s + v
  end
  return "sum " .. s
end)
local acc = 0
for k = 1, 500 do local r = co(k) if type(r) == "number" then acc = acc + r else print(r) break end end
print(acc)

end
local function _f(...)
-- One register changes number -> string -> table -> nil inside a hot loop.
-- The first iterations specialize the loop; later iterations must leave the
-- trace through side exits without losing the accumulated state.
local function churn(n)
  local total = 0
  for i = 1, n do
    local x = i * 2
    if i % 3 == 0 then x = "s" .. i end
    if i % 5 == 0 then x = {i, i + 1} end
    if i % 7 == 0 then x = nil end
    if type(x) == "number" then
      total += x
    elseif type(x) == "string" then
      total += #x
    elseif type(x) == "table" then
      total += x[1] + x[2]
    else
      total -= 1
    end
  end
  return total
end
for _ = 1, 4 do churn(80) end
print(churn(30))

-- An arithmetic site specializes for numbers, then a guarded type change
-- makes it fail inside pcall on every fourth iteration.
local function guarded(n)
  local acc = 0
  for i = 1, n do
    local x = i
    if i % 4 == 0 then x = "bad" end
    local ok = pcall(function() return x + 1 end)
    acc += ok and 1 or 0
  end
  return acc
end
for _ = 1, 4 do guarded(40) end
print(guarded(20))

end
