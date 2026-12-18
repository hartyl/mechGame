local g3d = require "g3d"

-- TODO:
-- on-the-fly stepDownSize calculation based on normal vector of triangle
-- mario 64 style sub-frames for more precise collision checking

local function getSign(number)
  return (number > 0 and 1) or (number < 0 and -1) or 0
end

local function round(number)
  if number then
    return math.floor(number * 1000 + 0.5) / 1000
  end
  return "nil"
end

local Player = {}
Player.__index = Player

function Player:new(x, y, z)
  local self = setmetatable({}, Player)
  local vectorMeta = {
  }
  self.position = g3d.vector{ x, y, z }
  self.speed = g3d.vector{ 0, 0, 0 }
  self.lastSpeed = setmetatable({ 0, 0, 0 }, vectorMeta)
  self.normal = setmetatable({ 0, 1, 0 }, vectorMeta)
  self.radius = 0.2
  self.onGround = 0
  self.stepDownSize = 0.075
  self.collisionModels = {}
  self.release = 0

  return self
end

function Player:addCollisionModel(model)
  table.insert(self.collisionModels, model)
  return model
end

-- collide against all models in my collision list
-- and return the collision against the closest one
function Player:collisionTest(mx, my, mz)
  local bestLength, bx, by, bz, bnx, bny, bnz, objectName

  for i = #self.collisionModels, 1, -1 do
    local model = self.collisionModels[i]
    local len, x, y, z, nx, ny, nz, oN = model:sphereIntersection(
      --self.position[1] + mx,
      --self.position[2] + my - 0.15,
      --self.position[3] + mz,
      self.position[1] + mx,
      self.position[2] + my + 0.10,
      self.position[3] + mz,
      0.2
    )

    if len and (not bestLength or len < bestLength) then
      bestLength, bx, by, bz, bnx, bny, bnz, objectName = len, x, y, z, nx, ny, nz, oN
    end
  end

  return bestLength, bx, by, bz, bnx, bny, bnz, objectName
end

function Player:moveAndSlide(mx, my, mz)
  local len, x, y, z, nx, ny, nz, objectName = self:collisionTest(mx, my, mz)
  LOL =  objectName
  if objectName == "Danger" then
    self.position[1] = 0
    self.position[2] = -1
    self.position[3] = 0
    return 0,0,0, nx, ny, nz
  end

  self.position[1] = self.position[1] + mx
  self.position[2] = self.position[2] + my
  self.position[3] = self.position[3] + mz

  local ignoreSlopes = ny and ny < -0.7

  if len then
    local speedLength = (mx ^ 2 + my ^ 2 + mz ^ 2) ^ .5

    if speedLength > 0 then
      local xNorm, yNorm, zNorm = mx / speedLength, my / speedLength, mz / speedLength
      local dot = xNorm * nx + yNorm * ny + zNorm * nz
      local xPush, yPush, zPush = nx * dot, ny * dot, nz * dot

      -- modify output vector based on normal
      my = (yNorm - yPush) * speedLength
      if ignoreSlopes then my = 0 end

      if not ignoreSlopes then
        mx = (xNorm - xPush) * speedLength
        mz = (zNorm - zPush) * speedLength
      end
    end

    -- rejections
    self.position[2] = self.position[2] - ny * (len - self.radius)

    if not ignoreSlopes then
      self.position[1] = self.position[1] - nx * (len - self.radius)
      self.position[3] = self.position[3] - nz * (len - self.radius)
    end
  end

  return mx, my, mz, nx, ny, nz
end

function Player:update(dt)
  self.collisionModels[1] = getPlane(self.position)
  -- collect inputs
  local moveX, moveY = 0, 0
  local speed = 0.015 * 60
  local friction = 0.75
  local gravity = 0.005 * 60
  local jump = .12 * 60
  local maxFallSpeed = 0.2

  -- friction
  self.speed[1] = self.speed[1] * friction
  self.speed[3] = self.speed[3] * friction



  -- do some trigonometry on the inputs to make movement relative to camera's direction
  -- also to make the player not move faster in diagonal directions

  local nx, ny, nz

  -- wall movement and collision check
  accumulate = accumulate or 0
  accumulate = accumulate + dt
    accumulate = 1
  if accumulate > 1/30 then
  -- gravity
  self.speed[2] = math.min(math.max(-maxFallSpeed, self.speed[2] + gravity * dt), maxFallSpeed)
  moveY = - (K.w and 1 or 0) + (K.s and 1 or 0)
  moveX = - (K.a and 1 or 0) + (K.d and 1 or 0)
    if K.r then self.position = {0,-1,0} end
    if K.space and self.onGround>0 then
      self.speed[2] = self.speed[2] - jump * dt
      self.onGround = 0
    end
  if moveX ~= 0 or moveY ~= 0 then
    local angle = math.atan2(-moveX, -moveY)
    local direction = -g3d.camera.getDirectionPitch()
    local speed = speed * (K.lshift and .25 or K.lctrl and 2 or 1)
    local directionX, directionZ = math.cos(direction + angle) * speed * dt, math.sin(direction + angle + math.pi) * speed * dt

    self.speed[1] = self.speed[1] + directionX
    self.speed[3] = self.speed[3] + directionZ
  end
  self.speed[1], self.speed[2], self.speed[3], nx, ny, nz = self:moveAndSlide(self.speed[1], self.speed[2], self.speed [3])
  -- ground check
  self.onGround = (ny and ny < -0.7) and 1 or self.onGround - dt
    accumulate = 0
  end

  for i = 1, 3 do
    self.lastSpeed[i] = self.speed[i]
    Mech.body.pos[i] = self.position[i]
  end
end

return Player
