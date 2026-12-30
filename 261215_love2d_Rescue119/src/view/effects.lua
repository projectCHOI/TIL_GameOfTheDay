local art = require("src.view.art")
local layout=require("src.view.layout")
local fx = {}
local burst

function fx.clear() burst=nil end
function fx.start(old,new,d)
    local foam=new.event=="foam" or new.event=="sprinkle"
    local saved=new.score~=nil
    if not (foam or saved or new.event=="join" or new.event=="break") then return end
    local p=saved and new.map:find("E") or old.pos+d
    local x,y=layout.center(new,p)
    burst={time=love.timer.getTime(),x=x,y=y,
        foam=foam,win=saved}
end

function fx.draw(now)
    if not burst then return end
    local b=burst
    local u=(now-b.time)/(b.win and 1.4 or .65)
    if u>=1 then fx.clear() return end
    local colors={"ff5871","ffba10","9765eb","00c698"}
    for i=1,b.win and 48 or 14 do
        local angle=i*2.4
        local r=(30+i%4*14)*u
        local x=b.x+math.cos(angle)*r
        local y=b.y+math.sin(angle)*r-130*u+150*u*u
        if b.win then
            x=48+i*137%480+12*math.sin(angle+u*6)
            y=110+(i*37%140)+330*u*u
        end
        if b.foam then
            art.oval("bed7de",x,y,6*(1-u))
            art.oval("ffffff",x,y-1,4*(1-u))
        else
            art.star(colors[i%4+1],x,y,10*(1-u*u))
        end
    end
end
return fx
