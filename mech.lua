mx, my = 0, 0
b = false
local vec = require 'g3d'.vector
--local col = require 'g3d'.collisions
local cam = require 'g3d'.camera
local newPart = require 'scripts.part'
--local bullets = require 'scripts.bullets'
local hipLen = .3
local mech = {
  body = newPart({ 0, 0, 0 }, 2),
  hip1 = newPart({ 8, 0, 0 }, .25),
  hip2 = newPart({ -8, 0, 0 }, .25),
  knee1 = newPart({ 0, -2, 0 }, .25, .9),
  knee2 = newPart({ 0, -2, 0 }, .25, .9),
  foot1 = newPart({ 0, -2, 0 }, .25, .9),
  foot2 = newPart({ 0, -2, 0 }, .25, .9),
  tummy = newPart({ 0, -1, 0 }, .15),
  chest = newPart({ 0, 1, 0 }, hipLen * .5 * .6),
  shoulder1 = newPart({ 0, 1, 0 }, .15),
  shoulder2 = newPart({ 0, 1, 0 }, .15),
  head = newPart({ 0, 1, 0 }, .25),
}
Lastiframe = 0
local body = mech.body
body.parent = { pos = { 0, 0, 0 } }
local hip1 = mech.hip1
hip1.parent = body
local hip2 = mech.hip2
hip2.parent = body
local knee1 = mech.knee1
knee1.parent = hip1
local knee2 = mech.knee2
knee2.parent = hip2
local foot1 = mech.foot1
foot1.parent = knee1
local foot2 = mech.foot2
foot2.parent = knee2
local tummy = mech.tummy
tummy.parent = body
local chest = mech.chest
chest.parent = tummy
mech.head.parent = chest
local shoulder1 = mech.shoulder1
shoulder1.parent = chest
local shoulder2 = mech.shoulder2
shoulder2.parent = chest
mech.forward = vec { 0, 0, -1 }
mech.right = vec { 1, 0, 0 }
tummy.len = hipLen
chest.len = hipLen * .5
mech.head.len = hipLen * .5

local shoulderLen = .6
local walking = require 'scripts.animation' "animations/Walking.obj"
local crouchWalking = require 'scripts.animation' "animations/Crouch Walking.obj"
local shooting = require 'scripts.animation' "animations/Shooting.obj"
local stopWalking = require 'scripts.animation' "animations/Stop Walking.obj"
local run = require 'scripts.animation' "animations/run.obj"
--walking = run
local fcurves = stopWalking
local frame = 20

local iframe = 1
local mirror = false
local speed = 1
local mul = .3
body.pos.y = 0
function mech.update(dt)
  local xMove, zMove =
    (K.a and -1 or 0) + (K.d and 1 or 0),
    (K.w and 1 or 0) + (K.s and -1 or 0)
  frame = frame + 24 * dt * speed
  if fcurves ~= walking and (xMove ~= 0 or zMove ~= 0) and not K.lctrl then
    fcurves = walking
  end
  if fcurves ~= run and (xMove ~= 0 or zMove ~= 0) and K.lctrl then
    fcurves = run
  end
  if iframe >= #fcurves.Middle["Hips"] then
    frame = 1
    iframe = 0
    if fcurves == walking or fcurves == run or fcurves == crouchWalking or fcurves == shooting then
      if not (xMove ~= 0 or zMove ~= 0) then
        fcurves = stopWalking
      end
      if fcurves ~= crouchWalking then
        mirror = not mirror
      end
    elseif fcurves == stopWalking then
      if (xMove ~= 0 or zMove ~= 0) then
        mirror = not mirror
      else
        frame = #fcurves.Middle["Hips"] - 1
        foot1.air = 0
        foot2.air = 0
      end
    end
  end
  local pf = frame - iframe
  local fcurve
  if iframe ~= math.floor(frame) then
    iframe = math.floor(frame)
    pf = frame - iframe
    function fcurve(self, boneName)
      local pos
      local s
      if boneName:find "Left" then
        s = boneName:sub(5)
        pos = mirror and "Right" or "Left"
      elseif boneName:find "Right" then
        s = boneName:sub(6)
        pos = mirror and "Left" or "Right"
      else
        s = boneName
        pos = "Middle"
      end
      self.last = self.next
      if not fcurves[pos][s] or not fcurves[pos][s][iframe] then
        iframe = Lastiframe+1
        assert(fcurves[pos][s][iframe], table.concat({pos, s, iframe, Lastiframe or ""},"; "))
      end
      Lastiframe = iframe
      local n = vec(fcurves[pos][s][iframe])
      local m = (mirror and -1 or 1)
      local len = -(vec { n.z, 0, n.x }) * m
      local ang = math.atan2(n.z, n.x) * m + cam.getDirectionPitch()
      self.next = vec { 0, n.y, 0 }
      self.next.x = -math.sin(ang) * len
      self.next.z = math.cos(ang) * len
      self.len = -(self.next)
    end
  else
    function fcurve() end
  end
  mul = mul + ((K.b and 1 or 0) - (K.v and 1 or 0)) * .001
  local function lFcurve(self, boneName, str)
    fcurve(self, boneName)
    local r
    r = self.last * (1-pf) + self.next * pf
    local spd = self.pos - self.Pos
    local delta = (r + self.parent.pos - self.pos) * (mul * (str or 1)) - spd * .1
    --local pspd = self.parent.pos - self.parent.Pos
    self.pos = self.parent.pos + r
  end
  lFcurve(chest, "Spine2")
  lFcurve(tummy, "Spine")
  lFcurve(hip1, "LeftUpLeg")
  lFcurve(hip2, "RightUpLeg")
  lFcurve(mech.head, "Head")
  lFcurve(shoulder1, "LeftShoulder")
  lFcurve(shoulder2, "RightShoulder")
  lFcurve(knee1, "LeftLeg")
  lFcurve(knee2, "RightLeg")
  lFcurve(foot1, "LeftFoot")
  lFcurve(foot2, "RightFoot")

  local control = .9
  body.pos = (body.pos + (mech.forward * zMove + mech.right*xMove) * dt * (K.lctrl and 1.2 or .5))*control + vec {body.Pos.x, body.pos.y, body.Pos.z}*(1-control)
  if xMove ~= 0 or zMove ~= 0 then
    body:applyG(dt, true)
    --body.pos = (body.pos*(1-body.gnd) + vec {body.Pos.x, body.pos.y, body.Pos.z}*(body.gnd))
  else
    body:applyG(dt)
  end
  if K.m1 == 1 then
    local b = NewBullet(goodBullets,body.pos)
    b.Pos = body.pos - mech.forward * 1
    b.desacc = .995
  end
  if K.mw == 1 then
    local b = NewBullet(badBullets,cam.position)
    b.Pos = cam.position - mech.forward * 1
    --b.Pos = cam.position
    b.desacc = .995
  end
  if K.m2 == 1 then
    Nodes[#Nodes+1] = {vec.unpack(body.pos)}
  end
  if K.c and K.lctrl then
    CopyNodes()
  end
  for i,v in next, badBullets do
    if -(v.pos-body.pos) < 1 then
      body.pos = body.pos + (v.pos-v.Pos)*.4
      BulletDestroy(badBullets, i)
    end
  end
  --if BlockAtPos {body.pos.x, body.Pos.y, body.Pos.z} then
  if Plane:capsuleIntersection(
    body.pos.x, body.Pos.y-.15, body.Pos.z,
    body.pos.x, body.Pos.y+.5, body.Pos.z,
    .2) then
    --body.pos.x = body.Pos.x
  end
  --local v = BlockAtPos {body.Pos.x, body.pos.y, body.Pos.z}
  --if v then
  local ray = Plane:rayIntersection(
    body.Pos.x, body.Pos.y-1, body.Pos.z,
    0,1,0
    )

  local rayMargin = .1
  if ray and ray < 3+rayMargin and ray >= rayMargin then
    if body.pos.y >= body.Pos.y then
      body.air = math.max(body.air - dt*2, 0)
      body.gnd = 1
      --body.pos = body.Pos
      --body.Pos = (body.pos + body.Pos) * .5
      --body.pos.y = v[2]-2
      body.pos.y = body.pos.y-3-rayMargin+ray
      if xMove == 0 and zMove == 0 then
        --body.Pos:copy(body.pos)
      end
    end
    local cl = .2
    --body.Pos.y = math.max(body.pos.y-cl, math.min(body.pos.y+cl, body.Pos.y))
    body.Pos.y = body.pos.y
  end
  local raydir = vec {
    body.pos.x - body.Pos.x, 0, body.pos.z - body.Pos.z
  }
  raydir = raydir *(1/ -raydir)
  local ray, posx, posy, posz, nx, ny, nz = Plane:rayIntersection(
    body.Pos.x, body.Pos.y, body.Pos.z,
    vec.unpack(raydir)
    )

  if ray and ray <= 1 then
    body.pos.x = body.Pos.x + nx*(ray*.1)
    body.pos.z = body.Pos.z + nz*(ray*.1)
    body.Pos.x = body.pos.x
    body.Pos.z = body.pos.z
  end
  --if BlockAtPos {body.Pos.x, body.Pos.y, body.pos.z} then
  --if Plane:capsuleIntersection(
  --  body.Pos.x, body.Pos.y-.15, body.pos.z,
  --  body.Pos.x, body.Pos.y+.5,  body.pos.z,
  --  .2) == 0 then
  --  --body.pos.z = body.Pos.z
  --end
  if K.space then
    if body.gnd == 1 then
      body.pos = body.pos + {0,-10*dt,0}
      body.gnd = 0
    end
  end
  if K.r then
    body.pos = vec {0,-2,0}
  end
  body:applyS(dt)
end

local drawP, drawL = unpack(require 'scripts.drawMech')
local lg = love.graphics

function mech.draw()
  --drawP(body)
  lg.setColor(.7, .7, .7, 1)
  drawP(tummy, 1)
  drawP(chest, 1, {1,1,1,.1,50})
  drawP(mech.head)
  lg.setColor(.2, .2, .2, 1)
  drawP(hip1, 1)
  drawP(knee1, 1)
  drawP(foot1, 1)
  drawL(hip1, knee1)
  lg.setColor(.3, .3, .2, 1)
  drawP(shoulder1, 1)
  lg.setColor(0, 0, 0, 1)
  drawP(hip2, 1)
  drawP(knee2, 1)
  drawP(foot2, 1)
  drawL(hip2, knee2)
  lg.setColor(.2, .3, .3, 1)
  drawP(shoulder2, 1)
  lg.setColor(1, 1, 1, 1)

  drawL(body, { pos = body.pos + mech.forward * 10 })
  drawL(body, { pos = body.pos + mech.right * 10 })
  --drawL({ pos = knee1.right + knee1.pos }, knee1)
  --drawL({ pos = knee2.right + knee2.pos }, knee2)
  local p1 = knee1.pos
  local p2 = hip2.pos
  drawL({ pos = vec { 1, - -(p1 - p2), 0 } }, { pos = { 1, 0, 0 } })

  --lg.line(0, body.getFloor(0), Winw, body.getFloor(Winw))
  --lg.print(knee1.gnd .. "\n" .. knee2.gnd)
  lg.print(mul, 64, 32)
end

return mech
