local art = require("src.view.art")
local fx = {}
local burst

function fx.clear() burst=nil end
function fx.start(old,new,d)
    local water=new.water<old.water
    local saved=new.saved>old.saved
    if not (water or saved or new.carry and not old.carry) then return end
    local p=water and old.pos+d or new.pos
    burst={time=love.timer.getTime(),x=64+(p-1)%8*64,y=132+math.floor((p-1)/8)*64,
        water=water,win=saved and new.saved==new.total}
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
        if b.water then
            art.oval("149cea",x,y,6*(1-u))
            art.oval("a4f6ff",x,y-1,4*(1-u))
        else
            art.star(colors[i%4+1],x,y,10*(1-u*u))
        end
    end
end
return fx
