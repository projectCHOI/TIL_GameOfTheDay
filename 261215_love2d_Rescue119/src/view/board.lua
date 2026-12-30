local layout=require("src.view.layout")
local g = love.graphics
local art = require("src.view.art")
local rules = require("src.game.rules")
local style = require("src.view.style")
local fx = require("src.view.effects")
local box, label, oval = style.box, style.label, art.oval

local function tile(s,i,hover,t)
    local cell=s.map:sub(i,i)
    local danger=rules.danger(s,i)
    local dist=math.abs(i-s.pos)
    local follower=false
    for j,pos in ipairs(s.line) do if pos==i then follower=s.animals[j] end end
    local near=(dist==1 or dist==s.w) and not s.result
    if cell=="#" then
        box("4976ac",-31,-31,62,62,13)
        box("92c8f4",-31,-31,62,54,13)
        box("c5eafa",-26,-28,52,5,3)
        oval("78b3e6",16,11,6,4)
        oval("78b3e6",5,13,3,2)
        return
    end
    local edge=danger and (s.clock==1 and "ce223b" or "ff9038") or near and (hover==i and "00796e" or "28b794") or "e3ba8c"
    box(edge,-31,-31,62,62,12)
    box(danger and "ffd097" or cell=="E" and (s.phase==3 and "85edbc" or "cad7e9") or cell=="~" and "b2ecff" or near and "e5fff0" or "fff3d6",
        -28,-28,56,55,10)
    if s.boxes[i]=="I" then
        box("344960",-24,-24,48,48,9)
        box("8fa8bc",-20,-20,40,40,6)
        for x=-14,14,28 do for y=-14,14,28 do oval("d5f2ff",x,y,3) end end
        box("4e6688",-12,-3,24,6,3)
    elseif s.boxes[i] then
        box("995331",-24,-24,48,48,8)
        box("ffbf70",-20,-20,40,40,5)
        style.color("bf6c38")
        g.setLineWidth(5)
        g.line(-16,-16,16,16)
        g.line(-16,16,16,-16)
        art.star("ffe787",0,0,11)
    elseif cell=="S" then
        oval("754cb3",0,2,24,17)
        oval("b897ed",0,-2,23,16)
        art.star("ffec73",0,-3,15)
    elseif cell=="D" then
        box("9f543a",-20,-25,40,50,8)
        box("ffae4d",-16,-21,32,43,6)
        box("ffda83",-11,-16,22,14,4)
        oval("8f4826",9,7,5)
        oval("ffe766",9,6,4)
    elseif cell=="E" then
        if i~=s.pos then
            style.color("097358")
            g.polygon("fill",0,-23,15,-8,-15,-8)
            box("097358",-5,-9,10,9,2)
        end
        label("출구",-28,5,17,"085140",56)
    elseif cell=="F" then art.flame(t)
    elseif cell=="C" then
        oval("dfae8c",0,22,18,4)
        g.push()
        g.translate(0,1+1.7*math.sin(t*3+i))
        art.actor(false,t+i,s.species[i])
        g.pop()
    elseif cell=="+" then
        for x=-12,12,12 do oval("ba7543",x,0,3) end
    elseif near and not follower then
        g.push()
        g.rotate(({[1]=0,[-1]=math.pi,[s.w]=math.pi/2,[-s.w]=-math.pi/2})[i-s.pos])
        style.color("138269")
        g.setLineWidth(4)
        g.line(-4,-7,4,0,-4,7)
        g.pop()
    end
    if i==s.pos then
        g.push()
        if cell=="E" then g.translate(0,-10) g.scale(.69) end
        g.translate(0,math.sin(t*3)*1.4)
        art.actor(true,t)
        g.pop()
        g.push()
        g.rotate(({[1]=0,[-1]=math.pi,[s.w]=math.pi/2,[-s.w]=-math.pi/2})[s.face])
        style.color("233653")
        g.polygon("fill",30,0,22,-6,22,6)
        g.pop()
    elseif follower then
        g.push()
        oval("2b947c",0,0,25)
        g.scale(.82)
        art.actor(false,t+i,follower)
        g.pop()
    end
    if danger then
        oval(s.clock==1 and "d53620" or "b85c12",20,-20,12)
        label("!",8,-31,19,"ffffff",24)
    end
end

local function draw(s,hover)
    local t=love.timer.getTime()
    box("345884",24,94,528,530,23)
    box("558bc0",24,90,528,528,23)
    local l,top,size=layout.grid(s)
    box("345884",l-5,top-5,s.w*size+10,s.h*size+10,14)
    for i=1,#s.map do
        g.push()
        local x,y=layout.center(s,i)
        g.translate(x,y)
        g.scale(size/64)
        tile(s,i,hover,t)
        g.pop()
    end
    fx.draw(t)
end
return {draw=draw}
