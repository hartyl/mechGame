Nodes = {
  {0,0,0},
  {16,-2,0},
  {22,-2,19},
  {51,-8,18},
  {49,-10,13},
  {39,-10,8},
  {56,-22,8},
  {55,-34,-8},
  {32,-10,-8},
  {18,-2,-8},
}
local drawP = unpack(require 'scripts.drawMech')
function DrawNodes()
  for i,self in next, Nodes do
    drawP({pos=self,size=1})
  end
end
function CopyNodes()
  local s = "{"
  for i,self in next, Nodes do
    self[1] = math.floor(self[1]+.5)
    self[2] = math.floor(self[2]+.5)
    self[3] = math.floor(self[3]+.5)
    s = s .. "\n  {" .. table.concat(self,",") .. "},"
  end
  s = s .. "\n}"
  love.system.setClipboardText(s)
end
