local newPart = require 'scripts.part'
require 'scripts.enemy.nodes'
local vec = require 'g3d'.vector

function EnemyMove(enemy, dt)
  for _,self in next, enemy do
    if self.cooldown <= 0 then
      if (self.objective == 3 and self.Pos.y < self.pos.y) or (self.objective ~= 3 and -(self.pos - Mech.body.pos) < self.range*10) then
        self.cooldown = 1
        local b = NewBullet(badBullets, self.pos)
        local d = self.pos - Mech.body.pos
        b.Pos = self.pos + d * (self.range*25*dt/-d)
        b.desacc = .98
      end
    else
      self.cooldown = self.cooldown - dt
    end
    if K.g then
      self.pos:copy(Nodes[self.lastNode])
    end
    local objective = self.objective
    if self.objective == 4 then
      if -(self.pos - Nodes[Mech.targets[4]]) > -(self.pos - Nodes[Mech.targets[1]]) then
        objective = 4
      else
        objective = 1
      end
    end
    if self.target ~= Mech.targets[objective] then
      self.target = Mech.targets[objective]
      self.path = GetNodePath(self.path[self.current] and self.path[self.current].pathLoc or self.lastNode, self.target)
      self.current = 1
      local a = self.path
        s = ""
      for j=1, #a do
        for i, v in next,a[j] do
          s = s .. i .. ";" .. tostring(v) .. "\n"
        end
        s = s .. "\n"
      end
      --LOL = #a
    end
    if self.panic > 3 then
      self.pos:copy(Nodes[(self.path[self.current] or {pathLoc = 1}).pathLoc])
      self.Pos:copy(self.pos)
    end
    if #self.path > 0 then
      local distToNode = -(Nodes[self.path[self.current].pathLoc]-self.pos)
      if distToNode<3 then
        if self.objective == 3 then
          self.pos.y = self.pos.y -2*dt
        end
        self.current = self.current+1
        if not self.path[self.current] then
          self.current = self.current -1
        end
        --LOL = self.current
        self.panic = 0
      else
        self.panic = self.panic+dt
      end
      NodeOccupier[self.lastNode] = nil
      self.lastNode = self.path[self.current].pathLoc
      NodeOccupier[self.lastNode] = self
    end
    local n = Nodes[self.lastNode]
    local K = {
      left = n[3]>self.pos.z,
      right = n[3]<self.pos.z,
      up = n[1]<self.pos.x,
      down = n[1]>self.pos.x,
    }
    self.Pos.x = self.Pos.x-(self.Pos.x - self.pos.x)/30
    self.Pos.z = self.Pos.z-(self.Pos.z - self.pos.z)/30
    local spd = self.speed
    self.pos.x = self.pos.x + ((K.up   and -spd or 0) + (K.down and spd or 0))*dt
    self.pos.z = self.pos.z + ((K.left and spd or 0) + (K.right and -spd or 0))*dt
    --self.pos.y = self.pos.y + 1*dt
    self:applyG(dt, .1)
    local raydir = vec {
      self.pos.x - self.Pos.x, 0, self.pos.z - self.Pos.z
    }
    if -raydir > 0 then
      raydir = raydir * (1/-raydir)
      local ray, posx, posy, posz, nx, ny, nz = Plane:rayIntersection(
        vec.unpackD(self.Pos,self.Pos + raydir)
      )
      if ray and ray <= .1 then
        self.pos:copy( self.Pos + {nx*.1, - ny*.1, nz*.1})
      end
    end
    for _, bullet in next, goodBullets do
      local radius = 2
      if bullet.pos.x > self.pos.x-radius and
         bullet.pos.x < self.pos.x+radius and
        bullet.pos.y > self.pos.y-radius*2 and
        bullet.pos.y < self.pos.y+radius*2 and
         bullet.pos.z > self.pos.z-radius and
         bullet.pos.z < self.pos.z+radius then
        self.Pos.x = self.Pos.x+(bullet.Pos.x-bullet.pos.x)*.2
        self.Pos.y = self.Pos.y+(bullet.Pos.y-bullet.pos.y)*.2
        self.Pos.z = self.Pos.z+(bullet.Pos.z-bullet.pos.z)*.2
        BulletDestroy(goodBullets, _)
        self.hp = self.hp - 1
        if self.hp <= 0 then
          Enemies[self.index] = Enemies[#Enemies]
          Enemies[self.index].index = self.index
          Enemies[#Enemies] = nil
        end
        --LOL = self.hp
      end
    end
    self:applyS(dt)
  end
end

local drawP, drawL = unpack(require 'scripts.drawMech')
function EnemyDraw(enemy)
  for i=#enemy,1,-1 do
    local v = enemy[i]
    drawP(v, _, {1, .3, .3, .1, 10})
    --love.graphics.setColor(.1,.1,.1,1)
    --drawP({pos=Nodes[v.path[v.current] and v.path[v.current].pathLoc or 1],size=2})
  end
end

return function (pos, speed, objective, range)
  local self = newPart(pos, 1)
  self.path = {}
  self.current = 1
  --TODO pick nearest Node to self
  local dist = math.huge
  for i,node in next, Nodes do
    local d2 = -(self.pos - node)
    if d2 < dist then
      dist = d2
      self.lastNode = i
      NodeOccupier[self.lastNode] = self
    end
  end
  self.panic = 0
  self.objective = objective
  self.speed = speed
  self.index = #Enemies+1
  self.hp = 3
  self.range = range
  Enemies[self.index] = self
  self.cooldown = 0
  return self
end
