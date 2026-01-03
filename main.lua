require "model.util"
mf=import "model.MathForest.main"


import "android.media.MediaPlayer"
import "android.view.TextureView"
import "android.graphics.SurfaceTexture"
import "android.graphics.Bitmap"
import "android.graphics.Canvas"
import "android.os.Handler"


import "gl"
import "android.opengl.*"


res=import "resLoader"
import "layout"

activity.getWindow().setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_ADJUST_PAN);
-- 在文件开头添加权限检查和必要的导入
import "android.graphics.BitmapFactory"
import "android.graphics.Color" -- 添加Color类
import "android.os.Environment"
import "java.io.File"

-- 检查存储权限
--[[
if activity.checkSelfPermission("android.permission.READ_EXTERNAL_STORAGE") ~= PackageManager.PERMISSION_GRANTED then
    activity.requestPermissions({"android.permission.READ_EXTERNAL_STORAGE"}, 1)
end

--]]


function c162vec(color)
  local red = bit32.rshift(color, 16) % 256
  local green = bit32.rshift(color, 8) % 256
  local blue = color % 256
  return Vector((color >> 16 & 255) /255 ,(color >> 8 & 255)/255 ,(color & 255)/255)
end




function Crystal() end

Crystal = {}
Crystal. palette = {
  bgc=c162vec(surfaceVar),
  txt=c162vec(primarycVar)
}
Crystal. GRID_WIDTH = 120
Crystal. PIXEL_SIZE = 2/Crystal.GRID_WIDTH
Crystal. GRID_HEIGHT = Crystal.GRID_WIDTH -- 200

function printf(...)
  local str = tostring(...)
  debugText.setText(debugText.text..str.."\n")
end

import "system.main"

popos={}

addPopo=function(data)
  local pa=Particle.new(data)
  pa.r=data.r or 20
  popos[#popos+1]=pa
end

for x=20,80,40 do
  for y=20,80,30 do
    addPopo{
      p=Vector(x,y),
      v=Vector(random(-30,30),random(-30,30)),
      r=10
    }
  end
end



-- 初始化定时器
Crystal.dt = .05
Env.dt=Crystal.dt
Crystal.t = 0.0
Crystal.tick = 0
Crystal.tk = Ticker()
Crystal.tk.Period = Crystal.dt * 1000
Crystal.tk.onTick = function()
  Crystal.tick = Crystal.tick + 1
  Crystal.t = Crystal.t + Crystal.dt

  --[[
  clearAll()

  local k=6e2

  for i=1,#popos do
    local item=popos[i]
    local pa=Vector()
    if item.p.y+item.r>120 then
      pa=pa + Vector(0,-k*(item.p.y+item.r-120))
     elseif item.p.y-item.r<0 then
      pa=pa + Vector(0,-k*(item.p.y-item.r))
     elseif item.p.x+item.r>120 then
      pa=pa + Vector(-k*(item.p.x+item.r-120))
     elseif item.p.x-item.r<0 then
      pa=pa + Vector(-k*(item.p.x-item.r))
    end
    for j=1,#popos do
      if not(i==j) then
        local _item=popos[j]
        local dx=_item.p-item.p
        if #(dx)<_item.r+item.r then
          pa = pa + dx:unit(-100*(_item.r+item.r-#dx))

        end
      end
    end
    item.a=Vector(0.0,10.0)+pa+(-.2)*item.v
    item:update()
    drawCircle(item.p,item.r)
  end
--]]



  --[[
  clearAll()
  local s=-2*mf.pi/60 * (os.date("%S")+30)
  local sl=40
  drawLine(Vector(60,60),Vector(60,60)+Vector(sl*math.sin(s),sl*math.cos(s)))

  local m=-2*mf.pi/60 * (os.date("%M")+30)
  local ml=28
  drawLine(Vector(60,60),Vector(60,60)+Vector(ml*math.sin(m),ml*math.cos(m)))

  local h=-2*mf.pi/12 * (os.date("%H")) + mf.pi
  local hl=15
  drawLine(Vector(60,60),Vector(60,60)+Vector(hl*math.sin(h),hl*math.cos(h)))

  drawCircle(Vector(60,60),20+10*sin(5*Crystal.t))
--]]




  infotext.setText("tick: "..Crystal.tick.."\n"
  .."dt="..Crystal.dt.."\n"
  .."t="..(.01)*math.floor(Crystal.t*100).."\n"
  .."W,H="..Crystal.GRID_WIDTH..","..Crystal.GRID_HEIGHT.."\n"
  .."Crystal-1.0.1-budlet")
end


Crystal.tk.start()


function onDestroy()
  Crystal.tk.stop()
end


-- 调试按钮
debug1.onClick = function()
  for x = 1, Crystal.GRID_WIDTH do
    for y = 1, Crystal.GRID_HEIGHT do
      Crystal.pixelBuffer[x][y] = Crystal. palette.bgc
    end
  end

  --m=Monxiv{p1=Vector(10),p2=Vector(120,120)}
  --m:drawENText(Vector(.5,.5),"2")

  Tuplis.loadText([[    Hello World!]],Vector(5,5))

end


debug2.onClick = function()
  task(1, function()
    local filePath = activity.getLuaDir().."/res/imgs/md2.jpg"
    filePath="/storage/emulated/0/DCIM/Camera/IMG_20250828_213523.jpg"
    loadAndPixelateImage(filePath)
  end)
end

-- 调试按钮控制
debug3.onClick = function()
  local videoPath =activity.getLuaDir().."/res/mp4/mv.mp4" -- 替换为您的视频路径
  僵尸村民之爱="/storage/emulated/0/Download/31849777033-1-192.mp4"
  paperlily="/storage/emulated/0/Download/Paper Lily _ Full Album _ OST_1080p60.mp4"
  heart111="/storage/emulated/0/Download/1507542094-1-192.mp4"

  badapple="/storage/emulated/0/Download/Seal/Bad Apple!! [BV1Lo4y1t7k9_p1].mp4"

  videoPath=僵尸村民之爱


  if loadMP4(videoPath) then
    printf("视频加载中: "..videoPath)
   else
    printf("视频加载失败")
  end
end









--[[

function decode_hzk12(hzk12_path, char)
  -- 打开HZK12字库文件
  local f = assert(io.open(hzk12_path, "rb"))

  -- 获取汉字GB2312编码的字节
  local byte1, byte2 = string.byte(char, 1, 2)

  -- 计算区码和位码（汉字在字库中的位置）
  local qm = byte1 - 0xA0 -- 区码
  local wm = byte2 - 0xA0 -- 位码

  -- 计算字模在文件中的偏移量（每个汉字占24字节）
  local offset = (94 * (qm - 1) + (wm - 1)) * 24

  -- 定位并读取字模数据
  f:seek("set", offset)
  local data = f:read(24)
  f:close()

  -- 解析点阵数据
  local points = {}
  for row = 0, 11 do -- 12行数据
    local idx = row * 2 + 1
    local byte1 = string.byte(data, idx)
    local byte2 = string.byte(data, idx + 1)

    -- 处理第一个字节（8位，对应x=0-7）
    for col = 0, 7 do
      if byte1 & (0x80 >> col) ~= 0 then
        table.insert(points, {x = col, y = row})
      end
    end

    -- 处理第二个字节（只取高4位，对应x=8-11）
    for col = 0, 3 do
      if byte2 & (0x80 >> col) ~= 0 then
        table.insert(points, {x = col + 8, y = row})
      end
    end
  end

  return points
end


local points = decode_hzk12(
activity.getLuaDir().."/res/fonts/HZK12", "叫")
for _, pt in ipairs(points) do
  --printf("点亮坐标: ("..pt.x..", "..pt.y..")")
  local x,y=54,60
  setSinglePixelColor(pt.x+x, pt.y+y, Crystal. palette.txt)

end

-]]


import "system.Monxiv.rtx_test"


