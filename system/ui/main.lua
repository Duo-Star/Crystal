UI={}


--可以使用的重力属性
UI.gravity={
  ["begin"]=0, ["center"]=1,
  ["center_top"]=0, ["center_bottom"]=1
}


require "system.ui.Monxiv"
require "system.ui.ENText"


--[[
task(100,function()
  root_monxiv=Monxiv{
    p=Vector(1,1),size=Vector(Crystal.GRID_WIDTH , Crystal.GRID_HEIGHT),
    bgc=Vector(1),
    children={

      Monxiv{
        p=Vector(10,10),size=Vector(50, 50),
        bgc=Vector(0,1),--ui_debug=false,

        children={

          Monxiv{
            p=Vector(1,1),size=Vector(5, 5),
            bgc=Vector(0,0,1),ui_debug=false


          },
        
        },
      
      
      },

    },


  }

  Crystal.pixelBuffer=root_monxiv:uiUpdate()
end)

--]]


p1=Vector(20,10*sin(1))
p2=Vector(5,20)

drawLine=function(p1,p2)
  local p1,p2=p1:floor(),p2:floor()
  local dx=p2.x-p1.x
  local dy=p2.y-p1.y
  if abs(dx)>=abs(dy) then
    local k=dy/dx
    for x=p1.x,p2.x,mf.sgn(dx) do
      local _dy = mf.floor(k*(x-p1.x))
      setSinglePixelColor(x,p1.y+_dy,Crystal. palette.txt)
    end
   else
    local k=dx/dy
    for y=p1.y,p2.y,mf.sgn(dy) do
      local _dx = mf.floor(k*(y-p1.y))
      setSinglePixelColor(p1.x+_dx,y,Crystal. palette.txt)
    end
  end
end


--drawLine(p1,p2)

--drawLine(Vector(60,60),Vector(60,70))


clearAll=function()

  for x = 1, Crystal.GRID_WIDTH do
    for y = 1, Crystal.GRID_HEIGHT do
      Crystal.pixelBuffer[x][y] = Crystal. palette.bgc
    end
  end
end



-- 中点圆算法绘制空心圆 (Lua版)
function drawCircle(center, radius)
    local cx, cy = floor(center.x), floor(center.y)
local radius=floor(radius)
    local x = radius
    local y = 0
    local d = 1 - radius  -- 决策参数
    
    -- 绘制8个对称点
    local function setPixelPoints(x, y)
        -- 8个对称点坐标
        local points = {
            {cx + x, cy + y}, {cx - x, cy + y},
            {cx + x, cy - y}, {cx - x, cy - y},
            {cx + y, cy + x}, {cx - y, cy + x},
            {cx + y, cy - x}, {cx - y, cy - x}
        }
        -- 绘制每个点
        for _, p in ipairs(points) do
            setSinglePixelColor(p[1], p[2], Crystal.palette.txt)
        end
    end
    
    -- 初始点
    setPixelPoints(x, y)
    
    -- 主循环 (只计算1/8圆弧)
    while x >= y do
        y = y + 1
        
        -- 更新决策参数
        if d <= 0 then
            d = d + 2 * y + 1
        else
            x = x - 1
            d = d + 2 * (y - x) + 1
        end
        
        -- 绘制当前点
        setPixelPoints(x, y)
    end
end



--drawCircle(Vector(60,60),20)

