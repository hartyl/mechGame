local lg = love.graphics
Winw, Winh = lg.getDimensions()
K = {}
local g3d = require 'g3d'
local mech = require 'mech'
--local plains = require 'plains'
local m = {
  {-1,0,-1},
  {-1,0,1},
  {1,0,-1},
  {-1,0,1},
  {1,0,1},
  {1,0,-1},
}
local plane = g3d.newModel(m)
plane:setScale(100)
local plane2 = g3d.newModel(m)
--plane:setTranslation(-50, 0, -50)
plane2:setRotation(math.pi/2,0,0)
plane2:setTranslation(-2, 2,5)
plane2:setScale(10,10,10)

LOL = 0

local camera = g3d.camera
camera.updateGameProjection()
camera.lookAt(0,-1,3,0,-1,4)
function love.update(dt)
  mech.update(dt)
  g3d.camera.firstPersonMovement(dt)
end

Scale = 4
local can = lg.newCanvas(Winw/Scale,Winh/Scale,{msaa=0})
can:setFilter("nearest","nearest")
lg.setDefaultFilter("linear","linear",8)
function love.draw()
  lg.setCanvas{can, depth=true, stencil=true}
  lg.clear()
  camera.position:copy(camera.position + (mech.body.pos - mech.forward * 2 - camera.position) * .01)
  lg.setColor(.5,.5,.5,1)
  plane:draw()
  lg.setColor(1,1,1,1)
  plane2:draw()
  mech.draw()
  --plains.draw()
  --DrawShadows()
  lg.setCanvas()
  lg.draw(can, 0, Winh, 0, Scale, -Scale)
  lg.setColor(1,1,1,1)
  lg.setShader()
  lg.print(love.timer.getFPS(), 64,64)
  --lg.print(camera.position.x .. "\n" .. camera.position.y .. "\n" .. camera.position.z)
  lg.print(mech.foot1.pos.y .. "\n" .. mech.foot1.pos.y .. "\n" .. camera.position.z)
end

local vec = require 'g3d'.vector

function love.mousemoved(_, _, dx, dy)
  camera.firstPersonLook(dx, dy, true)
  local dir,pit = camera.getDirectionPitch()
  mech.forward:set(math.cos(dir),0, math.sin(dir))
  mech.right:set(math.sin(dir),0, math.cos(dir))
  if love.mouse.isDown(1) then
    mech.tummy.pos = mech.tummy.pos + vec{dx/10,0,dy/10}
  end
end

function love.keypressed(k)
  K[k] = k == "escape" and love.event.quit() or true
  if k == "x" then
    local exp = mech.body.pos + {math.random()*2-1,math.random()*2-1,math.random()*2-1}
    for i,v in next, mech do
      if type(v) == "table" and v.pos then
        v:push({pos = vec{vec.unpack(exp)}}, 1, .8)
      end
    end
  end
end

function love.keyreleased(k)
  K[k] = false
end
