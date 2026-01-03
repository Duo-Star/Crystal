function loadAndPixelateImage(filePath)
  --检查文件是否存在
  local file = File(filePath)
  if not file.exists() then
    printf("文件不存在: "..filePath)
    return
  end

  --获取图片原始尺寸
  local options = BitmapFactory.Options()
  options.inJustDecodeBounds = true
  BitmapFactory.decodeFile(filePath, options)
  local originalWidth = options.outWidth
  local originalHeight = options.outHeight
  local aspectRatio = originalWidth / originalHeight

  --printf("原始图片尺寸: "..originalWidth.."x"..originalHeight.." 宽高比: "..aspectRatio)

  --计算保持纵横比的缩放尺寸
  local scaledWidth, scaledHeight

  if aspectRatio > 1 then -- 横向图片
    scaledWidth = Crystal.GRID_WIDTH
    scaledHeight = math.floor(Crystal.GRID_WIDTH / aspectRatio)
   else -- 纵向图片或正方形
    scaledHeight = Crystal.GRID_HEIGHT
    scaledWidth = math.floor(Crystal.GRID_HEIGHT * aspectRatio)
  end

  -- 确保最小尺寸为1
  scaledWidth = math.max(1, scaledWidth)
  scaledHeight = math.max(1, scaledHeight)

  --printf("缩放后尺寸: "..scaledWidth.."x"..scaledHeight)

  --加载并缩放
  options.inJustDecodeBounds = false
  local originalBitmap = BitmapFactory.decodeFile(filePath, options)
  if not originalBitmap then
    printf("e: "..filePath)
    return
  end

  local scaledBitmap = Bitmap.createScaledBitmap(
  originalBitmap,
  scaledWidth,
  scaledHeight,
  true
  )

  --计算居中偏移量
  local offsetX = math.floor((Crystal.GRID_WIDTH - scaledWidth) / 2)
  local offsetY = math.floor((Crystal.GRID_HEIGHT - scaledHeight) / 2)

  --填充
  --[[
    for x = 1, Crystal.GRID_WIDTH do
        for y = 1, Crystal.GRID_HEIGHT do
            Crystal.pixelBuffer[x][y] = Vector(0, 0, 0)
        end
    end
  --]]
  
  --计算平均颜色
  local bb=Vector()

  --提取像素颜色到缓冲区
  for x = 0, scaledWidth-1 do
    for y = 0, scaledHeight-1 do
      local pixel = scaledBitmap.getPixel(x, y)
      local r = Color.red(pixel) / 255
      local g = Color.green(pixel) / 255
      local b = Color.blue(pixel) / 255

      -- 计算在网格中的位置（居中）
      local gridX = x + offsetX + 1
      local gridY = y + offsetY + 1

      if gridX >= 1 and gridX <= Crystal.GRID_WIDTH and gridY >= 1 and gridY <= Crystal.GRID_HEIGHT then
        bb=bb+Vector(r, g, b)
        --setSinglePixelColor(gridX, gridY, Vector(r, g, b))
      end
    end
  end

  bb=bb:scale(1/((scaledWidth-1)*(scaledHeight-1)))

  for x = 1, Crystal.GRID_WIDTH do
    for y = 1, Crystal.GRID_HEIGHT do
      Crystal.pixelBuffer[x][y] = bb
    end
  end

  for x = 0, scaledWidth-1 do
    for y = 0, scaledHeight-1 do
      local pixel = scaledBitmap.getPixel(x, y)
      local r = Color.red(pixel) / 255
      local g = Color.green(pixel) / 255
      local b = Color.blue(pixel) / 255

      -- 计算在网格中的位置（居中）
      local gridX = x + offsetX + 1
      local gridY = y + offsetY + 1

      if gridX >= 1 and gridX <= Crystal.GRID_WIDTH and gridY >= 1 and gridY <= Crystal.GRID_HEIGHT then
        --bb=bb+Vector(r, g, b)
        setSinglePixelColor(gridX, gridY, Vector(r, g, b))
      end
    end
  end

  --释放
  originalBitmap.recycle()
  scaledBitmap.recycle()
  --printf("图片处理完成，已居中显示")
  --glsurface.requestRender() -- 请求重绘
end




