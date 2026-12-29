local validate=require("src.game.validate")
local levels={}
for chapter,c in ipairs(require("data.chapters")) do
    for number=1,c.count do
        local id=("%s.stage_%03d"):format(c.folder,number)
        local l=require("data.levels."..id)
        l.id,l.chapter,l.region,l.number=id,chapter,c.name,number
        l.width,l.height=validate(l)
        levels[#levels+1]=l
    end
end
return levels
