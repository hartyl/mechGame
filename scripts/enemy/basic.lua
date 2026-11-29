local newPart = require 'scripts.part'
require 'scripts.enemy.nodes'
local vec = require 'g3d'.vector

local iTimer = Timer

function EnemyMove(enemy, dt)
  if iTimer < math.floor(Timer) then
    iTimer = math.floor(Timer)
    for _,v in next, enemy do
      local b = NewBullet(badBullets, v.pos)
      local d = v.pos - Mech.body.pos
      b.Pos = v.pos + d * (100*dt/-d)
    end
  end
  for i,self in next, enemy do
    if K.e then
      self.pos:set(0,0,0)
      self.current = 1
    end
    self.current = self.current or 1
    if -(Nodes[self.current]-self.pos)<1 then
      self.current = self.current+1
      if not Nodes[self.current] then
        self.current = 1
      end
    end
    local n = Nodes[self.current]
    local K = {
      left = n[3]>self.pos.z,
      right = n[3]<self.pos.z,
      up = n[1]<self.pos.x,
      down = n[1]>self.pos.x,
    }
    self.Pos.x = self.Pos.x-(self.Pos.x - self.pos.x)/20
    self.Pos.z = self.Pos.z-(self.Pos.z - self.pos.z)/20
    local spd = .5
    self.pos.x = self.pos.x + ((K.up   and -spd or 0) + (K.down and spd or 0))*dt
    self.pos.z = self.pos.z + ((K.left and spd or 0) + (K.right and -spd or 0))*dt
    self.pos.y = self.pos.y + 1*dt
    local raydir = vec {
      self.pos.x - self.Pos.x, 0, self.pos.z - self.Pos.z
    }
    local ray, posx, posy, posz, nx, ny, nz = Plane:rayIntersection(
      self.Pos.x, self.Pos.y, self.Pos.z,
      vec.unpack(raydir)
    )
    if ray and ray <= 1 then
      self.pos:set(posx + nx*.1, posy - ny*.1, posz + nz*.1)
    end
    local ray = Plane:rayIntersection(
      self.Pos.x, self.Pos.y-1, self.Pos.z,
      0,1,0
      )
    local rayMargin = .1
    if ray and ray < 3+rayMargin and ray >= rayMargin then
      if self.pos.y >= self.Pos.y then
        self.pos.y = self.pos.y-3-rayMargin+ray
      end
      self.Pos.y = self.pos.y
    --if ny > 0 then
    --  local minD = math.huge
    --  for _,node in next, Nodes do
    --    local nodeD = -(v.pos-node)
    --    if nodeD < minD then
    --      v.lastSafe = node
    --      minD = nodeD
    --    end
    --  end
    --end
    end

    for _, bullet in next, goodBullets do
      local radius = 2
      if bullet.pos.x > self.pos.x-radius and
         bullet.pos.x < self.pos.x+radius and
        bullet.pos.y > self.pos.y-radius and
        bullet.pos.y < self.pos.y+radius and
         bullet.pos.z > self.pos.z-radius and
         bullet.pos.z < self.pos.z+radius then
        self.Pos.x = self.Pos.x+(bullet.Pos.x-bullet.pos.x)*.2
        self.Pos.y = self.Pos.y+(bullet.Pos.y-bullet.pos.y)*.2
        self.Pos.z = self.Pos.z+(bullet.Pos.z-bullet.pos.z)*.2
        BulletDestroy(goodBullets, _)
        LOL = LOL + 1
      end
    end
    self:applyS(dt)
  end
end

local drawP, drawL = unpack(require 'scripts.drawMech')
function EnemyDraw(enemy)
  for i=#enemy,1,-1 do
    local v = enemy[i]
    drawP(v, _, {1, .3, .3, .3, 10})
    love.graphics.setColor(.1,.1,.1,1)
    drawP({pos=Nodes[v.current],size=2})
  end
end

return function (pos)
  return newPart(pos, 1)
end
