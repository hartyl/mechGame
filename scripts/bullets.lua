function BulletDestroy(bullets, i)
  bullets[i] = bullets[#bullets]
  bullets[#bullets] = nil
end

function BulletsUpdate(bullets,dt)
  for i,v in next, bullets do
    if v.desacc then
      v.Pos = (v.Pos*v.desacc + v.pos*(1-v.desacc))
      if -(v.Pos - v.pos) < 2^-3 then
        BulletDestroy(bullets,i)
        goto restart
      end
    end
    v:applyS(dt)
    ::restart::
  end
end

local drawP, drawL = unpack(require 'scripts.drawMech')
function BulletsDraw(bullets)
  for i=#bullets,1,-1 do
    local v = bullets[i]
    drawP(v, _, 10)
  end
  love.graphics.setShader()
end

local newPart = require 'scripts.part'
function NewBullet(bullets,pos)
  local b = newPart(pos, 1)
  bullets[#bullets+1] = b
  return b
end

