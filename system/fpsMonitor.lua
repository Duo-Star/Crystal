

-- 帧率监控代码
帧率.setText("please wait")
local lastFrameTime = System.nanoTime()
local frameCount = 0
local currentFPS = 0
local isMonitoring = true

local choreographer = Choreographer.getInstance()
local frameCallback

frameCallback = {
  doFrame = function(frameTimeNanos)
    frameCount = frameCount + 1
    local elapsed = (frameTimeNanos - lastFrameTime) / 1000000000

    if elapsed >= 1.0 then
      currentFPS = frameCount
      frameCount = 0
      lastFrameTime = frameTimeNanos
      帧率.setText(string.format("FPS: %.1f", currentFPS))
    end

    if isMonitoring then
      choreographer.postFrameCallback(frameCallback)
    end
  end
}

function startFPSMonitor()
  isMonitoring = true
  choreographer.postFrameCallback(frameCallback)
end

function stopFPSMonitor()
  isMonitoring = false
  choreographer.removeFrameCallback(frameCallback)
end

startFPSMonitor()

function onPause()
  stopFPSMonitor()
end

function onResume()
  if not isMonitoring then
    startFPSMonitor()
  end
end

function onStop()
  stopFPSMonitor()
  stopMP4()

end
