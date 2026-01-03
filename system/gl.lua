
-- 顶点和颜色缓冲区
Crystal. glVertexPointer = {}
Crystal. glColorPointer = {}


Crystal. pixelBuffer = {} -- 双缓冲的后台缓冲区




-- 顶点操作辅助函数
function arraysAdd(a, d)
  a[#a+1] = d
end

-- 添加正方形顶点（使用独立三角形）
function addSquare(glVertexPointer, position, length, glColorPointer, color, alpha)
  local x, y = position.x, position.y

  -- 顶点1: 左上
  arraysAdd(glVertexPointer, x)
  arraysAdd(glVertexPointer, y)

  -- 顶点2: 左下
  arraysAdd(glVertexPointer, x)
  arraysAdd(glVertexPointer, y - length)

  -- 顶点3: 右上
  arraysAdd(glVertexPointer, x + length)
  arraysAdd(glVertexPointer, y)

  -- 顶点4: 左下 (新三角形开始)
  arraysAdd(glVertexPointer, x)
  arraysAdd(glVertexPointer, y - length)

  -- 顶点5: 右下
  arraysAdd(glVertexPointer, x + length)
  arraysAdd(glVertexPointer, y - length)

  -- 顶点6: 右上
  arraysAdd(glVertexPointer, x + length)
  arraysAdd(glVertexPointer, y)

  -- 为每个顶点添加相同颜色
  for i = 1, 6 do
    arraysAdd(glColorPointer, color.x)
    arraysAdd(glColorPointer, color.y)
    arraysAdd(glColorPointer, color.z)
    arraysAdd(glColorPointer, alpha)
  end
end



-- 初始化网格
for x = -1, 1 - Crystal.PIXEL_SIZE+.001, Crystal.PIXEL_SIZE do
  for y = 1, -1 + Crystal.PIXEL_SIZE-.001, -Crystal.PIXEL_SIZE do
    addSquare(Crystal.glVertexPointer, Vector(x, y), Crystal.PIXEL_SIZE, Crystal.glColorPointer, Vector(0, 0, 0), 1)
  end
end



-- 初始化像素缓冲区
for x = 1, Crystal.GRID_WIDTH do
  Crystal.pixelBuffer[x] = {}
  for y = 1, Crystal.GRID_HEIGHT do
    Crystal.pixelBuffer[x][y] = Crystal. palette.bgc
  end
end


-- 更新单个像素颜色
function setSinglePixelColor(x, y, color)
  if x >= 1 and x <= Crystal.GRID_WIDTH and y >= 1 and y <= Crystal.GRID_HEIGHT then
    Crystal.pixelBuffer[x][y] = Vector(color.x, color.y, color.z)
  end
end



-- 从缓冲区更新OpenGL颜色数据
function updateColorsFromBuffer()
  local alpha = 1
  local colorIndex = 1

  for x = 1, Crystal.GRID_WIDTH do
    for y = 1, Crystal.GRID_HEIGHT do
      local color = Crystal.pixelBuffer[x][y]

      -- 更新6个顶点的颜色（每个像素对应6个顶点）
      for i = 1, 6 do
        Crystal.glColorPointer[colorIndex] = color.x; colorIndex = colorIndex + 1
        Crystal.glColorPointer[colorIndex] = color.y; colorIndex = colorIndex + 1
        Crystal.glColorPointer[colorIndex] = color.z; colorIndex = colorIndex + 1
        Crystal.glColorPointer[colorIndex] = alpha; colorIndex = colorIndex + 1
      end
    end
  end
end





-- OpenGL渲染器
sr = GLSurfaceView.Renderer{
  onSurfaceCreated = function(gl2, config)
    gl.glClearColor(0, 0, 0, 0)
    gl.glClearDepth(1.0)
  end,
  onDrawFrame = function(gl2, config)
    -- 从后台缓冲区更新颜色数据
    updateColorsFromBuffer()
    gl.glClear(gl.GL_COLOR_BUFFER_BIT | gl.GL_DEPTH_BUFFER_BIT)
    gl.glMatrixMode(gl.GL_MODELVIEW)
    gl.glLoadIdentity()
    gl.glEnableClientState(gl.GL_VERTEX_ARRAY)
    gl.glEnableClientState(gl.GL_COLOR_ARRAY)
    gl.glVertexPointer(Crystal.glVertexPointer, 2)
    gl.glColorPointer(Crystal.glColorPointer, 4)
    gl.glDrawArrays(gl.GL_TRIANGLES, 0, #Crystal.glVertexPointer / 2)
    gl.glDisableClientState(gl.GL_VERTEX_ARRAY)
    gl.glDisableClientState(gl.GL_COLOR_ARRAY)
  end,
  onSurfaceChanged = function(gl2, w, h)
    gl.glViewport(0, 0, w, h)
    gl.glLoadIdentity()
  end
}

glsurface.setRenderer(sr)


