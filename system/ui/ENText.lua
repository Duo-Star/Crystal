function ENText() end

ENText={
  __call=function(_,data)
    return ENText.new(data)
  end,
  __index = {
    new=function(da)
      local data={
        monxiv_gravity=0,
        text_color=Vector(),
        text="y",

      }
      return setmetatable(data,ENText)
    end,
    onDraw=function(entext,p)

    end
  }
}
setmetatable(ENText, ENText)

return ENText