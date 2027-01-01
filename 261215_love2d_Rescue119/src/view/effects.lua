local g=love.graphics
local art=require("src.view.art")
local layout=require("src.view.layout")
local style=require("src.view.style")
local motion=require("src.view.motion")
local fx={}
local function ring(x,y,r,c)
    style.color(c)
    g.setLineWidth(3)
    g.circle("line",x,y,r)
end
local function sparks(x,y,size,u,kind)
    if u>=1 then return end
    local colors={"ff5871","ffba10","9765eb","00c698"}
    for i=1,12 do
        local angle=i*2.4
        local r=size*(.3+.54*u)*(1+i%3*.14)
        local px=x+math.cos(angle)*r
        local py=y+math.sin(angle)*r-size*.65*u*(1-u)
        if kind=="break" then
            g.push()
            g.translate(px,py+u*u*size*.4)
            g.rotate(i+u*6)
            style.box(i%2==0 and "a66232" or "ffcb77",-4,-4,9*(1-u),13*(1-u),2)
            g.pop()
        elseif kind=="foam" then
            art.oval("8cd5fc",px,py,7*(1-u))
            art.oval("ffffff",px,py-1,5*(1-u))
        else art.star(colors[i%4+1],px,py,size*.15*(1-u)) end
    end
end
function fx.draw(s)
    local a,u=motion.get(s)
    if not a then return end
    local x,y,size=layout.center(s,a.target)
    local age=a.age
    if s.event=="foam" and age<.44 then
        local sx,sy=layout.center(s,a.old.pos)
        local dx,dy=x-sx,y-sy
        for i=1,22 do
            local k=math.min(1.05,.29+u*.85*i/22)
            local r=math.sin(i*4+age*19)*k*.17
            art.oval(i%3==1 and "a2dbf6" or "ffffff",sx+dx*k+dy*r,sy+dy*k-dx*r,
                (1-age/.44)*size*(.08+k*.14))
        end
    end
    if s.event=="sprinkle" then
        for p in a.old.map:gmatch("()F") do
            local px,py=layout.center(s,p)
            sparks(px,py,size,age/.68,"foam")
        end
    elseif s.event=="foam" or s.event=="break" or s.event=="join" then
        sparks(x,y,size,age/.56,s.event)
    end
    if age<.55 then
        for p in pairs(a.spread) do
            local px,py=layout.center(s,p)
            ring(px,py,size*(.33+.19*age/.55),"ff6835")
        end
    end
    if s.phase==3 and a.old.phase~=3 then
        local px,py=layout.center(s,s.map:find("E"))
        sparks(px,py,size,age/.94,"exit")
    end
    if s.score then
        for i=1,48 do
            local px=48+i*137%480+12*math.sin(i+age*6)
            local py=105+(i*37%140)+150*age*age
            art.star(({"f66775","ffcc42","917aff","43caa1"})[i%4+1],px,py,9*(1-age/1.5))
        end
    end
end
return fx
