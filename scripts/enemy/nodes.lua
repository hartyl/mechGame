require 'scripts.loveAStar.astar_good'
local drawP, drawL = unpack(require 'scripts.drawMech')
local vec = require'g3d'.vector
function DrawNodes()
  love.graphics.setColor(.2,.2,2,1)
  drawP{pos=Nodes[ClosestNode], size=3}
  love.graphics.setColor(.1,.1,1,1)
  for _,self in next, Nodes do
    drawP({pos=self,size=1})
  end
end
local NODENEXUSMAXDIST = 10
  NodeOccupier = {}
function CalculateNodeNexii()
  NodeNexii = {}
  NodeDist = {}
  NodeOccupier = {}
  for i=#Nodes, 1, -1 do
    NodeNexii[i] = {}
    NodeDist[i] = {}
  end
  for i=#Nodes, 2, -1 do
    local node1 = vec{vec.unpack(Nodes[i])}
    for j=i-1, 1, -1 do
      local node2 = Nodes[j]
      local dist = -(node1-node2)
      if dist < NODENEXUSMAXDIST then
        local ray = Plane:rayIntersection(vec.unpackD(node1, (node2-node1)*(1/dist)))
        if not ray or ray > dist then
          --NodeNexii[i] = NodeNexii[i] or {}
          --NodeDist[i] = NodeDist[i] or {}
          --NodeNexii[j] = NodeNexii[j] or {}
          --NodeDist[j] = NodeDist[j] or {}
          table.insert(NodeNexii[i], j)
          table.insert(NodeNexii[j], i)
          table.insert(NodeDist[i], dist)
          table.insert(NodeDist[j], dist)
        end
      end
    end
  end
end
function DrawNodeNexii()
  if K.o then
    NODENEXUSMAXDIST = NODENEXUSMAXDIST + 1
    CalculateNodeNexii()
  end
  if K.l then
    NODENEXUSMAXDIST = NODENEXUSMAXDIST - 1
    CalculateNodeNexii()
  end
  love.graphics.setColor(.1,.1,.1,.5)
  for i,v in next, NodeNexii do
    for _,b in next, v do
      local node1, node2 = Nodes[i], Nodes[b]
      assert(node1, node2)
      assert(node2, node1)
      drawL(node1, node2)
    end
  end
end
function CopyNodes()
  local s = "Nodes = {"
  for _,self in next, Nodes do
    self[1] = math.floor(self[1]+.5)
    self[2] = math.floor(self[2]+.5)
    self[3] = math.floor(self[3]+.5)
    s = s .. "\n  {" .. table.concat(self,",") .. "},"
  end
  s = s .. "\n}"
  s = s .. "\nEnemies = {}"
  s = s .. "\nDoors = {\n"
  for i,self in next, Doors do
    self[1] = math.floor(self[1]*10+.5)/10
    self[2] = math.floor(self[2]*10+.5)/10
    self[3] = math.floor(self[3]*10+.5)/10
    s = s .. "  " .. i .. " = {" .. table.concat(self,",") .. "},\n"
  end
  s = s .. "}"
  love.system.setClipboardText(s)
end

---A*
---@param start integer
---@param fin integer
function GetNodePath(start, fin)
  local finvec = vec{vec.unpack(Nodes[fin])}
  local map = {}
  --LOL = ""
  for i,v in next, NodeNexii do
    local d = NodeDist[i]
    table.insert(map,
      newNode(i, -(finvec - Nodes[i]), v, d)
    )
    local s = ""
    for i=1,#d do
      s = s .. math.floor(d[i]) .. ","
    end
  end
    --LOL = LOL .. table.concat({i, math.floor(-(finvec - Nodes[i])), table.concat(v,","), s}, ";") .. "\n"
  --LOL = NODENEXUSMAXDIST
  --LOL = LOL .. "...."
  if #map == 0 then
    return {}
  end
 local e, p = pcall(startPathing,map, fin, start)
  if e then
    return p
  else
    --LOL = LOL .. "\n" .. p
    return {}
  end
end
