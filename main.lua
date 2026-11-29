local lg = love.graphics
Timer = 0
Winw, Winh = lg.getDimensions()
K = {}
local g3d = require 'g3d'
local mech = require 'mech'
Mech = mech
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
lg.setDefaultFilter("nearest", "nearest")
Plane = g3d.newModel("assets/wavefront/map.obj", "assets/tileset.png", nil, nil, nil, 1, nil, nil, {v=1})
--plane:setTranslation(-50, 0, -50)
Plane:setScale(4,-4,4)

LOL = 0

local camera = g3d.camera
camera.updateGameProjection()
camera.lookAt(0,-1,3,0,-1,4)
require 'scripts.bullets'
goodBullets = {}
badBullets = {}
local newEnemy = require 'scripts.enemy.basic'
Enemies = {newEnemy{0,0,0}}

local function gameplayUpdate(dt)
  Timer = Timer + dt
  mech.update(dt)
  BulletsUpdate(goodBullets,dt)
  BulletsUpdate(badBullets,dt)
  g3d.camera.firstPersonMovement(dt)
  EnemyMove(Enemies, dt)
end

function love.update(dt)
  gameplayUpdate(dt)
  if K.m1 then
    K.m1 = K.m1 + 1
  end
  if K.m2 then
    K.m2 = K.m2 + 1
  end
  if K.m3 then
    K.m3 = K.m3 + 1
  end
  if K.mw then
    K.mw = nil
  end
end

Scale = 4
local can = lg.newCanvas(Winw/Scale,Winh/Scale,{msaa=0})
can:setFilter("nearest","nearest")
lg.setDefaultFilter("linear","linear",8)
local function gameplayDraw()
  lg.setCanvas{can, depth=true, stencil=true}
  lg.clear()
  camera.position:copy(camera.position + (mech.body.pos - mech.forward * 2 - camera.position) * .01)
  camera.position.y = mech.body.pos.y - ((mech.body.pos.x-camera.position.x)^2+(mech.body.pos.z-camera.position.z)^2)^.5*.5
  local ray, posx, posy, posz, nx, ny, nz = Plane:rayIntersection(
    g3d.vector.unpackD(mech.body.Pos,camera.position-mech.body.Pos)
    )
  if ray and ray < 1.0 then
    local n = .0
    camera.position:copy{posx+nx*n, posy+ny*n, posz+nz*n}
  end
  lg.setColor(.5,.5,.5,1)
  --plane:draw()
  Plane:draw()
  lg.setColor(1,1,1,1)
  BulletsDraw(goodBullets, {1,1,1,.5,10})
  lg.setColor(1,.5,.5,1)
  BulletsDraw(badBullets, {1,.2,.2,.3,10})
  lg.setColor(1,.2,.2,1)
  EnemyDraw(Enemies)
  DrawLights()
  DrawShadows()
  love.graphics.setColor(.1,.1,1,1)
  DrawNodes()
  mech.draw()
  --plains.draw()
  lg.setCanvas()
  lg.setShader()
  lg.draw(can, 0, Winh, 0, Scale, -Scale)
  lg.setColor(1,1,1,1)
  lg.print(love.timer.getFPS(), 64,64)
  --lg.print(camera.position.x .. "\n" .. camera.position.y .. "\n" .. camera.position.z)
  lg.print(LOL or "")
end
function love.draw()
  gameplayDraw()
end

local vec = require 'g3d'.vector

function love.mousemoved(_, _, dx, dy)
  camera.firstPersonLook(dx, dy, true)
  local dir,pit = camera.getDirectionPitch()
  mech.forward:set(math.cos(dir),0, math.sin(dir))
  mech.right:set(-math.sin(dir),0, math.cos(dir))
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

function love.mousepressed(x,y,b,t,p)
  K["m" .. b] = 1
end
function love.mousereleased(x,y,b,t,p)
  K["m" .. b] = nil
end
function love.wheelmoved(_,y)
  K["mw"] = y > 0 and 1 or -1
end
