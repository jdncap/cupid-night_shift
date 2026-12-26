

local cupid = require("cupid")
local g = {
w = 800,
h = 600,
ts = 32,
mw = 30,
mh = 22,
map = {},
p = {},
rings = {},
bits = {},
camX = 0,
camY = 0,
shk = 0,
shkM = 0,
floor = 1,
exit = { tx = 2, ty = 2 },
msg = "",
msgT = 0,
msgCol = { 0.42, 0.94, 0.78 }
}
local fn = {}
function fn.hit(a, b)
return a.x < b.x + b.w and a.x + a.w > b.x and a.y < b.y + b.h and a.y + a.h > b.y
end
function fn.tile(tx, ty)
if tx < 1 or tx > g.mw or ty < 1 or ty > g.mh then return 1 end
return g.map[ty][tx]
end
function fn.setTile(tx, ty, v)
if tx >= 1 and tx <= g.mw and ty >= 1 and ty <= g.mh then
g.map[ty][tx] = v
  end
end


function fn.solid(tx, ty)
local t = fn.tile(tx, ty)
return t == 1 or t == 2
end
function fn.addShk(t, m)
if t > g.shk then g.shk = t end
if m > g.shkM then g.shkM = m end
end
function fn.say(txt, col)
g.msg = txt
g.msgT = 1.9
g.msgCol = col or { 0.42, 0.94, 0.78 }
end
function fn.addBits(x, y, col, n, spd)
for _ = 1, n do
local a = love.math.random() * math.pi * 2
local s = (spd or 90) * (0.4 + love.math.random() * 0.8)
local sz = love.math.random(2, 5)
g.bits[#g.bits + 1] = {
x = x - sz * 0.5,
y = y - sz * 0.5,
w = sz,
h = sz,
vx = math.cos(a) * s,
vy = math.sin(a) * s,
life = 0.22 + love.math.random() * 0.24,
max = 0.46,
col = col
    }
  end
end


function fn.addRing(x, y, rad, col, kind)
g.rings[#g.rings + 1] = {
x = x,
y = y,
r = 6,
maxR = rad,
spd = rad * 2.5,
life = 0.42,
max = 0.42,
col = col or { 0.95, 0.82, 0.34 },
kind = kind or "step"
  }
end
function fn.moveEnt(e, dx, dy)
local ts = g.ts
if dx ~= 0 then
e.x = e.x + dx
local y1 = math.floor(e.y / ts) + 1
local y2 = math.floor((e.y + e.h - 0.01) / ts) + 1
if dx > 0 then
local tx = math.floor((e.x + e.w - 0.01) / ts) + 1
for ty = y1, y2 do
if fn.solid(tx, ty) then
e.x = (tx - 1) * ts - e.w
break
        end
      end
    else
local tx = math.floor(e.x / ts) + 1
for ty = y1, y2 do
if fn.solid(tx, ty) then
e.x = tx * ts
break
        end
      end
    end
  end

  
if dy ~= 0 then
e.y = e.y + dy
local x1 = math.floor(e.x / ts) + 1
local x2 = math.floor((e.x + e.w - 0.01) / ts) + 1
if dy > 0 then
local ty = math.floor((e.y + e.h - 0.01) / ts) + 1
for tx = x1, x2 do
if fn.solid(tx, ty) then
e.y = (ty - 1) * ts - e.h
break
        end
      end
    else
local ty = math.floor(e.y / ts) + 1
for tx = x1, x2 do
if fn.solid(tx, ty) then
e.y = ty * ts
break
        end
      end
    end
  end
end


function fn.buildFloor()
g.map = {}
for ty = 1, g.mh do
g.map[ty] = {}
for tx = 1, g.mw do
if tx == 1 or tx == g.mw or ty == 1 or ty == g.mh then
g.map[ty][tx] = 1
      else
g.map[ty][tx] = 0
      end
    end
  end

  
for ty = 2, 11 do fn.setTile(10, ty, 1) end
fn.setTile(10, 6, 0)
fn.setTile(10, 7, 0)
for tx = 2, 10 do fn.setTile(tx, 11, 1) end
fn.setTile(5, 11, 0)
fn.setTile(6, 11, 0)
for ty = 11, g.mh - 1 do fn.setTile(19, ty, 1) end
fn.setTile(19, 15, 0)
fn.setTile(19, 16, 0)
for tx = 19, g.mw - 1 do fn.setTile(tx, 10, 1) end
fn.setTile(24, 10, 0)
fn.setTile(25, 10, 0)
for tx = 13, 16 do fn.setTile(tx, 5, 2) end
for tx = 13, 16 do fn.setTile(tx, 16, 2) end
fn.setTile(5, 5, 2)
fn.setTile(6, 5, 2)
fn.setTile(24, 5, 2)
fn.setTile(25, 5, 2)
fn.setTile(23, 15, 2)
fn.setTile(26, 15, 2)
g.exit = { tx = 3, ty = 3 }
fn.setTile(3, 3, 3)
fn.setTile(4, 3, 3)
g.p.x = 3 * g.ts + 6
g.p.y = 4 * g.ts + 6
end

function fn.snapCam()
local ww = g.mw * g.ts
local wh = g.mh * g.ts
local tx = g.p.x + g.p.w * 0.5 - g.w * 0.5
local ty = g.p.y + g.p.h * 0.5 - g.h * 0.5
if ww <= g.w then
g.camX = math.floor((ww - g.w) * 0.5)
  else
g.camX = math.max(0, math.min(ww - g.w, tx))
  end
if wh <= g.h then
g.camY = math.floor((wh - g.h) * 0.5)
  else
g.camY = math.max(0, math.min(wh - g.h, ty))
  end
end

function fn.reset(keepFloor)
if not keepFloor then g.floor = 1 end
g.rings = {}
g.bits = {}
g.shk = 0
g.shkM = 0
g.p = {
x = 96,
y = 128,
w = 20,
h = 20,
vx = 0,
vy = 0,
fx = 1,
fy = 0,
spd = 148,
runSpd = 246,
creepSpd = 84,
stam = 100,
maxStam = 100,
tired = false,
mode = "walk",
stepT = 0
  }
fn.buildFloor()
fn.snapCam()
fn.say("FLOOR " .. g.floor .. "  -  REACH ELEVATOR [E]", { 0.42, 0.94, 0.78 })
end

function fn.onExit()
local px = math.floor((g.p.x + g.p.w * 0.5) / g.ts) + 1
local py = math.floor((g.p.y + g.p.h * 0.5) / g.ts) + 1
return fn.tile(px, py) == 3
end
function love.load()
g.w, g.h = love.graphics.getDimensions()
cupid.input.bind("sprint", { "lshift", "rshift" })
cupid.input.bind("creep", { "lctrl", "rctrl", "c" })
cupid.input.bind("act", { "e", "space", "return", "pad:a" })
cupid.input.bind("reset", { "r" })
fn.reset(false)
end
function love.resize(nw, nh)
g.w, g.h = nw, nh
end
function love.update(dt)
dt = math.min(dt, 0.025)
cupid.update(dt)
if cupid.input.pressed("reset") then
    fn.reset(false)
    return
  end

  
if g.msgT > 0 then g.msgT = math.max(0, g.msgT - dt) end
if g.shk > 0 then g.shk = math.max(0, g.shk - dt) end
local p = g.p
local ax = cupid.input.axis("left", "right")
local ay = cupid.input.axis("up", "down")
local moving = (ax ~= 0 or ay ~= 0)
if ax ~= 0 and ay ~= 0 then
    ax = ax * 0.7071
    ay = ay * 0.7071
  end
local wantRun = cupid.input.down("sprint") and moving and not p.tired
local wantCreep = cupid.input.down("creep") and not wantRun
if wantRun then
    p.mode = "sprint"
    p.stam = math.max(0, p.stam - 34 * dt)
    if p.stam <= 0 then p.tired = true end
  else
    p.mode = wantCreep and "creep" or "walk"
    p.stam = math.min(p.maxStam, p.stam + (moving and 18 or 30) * dt)
    if p.tired and p.stam >= 28 then p.tired = false end
  end
local spd = p.spd
if p.mode == "sprint" then
    spd = p.runSpd
  elseif p.mode == "creep" then
    spd = p.creepSpd
  end
p.vx = ax * spd
p.vy = ay * spd
if moving then
    p.fx = ax
    p.fy = ay
    fn.moveEnt(p, p.vx * dt, p.vy * dt)
p.stepT = p.stepT - dt
    if p.stepT <= 0 then
        local cx = p.x + p.w * 0.5
        local cy = p.y + p.h * 0.5
        if p.mode == "sprint" then
            p.stepT = 0.22
            fn.addRing(cx, cy, 138, { 0.98, 0.78, 0.28 }, "sprint")
            fn.addBits(cx, cy + 6, { 0.55, 0.62, 0.72 }, 3, 55)
      elseif p.mode == "walk" then
            p.stepT = 0.36
            fn.addRing(cx, cy, 42, { 0.42, 0.78, 0.88 }, "walk")
      else
            p.stepT = 0.45
      end
    end
  else
    p.stepT = math.min(p.stepT, 0.08)
  end
if cupid.input.pressed("act") and fn.onExit() then
    g.floor = g.floor + 1
    fn.reset(true)
    fn.addShk(0.10, 3)
    return
  end
for i = #g.rings, 1, -1 do
    local r = g.rings[i]
    r.life = r.life - dt
    r.r = math.min(r.maxR, r.r + r.spd * dt)
    if r.life <= 0 then table.remove(g.rings, i) end
  end
for i = #g.bits, 1, -1 do
    local b = g.bits[i]
    b.x = b.x + b.vx * dt
    b.y = b.y + b.vy * dt
    b.vx = b.vx * (1 - math.min(1, dt * 6))
    b.vy = b.vy * (1 - math.min(1, dt * 6))
    b.life = b.life - dt
    if b.life <= 0 then table.remove(g.bits, i) end
  end

  
local ww = g.mw * g.ts
local wh = g.mh * g.ts
local tx = p.x + p.w * 0.5 - g.w * 0.5
local ty = p.y + p.h * 0.5 - g.h * 0.5
if ww <= g.w then
    tx = math.floor((ww - g.w) * 0.5)
  else
    tx = math.max(0, math.min(ww - g.w, tx))
  end
if wh <= g.h then
    ty = math.floor((wh - g.h) * 0.5)
  else
    ty = math.max(0, math.min(wh - g.h, ty))
  end
g.camX = g.camX + (tx - g.camX) * math.min(1, dt * 10)
g.camY = g.camY + (ty - g.camY) * math.min(1, dt * 10)
end

function fn.drawWorld()
local ts = g.ts
for ty = 1, g.mh do
for tx = 1, g.mw do
local t = g.map[ty][tx]
local x = (tx - 1) * ts
local y = (ty - 1) * ts
if t == 1 then
love.graphics.setColor(0.16, 0.18, 0.23)
love.graphics.rectangle("fill", x, y, ts, ts)
love.graphics.setColor(0.26, 0.30, 0.38)
love.graphics.rectangle("fill", x, y, ts, 5)
love.graphics.setColor(0.32, 0.37, 0.46)
love.graphics.rectangle("line", x, y, ts, ts)
      elseif t == 2 then
love.graphics.setColor(0.11, 0.13, 0.16)
love.graphics.rectangle("fill", x, y, ts, ts)
love.graphics.setColor(0.22, 0.32, 0.38)
love.graphics.rectangle("fill", x + 3, y + 3, ts - 6, ts - 6)
love.graphics.setColor(0.46, 0.68, 0.78)
love.graphics.rectangle("line", x + 3, y + 3, ts - 6, ts - 6)
      elseif t == 3 then
love.graphics.setColor(0.12, 0.24, 0.22)
love.graphics.rectangle("fill", x, y, ts, ts)
love.graphics.setColor(0.32, 0.90, 0.72)
love.graphics.rectangle("line", x + 2, y + 2, ts - 4, ts - 4)
love.graphics.rectangle("fill", x + 6, y + 14, ts - 12, 4)
      else
love.graphics.setColor(0.10, 0.12, 0.15)
love.graphics.rectangle("fill", x, y, ts, ts)
love.graphics.setColor(0.14, 0.17, 0.21)
love.graphics.rectangle("line", x, y, ts, ts)
      end
    end
  end

  
for i = 1, #g.rings do
    local r = g.rings[i]
    local a = (r.life / r.max) * 0.75
    love.graphics.setColor(r.col[1], r.col[2], r.col[3], a)
    love.graphics.rectangle("line", r.x - r.r, r.y - r.r, r.r * 2, r.r * 2)
  end
for i = 1, #g.bits do
    local b = g.bits[i]
    love.graphics.setColor(b.col[1], b.col[2], b.col[3], b.life / b.max)
    love.graphics.rectangle("fill", b.x, b.y, b.w, b.h)
  end
  
local p = g.p
local pCol = (p.mode == "creep") and { 0.45, 0.62, 0.68 } or { 0.78, 0.92, 0.88 }
love.graphics.setColor(pCol)
love.graphics.rectangle("fill", p.x, p.y, p.w, p.h)
love.graphics.setColor(1, 1, 1)
love.graphics.rectangle("line", p.x, p.y, p.w, p.h)
local vx = p.x + p.w * 0.5 + p.fx * 6 - 3
local vy = p.y + p.h * 0.5 + p.fy * 6 - 3
love.graphics.setColor(0.16, 0.92, 0.78)
love.graphics.rectangle("fill", vx, vy, 6, 6)
if fn.onExit() then
    love.graphics.setColor(0.08, 0.10, 0.12, 0.88)
    love.graphics.rectangle("fill", p.x - 42, p.y - 28, 104, 20)
    love.graphics.setColor(0.35, 0.95, 0.76)
    love.graphics.rectangle("line", p.x - 42, p.y - 28, 104, 20)
    love.graphics.printf("[E] ELEVATOR", p.x - 42, p.y - 25, 104, "center")
  end
end


function love.draw()
love.graphics.clear(0.06, 0.07, 0.09)
local ox, oy = 0, 0
if g.shk > 0 then
    ox = (love.math.random() - 0.5) * g.shkM * 2
    oy = (love.math.random() - 0.5) * g.shkM * 2
  end
  
love.graphics.push()
love.graphics.translate(math.floor(-g.camX + ox), math.floor(-g.camY + oy))
fn.drawWorld()
love.graphics.pop()
love.graphics.setColor(0.08, 0.09, 0.12, 0.90)
love.graphics.rectangle("fill", 12, 12, 234, 62)
love.graphics.setColor(0.32, 0.38, 0.48)
love.graphics.rectangle("line", 12, 12, 234, 62)
love.graphics.setColor(1, 1, 1)
love.graphics.print("FLOOR " .. g.floor, 22, 20)
local mCol = (g.p.mode == "sprint") and { 1, 0.80, 0.28 } or ((g.p.mode == "creep") and { 0.45, 0.85, 1 } or { 0.76, 0.84, 0.88 })
love.graphics.setColor(mCol)
love.graphics.print(g.p.mode:upper(), 156, 20)
love.graphics.setColor(0.18, 0.20, 0.26)
love.graphics.rectangle("fill", 22, 46, 214, 14)
local sCol = g.p.tired and { 0.92, 0.30, 0.34 } or { 0.36, 0.92, 0.78 }
love.graphics.setColor(sCol)
love.graphics.rectangle("fill", 22, 46, math.floor(214 * (g.p.stam / g.p.maxStam)), 14)
love.graphics.setColor(0.06, 0.07, 0.09)
love.graphics.rectangle("line", 22, 46, 214, 14)
love.graphics.setColor(0.68, 0.74, 0.82)
love.graphics.print("WASD: MOVE   SHIFT: SPRINT   C: CREEP   E: ACT   R: RESET", 14, g.h - 24)
if g.msgT > 0 then
    local a = math.min(1, g.msgT * 1.5)
    love.graphics.setColor(0.08, 0.09, 0.12, 0.9 * a)
    love.graphics.rectangle("fill", math.floor(g.w * 0.5 - 170), 14, 340, 28)
    love.graphics.setColor(g.msgCol[1], g.msgCol[2], g.msgCol[3], a)
    love.graphics.rectangle("line", math.floor(g.w * 0.5 - 170), 14, 340, 28)
    love.graphics.printf(g.msg, math.floor(g.w * 0.5 - 170), 21, 340, "center")
  end
end

