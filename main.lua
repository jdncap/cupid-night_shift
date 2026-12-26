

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


g.rooms = {} g.cards = {} g.vents = {}
g.keys = { blue = false, red = false } g.c2 = { near = nil, blink = 0 }
g.themes = {
{
name = "MIDTOWN OFFICES",
floor = { 0.10, 0.12, 0.15 },
grid = { 0.14, 0.17, 0.21 },
wall = { 0.17, 0.19, 0.24 },
trim = { 0.34, 0.44, 0.54 },
accent = { 0.36, 0.92, 0.78 }
  },
{
name = "APEX DATA CENTER",
floor = { 0.08, 0.11, 0.16 },
grid = { 0.12, 0.16, 0.24 },
wall = { 0.14, 0.18, 0.26 },
trim = { 0.28, 0.52, 0.68 },
accent = { 0.30, 0.86, 1.00 }
  },
{
name = "MERIDIAN BANK",
floor = { 0.12, 0.11, 0.13 },
grid = { 0.17, 0.16, 0.19 },
wall = { 0.20, 0.19, 0.22 },
trim = { 0.56, 0.46, 0.26 },
accent = { 0.98, 0.82, 0.34 }
  },
{
name = "BLACKSITE LAB",
floor = { 0.10, 0.10, 0.12 },
grid = { 0.15, 0.14, 0.18 },
wall = { 0.18, 0.16, 0.20 },
trim = { 0.56, 0.26, 0.30 },
accent = { 0.96, 0.36, 0.40 }
  }
}
function fn.theme()
return g.themes[((g.floor - 1) % #g.themes) + 1]
end
function fn.solid(tx, ty)
local t = fn.tile(tx, ty)
return t == 1 or t == 2 or t == 4 or t == 5 or t == 6 or t == 9
end
function fn.blocksSight(tx, ty)
local t = fn.tile(tx, ty)
return t == 1 or t == 4 or t == 5 or t == 6 or t == 9
end
function fn.roomFreeSpot(rm, res, pad)
pad = pad or 1
local best = {}
for ty = rm.y1 + pad, rm.y2 - pad do
for tx = rm.x1 + pad, rm.x2 - pad do
local key = tx .. "," .. ty
if fn.tile(tx, ty) == 0 and not res[key] then
best[#best + 1] = { tx = tx, ty = ty }
      end
    end
  end
  
if #best == 0 and pad > 0 then
return fn.roomFreeSpot(rm, res, 0)
  end
if #best == 0 then
return { tx = math.floor((rm.x1 + rm.x2) * 0.5), ty = math.floor((rm.y1 + rm.y2) * 0.5) }
  end
return best[love.math.random(1, #best)]
end
function fn.markRes(res, tx, ty, rad)
rad = rad or 1
for oy = -rad, rad do
for ox = -rad, rad do
res[(tx + ox) .. "," .. (ty + oy)] = true
    end
  end
end

function fn.buildFloor()
g.mw = math.min(40, 32 + (g.floor - 1) * 2)
g.mh = math.min(26, 22 + math.floor((g.floor - 1) / 2) * 2)
g.map = {}
g.rooms = {}
g.cards = {}
g.vents = {}
g.keys = { blue = false, red = false }
for ty = 1, g.mh do
    g.map[ty] = {}
    for tx = 1, g.mw do
        g.map[ty][tx] = 1
    end
  end
local hy = math.floor(g.mh * 0.5)
for tx = 2, g.mw - 1 do
    fn.setTile(tx, hy, 0)
    fn.setTile(tx, hy + 1, 0)
  end
local cols = (g.mw >= 36) and 4 or 3
local res = {}
local function makeWing(y1, y2, wallY, side)
    local cuts = {}
    local span = g.mw - 2
    for c = 1, cols - 1 do
        local base = 2 + math.floor(span * c / cols)
        local jit = love.math.random(-1, 1)
        local wx = math.max(7, math.min(g.mw - 6, base + jit))
        if c > 1 and wx - cuts[c - 1] < 6 then
            wx = cuts[c - 1] + 6
      end
        cuts[c] = wx
    end
for c = 1, cols do
        local x1 = (c == 1) and 2 or (cuts[c - 1] + 1)
        local x2 = (c == cols) and (g.mw - 1) or (cuts[c] - 1)
        for ty = y1, y2 do
            for tx = x1, x2 do
                fn.setTile(tx, ty, 0)
        end
      end
        local dx = math.floor((x1 + x2) * 0.5)
        if x2 - x1 >= 6 then
            dx = dx + love.math.random(-1, 1)
      end
        local rm = {
            x1 = x1,
            y1 = y1,
            x2 = x2,
            y2 = y2,
            dx = dx,
            dy = wallY,
            side = side,
            col = c,
            kind = "office",
            name = "OFFICE"
      }
        g.rooms[#g.rooms + 1] = rm
    end
  end
  
makeWing(2, hy - 2, hy - 1, "top")
makeWing(hy + 3, g.mh - 1, hy + 2, "bot")
local lobbyIdx = (love.math.random() < 0.5) and 1 or (cols + 1)
local vaultIdx = (lobbyIdx == 1) and (cols * 2) or cols
local secIdx = (lobbyIdx == 1) and cols or (cols * 2)
local roles = { "office", "servers", "storage", "office", "break" }
local rCursor = 1
local openRooms = {}
for i = 1, #g.rooms do
    local rm = g.rooms[i]
    if i == lobbyIdx then
        rm.kind = "lobby"
        rm.name = "LOBBY"
        fn.setTile(rm.dx, rm.dy, 0)
        if rm.dx + 1 <= rm.x2 then fn.setTile(rm.dx + 1, rm.dy, 0) end
    elseif i == vaultIdx then
        rm.kind = "vault"
        rm.name = "VAULT"
        fn.setTile(rm.dx, rm.dy, 6)
    elseif i == secIdx then
        rm.kind = "security"
        rm.name = "SECURITY"
        fn.setTile(rm.dx, rm.dy, 5)
    else
        local rk = roles[((rCursor - 1) % #roles) + 1]
        rCursor = rCursor + 1
        rm.kind = rk
        if rk == "servers" then rm.name = "SERVERS"
      elseif rk == "storage" then rm.name = "STORAGE"
      elseif rk == "break" then rm.name = "LOUNGE"
      else rm.name = "OFFICE" end
        fn.setTile(rm.dx, rm.dy, (love.math.random() < 0.72) and 4 or 0)
        openRooms[#openRooms + 1] = i
    end
    fn.markRes(res, rm.dx, rm.dy, 1)
  end
for i = 1, #g.rooms - 1 do
    local a = g.rooms[i]
    local b = g.rooms[i + 1]
    if a.side == b.side and a.kind ~= "vault" and b.kind ~= "vault" and a.kind ~= "security" and b.kind ~= "security" then
        if love.math.random() < 0.45 then
            local wx = a.x2 + 1
            local wy = math.floor((a.y1 + a.y2) * 0.5)
            fn.setTile(wx, wy, 4)
            fn.markRes(res, wx, wy, 1)
      end
    end
  end

  
local lob = g.rooms[lobbyIdx]
local ex = lob.x1 + 1
local ey = (lob.side == "top") and lob.y1 or (lob.y2)
g.exit = { tx = ex, ty = ey }
fn.setTile(ex, ey, 3)
fn.setTile(ex + 1, ey, 3)
fn.markRes(res, ex, ey, 1)
fn.markRes(res, ex + 1, ey, 1)
local py = (lob.side == "top") and (ey + 1) or (ey - 1)
g.p.x = ex * g.ts + 6
g.p.y = (py - 1) * g.ts + 6
fn.markRes(res, ex + 1, py, 1)
local blueRoomIdx = openRooms[love.math.random(1, #openRooms)]
local bSpot = fn.roomFreeSpot(g.rooms[blueRoomIdx], res, 1)
fn.markRes(res, bSpot.tx, bSpot.ty, 1)
g.cards[#g.cards + 1] = {
    x = (bSpot.tx - 1) * g.ts + 8,
    y = (bSpot.ty - 1) * g.ts + 10,
    w = 16,
    h = 12,
    col = "blue"
  }
local rSpot = fn.roomFreeSpot(g.rooms[secIdx], res, 1)
fn.markRes(res, rSpot.tx, rSpot.ty, 1)
g.cards[#g.cards + 1] = {
    x = (rSpot.tx - 1) * g.ts + 8,
    y = (rSpot.ty - 1) * g.ts + 10,
    w = 16,
    h = 12,
    col = "red"
  }
local function addVentPair(idxA, idxB, pairId)
    local sA = fn.roomFreeSpot(g.rooms[idxA], res, 1)
    fn.markRes(res, sA.tx, sA.ty, 1)
    local sB = fn.roomFreeSpot(g.rooms[idxB], res, 1)
    fn.markRes(res, sB.tx, sB.ty, 1)
    fn.setTile(sA.tx, sA.ty, 8)
    fn.setTile(sB.tx, sB.ty, 8)
    local iA = #g.vents + 1
    local iB = #g.vents + 2
    g.vents[iA] = { tx = sA.tx, ty = sA.ty, link = iB, pair = pairId }
    g.vents[iB] = { tx = sB.tx, ty = sB.ty, link = iA, pair = pairId }
  end
  
if #openRooms >= 2 then
    local a = openRooms[1]
    local b = openRooms[#openRooms]
    addVentPair(a, b, 1)
    local mid = openRooms[math.max(1, math.floor(#openRooms * 0.5))]
    addVentPair(mid, secIdx, 2)
  else
    addVentPair(lobbyIdx, secIdx, 1)
  end
  
for i = 1, #g.rooms do
    local rm = g.rooms[i]
    if rm.kind == "servers" then
        for tx = rm.x1 + 1, rm.x2 - 1, 2 do
            for ty = rm.y1 + 2, rm.y2 - 2 do
                if fn.tile(tx, ty) == 0 and not res[tx .. "," .. ty] then
                    fn.setTile(tx, ty, 9)
          end
        end
      end
    elseif rm.kind == "office" or rm.kind == "break" then
        for ty = rm.y1 + 2, rm.y2 - 2, 2 do
            for tx = rm.x1 + 1, rm.x2 - 2, 3 do
                if fn.tile(tx, ty) == 0 and not res[tx .. "," .. ty] then
                    fn.setTile(tx, ty, 2)
          end
                if fn.tile(tx + 1, ty) == 0 and not res[(tx + 1) .. "," .. ty] then
                    fn.setTile(tx + 1, ty, 2)
          end
        end
      end
    elseif rm.kind == "storage" then
        for _ = 1, 6 do
            local sp = fn.roomFreeSpot(rm, res, 1)
            if fn.tile(sp.tx, sp.ty) == 0 and not res[sp.tx .. "," .. sp.ty] then
                fn.setTile(sp.tx, sp.ty, (love.math.random() < 0.5) and 9 or 2)
        end
      end
    elseif rm.kind == "security" then
        local mx = math.floor((rm.x1 + rm.x2) * 0.5)
        local my = math.floor((rm.y1 + rm.y2) * 0.5)
        if fn.tile(mx, my) == 0 and not res[mx .. "," .. my] then fn.setTile(mx, my, 2) end
        if fn.tile(mx + 1, my) == 0 and not res[(mx + 1) .. "," .. my] then fn.setTile(mx + 1, my, 2) end
    elseif rm.kind == "vault" then
        local mx = math.floor((rm.x1 + rm.x2) * 0.5)
        local my = math.floor((rm.y1 + rm.y2) * 0.5)
        if fn.tile(mx, my) == 0 and not res[mx .. "," .. my] then fn.setTile(mx, my, 2) end
    end
  end
end


function fn.findNear()
local p = g.p
local ts = g.ts
local cx = p.x + p.w * 0.5
local cy = p.y + p.h * 0.5
local ptx = math.floor(cx / ts) + 1
local pty = math.floor(cy / ts) + 1
for i = 1, #g.vents do
    local v = g.vents[i]
    local vx = (v.tx - 0.5) * ts
    local vy = (v.ty - 0.5) * ts
    local dx, dy = cx - vx, cy - vy
    if dx * dx + dy * dy <= 28 * 28 then
        return { k = "vent", idx = i, tx = v.tx, ty = v.ty, lbl = "[E] CRAWL VENT" }
    end
  end

local best, bestD = nil, 44 * 44
for oy = -1, 1 do
    for ox = -1, 1 do
        local tx, ty = ptx + ox, pty + oy
        local t = fn.tile(tx, ty)
        if t == 4 or t == 5 or t == 6 or t == 7 then
            local tx0 = (tx - 1) * ts
            local ty0 = (ty - 1) * ts
            local inside = fn.hit(p, { x = tx0, y = ty0, w = ts, h = ts })
            if not (t == 7 and inside) then
                local dx = cx - (tx0 + ts * 0.5)
                local dy = cy - (ty0 + ts * 0.5)
                local d2 = dx * dx + dy * dy
                if d2 < bestD then
                    bestD = d2
                    local lbl = "[E] OPEN DOOR"
                    if t == 7 then lbl = "[E] CLOSE DOOR"
            elseif t == 5 then lbl = g.keys.blue and "[E] UNLOCK BLUE" or "LOCKED [BLUE CARD]"
            elseif t == 6 then lbl = g.keys.red and "[E] UNLOCK VAULT" or "LOCKED [RED CARD]" end
                    best = { k = "door", t = t, tx = tx, ty = ty, lbl = lbl }
          end
        end
      end
    end
  end

  
return best
end
function fn.doInteract(item)
if not item then return end
local ts = g.ts
if item.k == "vent" then
local v = g.vents[item.idx]
local dst = g.vents[v.link]
if not dst then return end
local sx = (v.tx - 1) * ts + (ts - g.p.w) * 0.5
local sy = (v.ty - 1) * ts + (ts - g.p.h) * 0.5
local ex = (dst.tx - 1) * ts + (ts - g.p.w) * 0.5
local ey = (dst.ty - 1) * ts + (ts - g.p.h) * 0.5
local dist = math.sqrt((ex - sx) * (ex - sx) + (ey - sy) * (ey - sy))
g.p.vent = {
sx = sx,
sy = sy,
ex = ex,
ey = ey,
t = 0,
dur = math.max(0.32, math.min(0.85, dist / 460))
    }
fn.addRing(sx + g.p.w * 0.5, sy + g.p.h * 0.5, 48, { 0.42, 0.88, 0.96 }, "vent")
fn.addBits(sx + g.p.w * 0.5, sy + g.p.h * 0.5, { 0.55, 0.88, 0.96 }, 6, 70)
return
  end
if item.k == "door" then
    local cx = (item.tx - 0.5) * ts
    local cy = (item.ty - 0.5) * ts
    if item.t == 4 then
        fn.setTile(item.tx, item.ty, 7)
        fn.addRing(cx, cy, 56, { 0.72, 0.84, 0.92 }, "door")
        fn.addBits(cx, cy, { 0.65, 0.78, 0.88 }, 4, 60)
    elseif item.t == 7 then
        fn.setTile(item.tx, item.ty, 4)
        fn.addRing(cx, cy, 52, { 0.62, 0.74, 0.82 }, "door")
    elseif item.t == 5 then
        if g.keys.blue then
            fn.setTile(item.tx, item.ty, 7)
            fn.say("BLUE SECURITY DOOR UNLOCKED", { 0.34, 0.82, 1 })
            fn.addRing(cx, cy, 68, { 0.34, 0.82, 1 }, "door")
            fn.addBits(cx, cy, { 0.34, 0.82, 1 }, 10, 95)
      else
            fn.say("BLUE KEYCARD REQUIRED", { 0.96, 0.34, 0.38 })
            fn.addShk(0.08, 2)
      end
    elseif item.t == 6 then
        if g.keys.red then
            fn.setTile(item.tx, item.ty, 7)
            fn.say("VAULT DOOR UNLOCKED", { 1, 0.82, 0.32 })
            fn.addRing(cx, cy, 82, { 1, 0.42, 0.38 }, "door")
            fn.addBits(cx, cy, { 1, 0.82, 0.32 }, 12, 110)
            fn.addShk(0.10, 3)
      else
            fn.say("RED KEYCARD REQUIRED (CHECK SECURITY)", { 0.96, 0.34, 0.38 })
            fn.addShk(0.08, 2)
      end
    end
  end
end


local reset1 = fn.reset
function fn.reset(keepFloor)
reset1(keepFloor)
g.p.vent = nil
g.c2.near = nil
local th = fn.theme()
fn.say("FLOOR " .. g.floor .. "  -  " .. th.name, th.accent)
end
local upd1 = love.update
function love.update(dt)
local step = math.min(dt, 0.025)
g.c2.blink = g.c2.blink + step
if g.p.vent then
    cupid.update(dt)
    if g.msgT > 0 then g.msgT = math.max(0, g.msgT - step) end
    if g.shk > 0 then g.shk = math.max(0, g.shk - step) end
local v = g.p.vent
    v.t = v.t + step
    local u = math.min(1, v.t / v.dur)
    g.p.x = v.sx + (v.ex - v.sx) * u
    g.p.y = v.sy + (v.ey - v.sy) * u
if u >= 1 then
        g.p.vent = nil
        fn.addRing(g.p.x + g.p.w * 0.5, g.p.y + g.p.h * 0.5, 52, { 0.42, 0.88, 0.96 }, "vent")
        fn.addBits(g.p.x + g.p.w * 0.5, g.p.y + g.p.h * 0.5, { 0.55, 0.88, 0.96 }, 6, 75)
    end
for i = #g.rings, 1, -1 do
        local r = g.rings[i]
        r.life = r.life - step
        r.r = math.min(r.maxR, r.r + r.spd * step)
        if r.life <= 0 then table.remove(g.rings, i) end
    end
    for i = #g.bits, 1, -1 do
        local b = g.bits[i]
        b.x = b.x + b.vx * step
        b.y = b.y + b.vy * step
        b.life = b.life - step
        if b.life <= 0 then table.remove(g.bits, i) end
    end
local ww = g.mw * g.ts
    local wh = g.mh * g.ts
    local tx = math.max(0, math.min(math.max(0, ww - g.w), g.p.x + g.p.w * 0.5 - g.w * 0.5))
    local ty = math.max(0, math.min(math.max(0, wh - g.h), g.p.y + g.p.h * 0.5 - g.h * 0.5))
    if ww <= g.w then tx = math.floor((ww - g.w) * 0.5) end
    if wh <= g.h then ty = math.floor((wh - g.h) * 0.5) end
    g.camX = g.camX + (tx - g.camX) * math.min(1, step * 10)
    g.camY = g.camY + (ty - g.camY) * math.min(1, step * 10)
    return
  end
  
local prevFloor = g.floor
upd1(dt)
if g.floor ~= prevFloor or cupid.input.pressed("reset") then return end
for i = #g.cards, 1, -1 do
    local c = g.cards[i]
    if fn.hit(g.p, c) then
        g.keys[c.col] = true
        local col = (c.col == "blue") and { 0.34, 0.82, 1 } or { 1, 0.34, 0.38 }
        fn.say(c.col:upper() .. " KEYCARD PICKED UP", col)
        fn.addBits(c.x + c.w * 0.5, c.y + c.h * 0.5, col, 12, 110)
        table.remove(g.cards, i)
    end
  end
  
g.c2.near = fn.findNear()
if cupid.input.pressed("act") and g.c2.near and not fn.onExit() then
    fn.doInteract(g.c2.near)
  end
end


function fn.drawWorld()
local ts = g.ts
local th = fn.theme()
for ty = 1, g.mh do
    for tx = 1, g.mw do
        local t = g.map[ty][tx]
        local x = (tx - 1) * ts
        local y = (ty - 1) * ts
if t == 1 then
            love.graphics.setColor(th.wall)
            love.graphics.rectangle("fill", x, y, ts, ts)
            love.graphics.setColor(th.trim[1], th.trim[2], th.trim[3], 0.55)
            love.graphics.rectangle("fill", x, y, ts, 4)
            love.graphics.setColor(th.trim[1], th.trim[2], th.trim[3], 0.45)
            love.graphics.rectangle("line", x, y, ts, ts)
      else
            love.graphics.setColor(th.floor)
            love.graphics.rectangle("fill", x, y, ts, ts)
            love.graphics.setColor(th.grid)
            love.graphics.rectangle("line", x, y, ts, ts)
if t == 2 then
                love.graphics.setColor(0.24, 0.31, 0.37)
                love.graphics.rectangle("fill", x + 3, y + 4, ts - 6, ts - 8)
                love.graphics.setColor(0.44, 0.58, 0.68)
                love.graphics.rectangle("line", x + 3, y + 4, ts - 6, ts - 8)
                love.graphics.setColor(0.16, 0.22, 0.28)
                love.graphics.rectangle("fill", x + 7, y + 8, ts - 14, 5)
        elseif t == 9 then
                love.graphics.setColor(0.14, 0.16, 0.22)
                love.graphics.rectangle("fill", x + 2, y + 2, ts - 4, ts - 4)
                love.graphics.setColor(th.trim)
                love.graphics.rectangle("line", x + 2, y + 2, ts - 4, ts - 4)
                local on = math.floor(g.c2.blink * 3 + tx + ty) % 2 == 0
                love.graphics.setColor(on and th.accent or { 0.24, 0.28, 0.36 })
                love.graphics.rectangle("fill", x + 6, y + 7, 4, 4)
                love.graphics.setColor(on and { 0.24, 0.28, 0.36 } or { 0.96, 0.72, 0.28 })
                love.graphics.rectangle("fill", x + 13, y + 7, 4, 4)
                love.graphics.setColor(0.26, 0.30, 0.38)
                love.graphics.rectangle("fill", x + 6, y + 16, ts - 12, 3)
                love.graphics.rectangle("fill", x + 6, y + 22, ts - 12, 3)
        elseif t == 3 then
                love.graphics.setColor(0.11, 0.25, 0.22)
                love.graphics.rectangle("fill", x, y, ts, ts)
                love.graphics.setColor(0.32, 0.94, 0.74)
                love.graphics.rectangle("line", x + 2, y + 2, ts - 4, ts - 4)
                love.graphics.rectangle("fill", x + 6, y + 14, ts - 12, 4)
        elseif t == 4 or t == 5 or t == 6 then
                local horiz = (fn.tile(tx - 1, ty) == 1 and fn.tile(tx + 1, ty) == 1)
                local col = { 0.62, 0.70, 0.78 }
                if t == 5 then col = { 0.28, 0.78, 1 }
          elseif t == 6 then col = { 0.96, 0.30, 0.34 } end
                love.graphics.setColor(col[1] * 0.35, col[2] * 0.35, col[3] * 0.35)
                love.graphics.rectangle("fill", x + 2, y + 2, ts - 4, ts - 4)
                love.graphics.setColor(col)
                if horiz then
                    love.graphics.rectangle("fill", x, y + 11, ts, 10)
                    love.graphics.setColor(0.08, 0.09, 0.12)
                    love.graphics.rectangle("fill", x + 11, y + 14, 10, 4)
          else
                    love.graphics.rectangle("fill", x + 11, y, 10, ts)
                    love.graphics.setColor(0.08, 0.09, 0.12)
                    love.graphics.rectangle("fill", x + 14, y + 11, 4, 10)
          end
        elseif t == 7 then
                local horiz = (fn.tile(tx - 1, ty) == 1 and fn.tile(tx + 1, ty) == 1)
                love.graphics.setColor(0.28, 0.34, 0.42)
                if horiz then
                    love.graphics.rectangle("fill", x, y + 12, 5, 8)
                    love.graphics.rectangle("fill", x + ts - 5, y + 12, 5, 8)
          else
                    love.graphics.rectangle("fill", x + 12, y, 8, 5)
                    love.graphics.rectangle("fill", x + 12, y + ts - 5, 8, 5)
          end
        elseif t == 8 then
                love.graphics.setColor(0.14, 0.20, 0.24)
                love.graphics.rectangle("fill", x + 4, y + 4, ts - 8, ts - 8)
                love.graphics.setColor(0.38, 0.84, 0.92)
                love.graphics.rectangle("line", x + 4, y + 4, ts - 8, ts - 8)
                for gy = y + 8, y + ts - 10, 5 do
                    love.graphics.rectangle("fill", x + 8, gy, ts - 16, 2)
          end
        end
      end
    end
  end

  
for i = 1, #g.rooms do
    local rm = g.rooms[i]
    local rx0 = (rm.x1 - 1) * ts
    local ry0 = (rm.y1 - 1) * ts
    local rw = (rm.x2 - rm.x1 + 1) * ts
    local rh = (rm.y2 - rm.y1 + 1) * ts
    if rm.kind == "vault" then
        love.graphics.setColor(0.96, 0.34, 0.30, 0.07)
        love.graphics.rectangle("fill", rx0, ry0, rw, rh)
    elseif rm.kind == "security" then
        love.graphics.setColor(0.28, 0.78, 1, 0.06)
        love.graphics.rectangle("fill", rx0, ry0, rw, rh)
    end
    love.graphics.setColor(th.trim[1], th.trim[2], th.trim[3], 0.45)
    love.graphics.print(rm.name, rx0 + 6, ry0 + 4)
  end
  
local nearVent = g.c2.near and g.c2.near.k == "vent"
local dAlpha = (nearVent or g.p.vent) and 0.46 or 0.14
for i = 1, #g.vents, 2 do
    local a = g.vents[i]
    local b = g.vents[i + 1]
    if a and b then
        local ax, ay = (a.tx - 0.5) * ts, (a.ty - 0.5) * ts
        local bx, by = (b.tx - 0.5) * ts, (b.ty - 0.5) * ts
        local steps = math.max(4, math.floor(math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2) / 16))
        love.graphics.setColor(0.38, 0.88, 0.96, dAlpha)
        for s = 1, steps - 1 do
            local u = s / steps
            local px = ax + (bx - ax) * u
            local py = ay + (by - ay) * u
            love.graphics.rectangle("fill", px - 2, py - 2, 4, 4)
      end
    end
  end

  
for i = 1, #g.cards do
    local c = g.cards[i]
    local bob = math.sin(g.c2.blink * 5 + i) * 2
    local col = (c.col == "blue") and { 0.30, 0.80, 1 } or { 0.98, 0.32, 0.36 }
    love.graphics.setColor(col)
    love.graphics.rectangle("fill", c.x, c.y + bob, c.w, c.h)
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("line", c.x, c.y + bob, c.w, c.h)
    love.graphics.rectangle("fill", c.x + 2, c.y + bob + 3, c.w - 4, 3)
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
if p.vent then
    love.graphics.setColor(0.38, 0.92, 0.98, 0.85)
    love.graphics.rectangle("fill", p.x + 3, p.y + 3, p.w - 6, p.h - 6)
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("line", p.x + 3, p.y + 3, p.w - 6, p.h - 6)
  else
    local pCol = (p.mode == "creep") and { 0.45, 0.62, 0.68 } or { 0.78, 0.92, 0.88 }
    love.graphics.setColor(pCol)
    love.graphics.rectangle("fill", p.x, p.y, p.w, p.h)
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("line", p.x, p.y, p.w, p.h)
local vx = p.x + p.w * 0.5 + p.fx * 6 - 3
    local vy = p.y + p.h * 0.5 + p.fy * 6 - 3
    love.graphics.setColor(th.accent)
    love.graphics.rectangle("fill", vx, vy, 6, 6)
local prompt = nil
    local pBr = { 0.35, 0.95, 0.76 }
    if fn.onExit() then
        prompt = "[E] NEXT FLOOR"
    elseif g.c2.near then
        prompt = g.c2.near.lbl
        if g.c2.near.k == "vent" then pBr = { 0.38, 0.88, 0.96 }
      elseif g.c2.near.t == 5 and not g.keys.blue then pBr = { 0.96, 0.34, 0.38 }
      elseif g.c2.near.t == 6 and not g.keys.red then pBr = { 0.96, 0.34, 0.38 } end
    end
    
if prompt then
        local pw = math.max(114, #prompt * 8 + 16)
        local px = math.floor(p.x + p.w * 0.5 - pw * 0.5)
        local py = math.floor(p.y - 28)
        love.graphics.setColor(0.07, 0.08, 0.11, 0.92)
        love.graphics.rectangle("fill", px, py, pw, 20)
        love.graphics.setColor(pBr)
        love.graphics.rectangle("line", px, py, pw, 20)
        love.graphics.printf(prompt, px, py + 3, pw, "center")
    end
  end
end


local draw1 = love.draw
function love.draw()
draw1()
local th = fn.theme()
love.graphics.setColor(0.08, 0.09, 0.12, 0.90)
love.graphics.rectangle("fill", 12, 80, 234, 46)
love.graphics.setColor(th.trim)
love.graphics.rectangle("line", 12, 80, 234, 46)
love.graphics.setColor(th.accent)
love.graphics.print(th.name, 20, 86)
love.graphics.setColor(g.keys.blue and { 0.28, 0.78, 1 } or { 0.22, 0.25, 0.32 })
love.graphics.rectangle("fill", 20, 105, 68, 14)
love.graphics.setColor(g.keys.blue and { 0.05, 0.08, 0.12 } or { 0.50, 0.54, 0.62 })
love.graphics.printf("BLUE KEY", 20, 105, 68, "center")
love.graphics.setColor(g.keys.red and { 0.96, 0.30, 0.34 } or { 0.22, 0.25, 0.32 })
love.graphics.rectangle("fill", 96, 105, 68, 14)
love.graphics.setColor(g.keys.red and { 1, 1, 1 } or { 0.50, 0.54, 0.62 })
love.graphics.printf("RED KEY", 96, 105, 68, "center")
local sc = 4
local mw = g.mw * sc
local mh = g.mh * sc
local mx = g.w - mw - 14
local my = 12
love.graphics.setColor(0.06, 0.07, 0.09, 0.90)
love.graphics.rectangle("fill", mx - 4, my - 4, mw + 8, mh + 8)
love.graphics.setColor(th.trim)
love.graphics.rectangle("line", mx - 4, my - 4, mw + 8, mh + 8)
for ty = 1, g.mh do
    for tx = 1, g.mw do
        local t = g.map[ty][tx]
        local x = mx + (tx - 1) * sc
        local y = my + (ty - 1) * sc
        if t == 1 then
            love.graphics.setColor(0.28, 0.32, 0.40)
            love.graphics.rectangle("fill", x, y, sc, sc)
      elseif t == 2 or t == 9 then
            love.graphics.setColor(0.20, 0.26, 0.32)
            love.graphics.rectangle("fill", x, y, sc, sc)
      elseif t == 3 then
            love.graphics.setColor(0.32, 0.94, 0.74)
            love.graphics.rectangle("fill", x, y, sc, sc)
      elseif t == 5 then
            love.graphics.setColor(0.28, 0.78, 1)
            love.graphics.rectangle("fill", x, y, sc, sc)
      elseif t == 6 then
            love.graphics.setColor(0.96, 0.30, 0.34)
            love.graphics.rectangle("fill", x, y, sc, sc)
      elseif t == 8 then
            love.graphics.setColor(0.38, 0.88, 0.96)
            love.graphics.rectangle("fill", x, y, sc, sc)
      end
    end
  end

  
for i = 1, #g.cards do
    local c = g.cards[i]
    local cx = mx + (c.x / g.ts) * sc
    local cy = my + (c.y / g.ts) * sc
    love.graphics.setColor(c.col == "blue" and { 0.34, 0.88, 1 } or { 1, 0.38, 0.42 })
    love.graphics.rectangle("fill", cx - 1, cy - 1, 4, 4)
  end
  
local px = mx + ((g.p.x + g.p.w * 0.5) / g.ts) * sc
local py = my + ((g.p.y + g.p.h * 0.5) / g.ts) * sc
love.graphics.setColor(1, 1, 1)
love.graphics.rectangle("fill", px - 2, py - 2, 4, 4)
end









