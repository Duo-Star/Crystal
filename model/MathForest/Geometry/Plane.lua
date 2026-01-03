--#Plane 平面
function Plane() end
Plane={
  __call=function(_,p,u,v)
    return Plane.new(p,u,v)
  end,
  __index = {
    new=function(p,u,v)--新建 平面
      return setmetatable({p=p or Vector(),u=u or Vector(1,0,0),v=v or Vector(0,1,0)},Plane)
    end,
    loadTest=function()--加载测试
      return Plane(Vector(1),Vector(0,1),Vector(0,0,1))
    end,
    getInsPoint_PlanewLine=function(pl,li)
      -- 计算平面的法向量
      local n = pl.u:cross(pl.v)

      -- 检查直线是否与平面平行
      local denom = n:dot(li.v)
      if math.abs(denom) < 1e-10 then
        -- 直线与平面平行或重合
        return Vector.inf
      end

      -- 计算参数 t
      local w = li.p - pl.p
      local t = -n:dot(w) / denom

      -- 计算交点
      local point = li.p + li.v * t
      return point
    end
  }
}
setmetatable(Plane, Plane)

return Plane