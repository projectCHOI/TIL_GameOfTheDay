local g = love.graphics
local style = require("src.view.style")
local assets = require("src.core.assets")
local box, color = style.box, style.color
local ink, white = style.ink, style.white
local art = {}

local function oval(c,x,y,w,h)
    color(c)
    g.ellipse("fill",x,y,w,h or w)
end
art.oval = oval

function art.star(c,x,y,r)
    color(c)
    for i=0,4 do
        local a=i*math.pi*0.4
        g.polygon("fill",x,y,x+math.sin(a-.64)*r*.5,y-math.cos(a-.64)*r*.5,
            x+math.sin(a)*r,y-math.cos(a)*r,x+math.sin(a+.64)*r*.5,y-math.cos(a+.64)*r*.5)
    end
end

local function face(y,t)
    for _,d in ipairs({-1,1}) do
        oval("ff9687",d*12,y+4,3.6,2)
        oval(ink,d*7,y,2.1,t%4<.13 and .6 or 3)
        if t%4>=.13 then oval(white,d*7-.5,y-1,.8) end
    end
    color(ink)
    g.setLineWidth(1.6)
    g.line(-3,y+3,0,y+5,3,y+3)
end

-- 곰 소방관과 토끼 친구. PNG가 있으면 해당 그림을 우선 사용합니다.
function art.actor(hero,t,kind,look,stride)
    local sprite=(hero or not kind or kind==1) and assets.image(hero and "firefighter" or "citizen")
    if sprite then
        local w,h=sprite:getDimensions()
        color(white)
        g.draw(sprite,0,0,0,46/math.max(w,h),46/math.max(w,h),w/2,h/2)
        return
    end
    look=look or 0
    stride=stride or 0
    kind=kind or 1
    local coat=hero and "f34c42" or ({"9562d7","269896","4578d3","ef749e","29926a"})[kind]
    local fur=hero and "f4b466" or ({"ffffff","ffbe79","edb688","ffdc50","ffffff"})[kind]
    for _,d in ipairs({-1,1}) do
        oval(ink,7*d+stride*d*2,21+stride*d*3,6,4)
        oval(coat,14*d,13-stride*d*3,5,6)
        oval(fur,16*d,15-stride*d*3,4)
        if not hero and kind==2 then
            color(fur)
            g.polygon("fill",d*18,-5,d*16,-23,d*3,-12)
            color("f18175")
            g.polygon("fill",d*15,-10,d*15,-19,d*8,-12)
        elseif not hero and kind==3 then
            oval("93472f",17*d,-5,7,14)
        elseif not hero and kind==4 then
            oval("ffae28",3*d,-14,3,6)
        elseif not hero and kind==5 then
            oval(ink,14*d,-13,7)
        else
            oval(fur,d*10,-17,6,11)
            oval("ffaca1",d*10,-17,3,8)
        end
    end
    box(coat,-12,6,24,15,6)
    box(hero and "ffe765" or "ffc0ed",-11,15,22,4,2)
    oval(hero and "bd6035" or "b78aba",0,-1,20,15)
    oval(fur,0,-2,19.5,14.5)
    if hero then
        oval("ffda99",0,4,12,7)
        oval("c63132",0,-12,21,15)
        oval("ff5346",0,-14,20,13)
        box("ffcb45",-4,-28,8,17,4)
        box("b93235",-24,-12,48,7,4)
        box("ff6751",-24,-14,48,6,3)
        oval(ink,0,-16,8)
        art.star("ffdf54",0,-16,7)
        oval("ffb18a",-12,-19,4,2)
    end
    if not hero and kind==5 then
        for _,d in ipairs({-1,1}) do oval("8592af",d*7,0,5,6) end
    end
    if hero and look==2 then
        box("a35935",-13,-5,26,11,6)
        box("f5cc50",-8,7,16,14,4)
        box("385174",-6,8,12,12,4)
        box("b1e3ec",-3,8,6,11,2)
        return
    end
    g.push()
    g.translate(look*4,0)
    face(0,t)
    g.pop()
    if kind==4 and not hero then oval("f48629",0,4,5,3) end
end

function art.flame(t)
    local sway=math.sin(4*t)*3
    color("ff5838")
    g.polygon("fill",-18,1,-3,-13,sway+2,-26,15,-7,19,5)
    oval("ff5838",0,5,20,18)
    oval("ff5838",-14,-2,6,10)
    oval("ffad27",0,7,15,13)
    oval("ffe869",0,12,9,8)
    oval("ffb733",sway-10,-20,2,3)
    oval("fffbb1",-4,10,3)
end
return art
