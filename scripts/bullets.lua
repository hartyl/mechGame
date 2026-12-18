function BulletDestroy(bullets, i)
  bullets[i] = bullets[#bullets]
  bullets[#bullets] = nil
end

function BulletsUpdate(bullets,dt)
  for i,v in next, bullets do
    if v.desacc then
      local desacc = v.desacc
      v.Pos = (v.Pos*desacc + v.pos*(1-desacc))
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
function BulletsDraw(bullets, light)
  for i=#bullets,1,-1 do
    local v = bullets[i]
    drawP(v, _, light)
  end
end

local newPart = require 'scripts.part'
function NewBullet(bullets,pos, desacc)
  local b = newPart(pos, .25)
  b.desacc = desacc or .95
  bullets[#bullets+1] = b
  return b
end
