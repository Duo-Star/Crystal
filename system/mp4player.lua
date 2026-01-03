-- 全局变量
local mediaPlayer = nil
local textureView = nil
local videoWidth, videoHeight = 0, 0
local isPlaying = false
local frameHandler = Handler()
local frameRunnable = nil
local lastFrameTime = 0
local frameInterval = 33 -- 目标帧间隔(ms)，约30fps

-- 预定义颜色转换表（避免频繁调用Java方法）
local colorCache = {}
local function getRGB(pixel)
  if not colorCache[pixel] then
    colorCache[pixel] = {
      r = (pixel >> 16) & 0xFF,
      g = (pixel >> 8) & 0xFF,
      b = pixel & 0xFF
    }
  end
  return colorCache[pixel]
end

-- 优化后的MP4播放器函数
function loadMP4(filePath)
  -- 1. 检查文件是否存在
  if not File(filePath).exists() then
    printf("视频文件不存在: "..filePath)
    return false
  end

  -- 2. 停止之前的播放
  stopMP4()

  for x = 1, Crystal.GRID_WIDTH do
    for y = 1, Crystal.GRID_HEIGHT do
      Crystal.pixelBuffer[x][y] = Vector(0, 0, 0)
    end
  end

  -- 3. 创建并配置MediaPlayer（减少中间变量）
  mediaPlayer = MediaPlayer()
  mediaPlayer.setDataSource(filePath)

  -- 4. 创建最小化的TextureView
  textureView = TextureView(activity)
  textureView.setLayoutParams(LinearLayout.LayoutParams(1, 1))

  textureView.setSurfaceTextureListener{
    onSurfaceTextureAvailable = function(surface)
      -- 使用局部变量减少全局访问
      local mp = mediaPlayer
      mp.setSurface(Surface(surface))

      mp.setOnPreparedListener{
        onPrepared = function()
          videoWidth = mp.getVideoWidth()
          videoHeight = mp.getVideoHeight()
          printf("视频加载成功: "..videoWidth.."x"..videoHeight)

          -- 批量计算缩放参数
          local scale = math.min(
          Crystal.GRID_WIDTH / videoWidth,
          Crystal.GRID_HEIGHT / videoHeight
          )
          local targetWidth = math.floor(videoWidth * scale)
          local targetHeight = math.floor(videoHeight * scale)

          -- 预计算偏移量
          local offsetX = math.floor((Crystal.GRID_WIDTH - targetWidth) / 2)
          local offsetY = math.floor((Crystal.GRID_HEIGHT - targetHeight) / 2)

          -- 启动播放和帧捕获
          mp.start()
          isPlaying = true
          startFrameCapture(targetWidth, targetHeight, offsetX, offsetY)
        end
      }

      mp.setOnErrorListener(function(_, what, extra)
        printf("播放错误: "..what..", "..extra)
        return false
      end)

      mp.prepareAsync()
    end,

    onSurfaceTextureDestroyed = function()
      stopMP4()
      return true
    end
  }

  -- 添加到视图树（使用延迟添加减少UI线程压力）
  activity.runOnUiThread(function()
    activity.addContentView(textureView, textureView.getLayoutParams())
  end)

  return true
end

-- 优化后的帧捕获函数（使用参数预计算）
function startFrameCapture(targetWidth, targetHeight, offsetX, offsetY)
  -- 清除之前的回调
  if frameRunnable then
    frameHandler.removeCallbacks(frameRunnable)
    frameRunnable = nil
  end

  -- 使用局部变量缓存关键数据
  local gridWidth = Crystal.GRID_WIDTH
  local gridHeight = Crystal.GRID_HEIGHT
  local pixelBuffer = Crystal.pixelBuffer

  frameRunnable = Runnable{
    run = function()
      if not isPlaying or not textureView then return end

      -- 1. 基于时间的帧率控制（更精确）
      local currentTime = System.currentTimeMillis()
      if currentTime - lastFrameTime < frameInterval then
        frameHandler.postDelayed(frameRunnable, 1)
        return
      end
      lastFrameTime = currentTime

      -- 2. 安全获取位图（使用pcall避免崩溃）
      local ok, bitmap = pcall(function()
        return textureView.getBitmap(targetWidth, targetHeight)
      end)

      if not ok or not bitmap then
        frameHandler.postDelayed(frameRunnable, 1)
        return
      end

      -- 3. 使用直接像素访问（替代getPixel）
      local pixels = int[targetWidth * targetHeight]
      bitmap.getPixels(pixels, 0, targetWidth, 0, 0, targetWidth, targetHeight)

      -- 4. 批量处理像素（减少函数调用）
      for y = 0, targetHeight-1 do
        local rowOffset = y * targetWidth
        for x = 0, targetWidth-1 do
          local pixel = pixels[rowOffset + x ] -- Lua数组从1开始
          local rgb = getRGB(pixel)

          local gridX = x + offsetX + 1
          local gridY = y + offsetY + 1

          if gridX <= gridWidth and gridY <= gridHeight then
            pixelBuffer[gridX][gridY] = Vector(
            rgb.r / 255,
            rgb.g / 255,
            rgb.b / 255
            )
          end
        end
      end

      -- 5. 释放资源
      pixels = nil -- 帮助GC
      bitmap.recycle()

      -- 6. 使用更轻量的重绘请求
      if Crystal.glsurface then
        Crystal.glsurface.requestRender()
      end

      -- 立即调度下一帧（不再使用固定延迟）
      frameHandler.post(frameRunnable)
    end
  }

  -- 启动帧捕获
  frameHandler.post(frameRunnable)
end

-- 控制函数（保持原样但优化内部实现）
function pauseMP4()
  if mediaPlayer and isPlaying then
    mediaPlayer.pause()
    isPlaying = false
  end
end

function resumeMP4()
  if mediaPlayer and not isPlaying then
    mediaPlayer.start()
    isPlaying = true
    -- 重用之前的参数重新开始捕获
    if textureView and videoWidth > 0 then
      local scale = math.min(
      Crystal.GRID_WIDTH / videoWidth,
      Crystal.GRID_HEIGHT / videoHeight
      )
      startFrameCapture(
      math.floor(videoWidth * scale),
      math.floor(videoHeight * scale),
      math.floor((Crystal.GRID_WIDTH - math.floor(videoWidth * scale)) / 2),
      math.floor((Crystal.GRID_HEIGHT - math.floor(videoHeight * scale)) / 2)
      )
    end
  end
end

function stopMP4()
  -- 使用局部变量减少全局访问
  local handler = frameHandler
  local runnable = frameRunnable

  if runnable then
    handler.removeCallbacks(runnable)
    frameRunnable = nil
  end

  if mediaPlayer then
    mediaPlayer.release()
    mediaPlayer = nil
  end

  if textureView then
    textureView.setSurfaceTextureListener(nil)
    textureView = nil
  end

  isPlaying = false
  lastFrameTime = 0
end
