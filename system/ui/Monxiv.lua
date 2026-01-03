function Monxiv() end

Monxiv={
  __call=function(_,data)
    return Monxiv.new(data)
  end,
  __index = {
    new=function(da)
      local data={
        p=da.p or Vector(1,1),
        size=da.size or Vector(5,5),
        ui_debug=da.ui_debug or true,
        children=da.children or {},
        bgc=da.bgc or nil,
      }
      return setmetatable(data,Monxiv)
    end,
    uiUpdate=function(this)
      local chipPix={}
      for x = 1, this.size.x do
        chipPix[x]={}
        for y = 1, this.size.y do
          chipPix[x][y]=this.bgc or Vector(0,0,0)
        end
      end
      for i=1,#this.children do
        local ic = this.children [i]
        local cp = ic:uiUpdate()
        --printf(dump(cp))
        for x = this.p.x+ic.p.x-1 , this.p.x + ic.p.x + ic.size.x -2 do
          for y = this.p.y+ic.p.y-1 , this.p.y + ic.p.y + ic.size.y -2 do
           -- printf((x-this.p.x)..", "..(y-this.p.y))
           --printf(cp[x-this.p.x][y-this.p.y])
           --printf(nil)
           --printf( )
           if x-ic.p.x+1>#cp then
              printf() end
            --chipPix[x][y]=cp[x-ic.p.x+1][y-ic.p.y+1]
          end
        end

      end
      return chipPix
    end

  }
}
setmetatable(Monxiv, Monxiv)

return Monxiv