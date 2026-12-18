ClosestNode = 1
mx, my = 0, 0
b = false
local vec = require 'g3d'.vector
--local col = require 'g3d'.collisions
local cam = require 'g3d'.camera
local newPart = require 'scripts.part'
--local bullets = require 'scripts.bullets'
local s = 1 / 8
local hipLen = .3 * s
local mech = {
  body = newPart({ 0, 0, 0 }, 2 * s),
  hip1 = newPart({ 8, 0, 0 }, .25 * s),
  hip2 = newPart({ -8, 0, 0 }, .25 * s),
  knee1 = newPart({ 0, -2, 0 }, .25 * s, .9),
  knee2 = newPart({ 0, -2, 0 }, .25 * s, .9),
  foot1 = newPart({ 0, -2, 0 }, .25 * s, .9),
  foot2 = newPart({ 0, -2, 0 }, .25 * s, .9),
  tummy = newPart({ 0, -1, 0 }, .15 * s),
  chest = newPart({ 0, 1, 0 }, hipLen * .5 * .6),
  shoulder1 = newPart({ 0, 1, 0 }, .15 * s),
  shoulder2 = newPart({ 0, 1, 0 }, .15 * s),
  head = newPart({ 0, 1, 0 }, .25 * s),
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
mech.up = vec { 0, -1, 0 }
tummy.len = hipLen
chest.len = hipLen * .5
mech.head.len = hipLen * .5

local shoulderLen = .6
local walking = require 'scripts.animation' "animations/Walking.obj"
local crouchWalking = require 'scripts.animation' "animations/Crouch Walking.obj"
local shooting = require 'scripts.animation' "animations/Shooting.obj"
local stopWalking = require 'scripts.animation' "animations/Stop Walking.obj"
local sliding = require 'scripts.animation' "animations/Sliding.obj"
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
  if (xMove ~= 0 or zMove ~= 0) then
    if K.lctrl then
      fcurves = run
    else
      fcurves = walking
    end
  end
  if K.lshift then
    fcurves = crouchWalking
  end
  if iframe >= #fcurves.Middle["Hips"] then
    frame = 1
    iframe = 0
    if fcurves == walking or fcurves == run or fcurves == crouchWalking or fcurves == shooting then
      if fcurves ~= crouchWalking then
        if not (xMove ~= 0 or zMove ~= 0) then
          fcurves = stopWalking
        end
        mirror = not mirror
      elseif not K.lshift then
          fcurves = stopWalking
      elseif not (xMove ~= 0 or zMove ~= 0) then
        frame = #fcurves.Middle["Hips"] - 1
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
        iframe = Lastiframe + 1
        assert(fcurves[pos][s][iframe], table.concat({ pos, s, iframe, Lastiframe or "" }, "; "))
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
    r = self.last * (1 - pf) + self.next * pf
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
  body.pos = (body.pos + (mech.forward * zMove + mech.right * xMove) * dt * (K.lctrl and .3 or .1)) * control +
  vec { body.Pos.x, body.pos.y, body.Pos.z } * (1 - control)
  if xMove ~= 0 or zMove ~= 0 then
    body:applyG(dt, .01)
    --body.pos = (body.pos*(1-body.gnd) + vec {body.Pos.x, body.pos.y, body.Pos.z}*(body.gnd))
  else
    body:applyG(dt)
  end
  Player.release = Player.release or 0
  if not K.m1 and Player.release > 0 then
    local _, p = cam.getDirectionPitch()
    local b = NewBullet(goodBullets, body.pos)
    local a = math.pi/4
    if p > a then
      b.Pos = Player.position + mech.up * .5
    elseif p > -a then
      b.Pos = Player.position - mech.forward * .5
    else
      b.Pos = Player.position - mech.up * .5
    end
    local mult = math.min(1, Player.release /5* dt)
    b.size = b.size * (mult+1)
    Player.speed:set(vec.add(vec.unpackD(Player.speed,(b.Pos-b.pos)*mult)))
    Player.speed.y = math.max(-.2,Player.speed.y)
    b.desacc = .995
  end
  Player.release = K.m1
  if K.mw == 1 then
    local b = NewBullet(badBullets, cam.position)
    b.Pos = cam.position - mech.forward * 1
    --b.Pos = cam.position
    b.desacc = .995
  end
  if K.m2 == 1 then
    Nodes[#Nodes + 1] = { vec.unpack(body.pos + { 0, 1, 0 }) }
    CalculateNodeNexii()
  end
  local minDist = math.huge
  mech.targets = mech.targets or {}
  for i, node in next, Nodes do
    local dist = -(body.pos - node)
    if dist < minDist then
      minDist = dist
      mech.targets[1] = i
      ClosestNode = i
    end
  end
  minDist = math.huge
  for i, node in next, Nodes do
    local dist = -(body.pos - mech.forward * 10 - node)
    if dist < minDist then
      minDist = dist
      mech.targets[2] = i
    end
  end
  if -(body.Pos - body.pos) > 0 then
    minDist = math.huge
    for i, node in next, Nodes do
      local dist = -(body.pos - (body.Pos - body.pos) * 100 - node)
      if dist < minDist then
        minDist = dist
        mech.targets[3] = i
      end
    end
  end
  minDist = 0
  for i, node in next, Nodes do
    local dist = -(body.pos - node)
    if dist > minDist then
      minDist = dist
      mech.targets[4] = i
    end
  end
  if K.m3 then
    Nodes[ClosestNode] = { vec.unpack(body.pos + { 0, 1, 0 }) }
    CalculateNodeNexii()
  end
  if K.c and K.lctrl then
    CopyNodes()
  end
  for i, v in next, badBullets do
    if -(v.pos - body.pos) < 1 then
      if Shield and -(v.Pos - (body.pos + mech.forward)) <
          -(v.Pos - (body.pos - mech.forward)) then
        body.pos = body.pos + (v.pos - v.Pos) * .4
        v.Pos = v.pos - (v.Pos - v.pos)
      else
        LOL = LOL + 1
        if LOL > 10 then
          mech.body.pos = vec { 0, 0, 0 }
          mech.body.Pos = vec { 0, 0, 0 }
          LOL = 0
        end
        BulletDestroy(badBullets, i)
      end
    end
  end
  local raydir = vec {
    body.pos.x - body.Pos.x, 0, body.pos.z - body.Pos.z
  }
  local raydist = -raydir
  if raydist > 0 then
    raydir = raydir * (1 / raydist)
    local Plane = getPlane(body.Pos)
    --local ray, posx, posy, posz, nx, ny, nz = Plane:rayIntersection(
    --  body.Pos.x, body.Pos.y, body.Pos.z,
    --  vec.unpack(raydir)
    --)

    if ray and ray <= .1 + raydist then
      body.pos.x = body.Pos.x + nx * (ray * (0.1 + raydist))
      body.pos.z = body.Pos.z + nz * (ray * (0.1 + raydist))
      --body.Pos.x = body.pos.x
      --body.Pos.z = body.pos.z
    end
  end
  --if BlockAtPos {body.Pos.x, body.Pos.y, body.pos.z} then
  --if Plane:capsuleIntersection(
  --  body.Pos.x, body.Pos.y-.15, body.pos.z,
  --  body.Pos.x, body.Pos.y+.5,  body.pos.z,
  --  .2) == 0 then
  --  --body.pos.z = body.Pos.z
  --end
  if K.space then
    --if body.gnd > .5 then
    --  body.pos = body.pos + { 0, -3 * dt, 0 }
    --  body.gnd = 0
    --end
  else
    Player.speed.y = Player.speed.y + .5 * dt
  end
  if K.r then
    --body.pos = vec { 0, -2, 0 }
    LOL = 0
  end
  if K.f then
    Player.speed.y = Player.speed.y - .3 * dt
  end
  if K.e == 1 then
    --TODO take this somewhere
    local nearestDoor = ""
    local doorDist = math.huge
    for i,v in next, Doors do
      if -(body.pos-v)<doorDist then
        doorDist = -(body.pos-v)
        nearestDoor = i
      end
    end
    Doors = {}
    local levelName = LevelName
    LoadLevel(nearestDoor:sub(2))
    local foundDoor = false
    local lol = ""
    local lal = 0
    for i, door in next, Doors do
      lol = lol .. "\n i:" .. i
      lol = lol .. "\n v:" .. table.concat(door, ",")
      lal = lal + 1
      if i:sub(2) == levelName then
        Player.position = {vec.unpack(door)}
        body.pos:copy(door)
        body.Pos:copy(door)
        foundDoor = true
        break
      end
    end
    assert(foundDoor, [[Door not found;
    levelName: ]] .. levelName .. " LevelName: " .. LevelName .. " nearestDoor: " .. nearestDoor
      .. "\n lol: ".. lol
      .. "\n lal: ".. lal
    )
  end
  body:applyS(dt)
end

local drawP, drawL = unpack(require 'scripts.drawMech')
local lg = love.graphics

function mech.draw()
  --drawP(body)
  lg.setColor(.7, .7, .7, 1)
  drawP(tummy, .1, { 1, 1, 1, .2, 50 })
  drawP(chest, .1, { 1, 1, 1, .2, 50 })
  drawP(mech.head)
  lg.setColor(.2, .2, .2, 1)
  drawP(hip1, .1)
  drawP(knee1, .1)
  drawP(foot1, .1)
  --drawL(hip1.pos, knee1.pos)
  lg.setColor(.3, .3, .2, 1)
  drawP(shoulder1, 1)
  lg.setColor(0, 0, 0, 1)
  drawP(hip2, .1)
  drawP(knee2, .1)
  drawP(foot2, .1)
  --drawL(hip2.pos, knee2.pos)
  lg.setColor(.2, .3, .3, 1)
  drawP(shoulder2, .1)
  lg.setColor(1, 1, 1, 1)

  --drawL(body.pos, body.pos + mech.forward * 10)
  --drawL(body.pos, body.pos + mech.right * 10)
  --drawL({ pos = knee1.right + knee1.pos }, knee1)
  --drawL({ pos = knee2.right + knee2.pos }, knee2)
  local p1 = knee1.pos
  local p2 = hip2.pos
  --drawL({ 1, - -(p1 - p2), 0 }, { 1, 0, 0 })

  --lg.line(0, body.getFloor(0), Winw, body.getFloor(Winw))
  --lg.print(knee1.gnd .. "\n" .. knee2.gnd)
  lg.print(mul, 64, 32)
end

return mech
