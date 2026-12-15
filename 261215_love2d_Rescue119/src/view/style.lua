local g=love.graphics
local assets=require("src.core.assets")
local ink,white,gray,mint,gold,red="263b61","ffffff","a5b6c9","62e6bc","ffce56","ff754d"
local function color(c)
 g.setColor(tonumber(c:sub(1,2),16)/255,tonumber(c:sub(3,4),16)/255,tonumber(c:sub(5),16)/255)
end
local function box(c,x,y,w,h,r)
 color(c)
 g.rectangle("fill",x,y,w,h,r or 0)
end
local function label(str,x,y,size,c,width)
 g.setFont(assets.font(size))
 color(c or ink)
 if width then g.printf(str,x,y,width,"center") else g.print(str,x,y) end
end
return {box=box,label=label,color=color,ink=ink,white=white,gray=gray,mint=mint,gold=gold,red=red}
