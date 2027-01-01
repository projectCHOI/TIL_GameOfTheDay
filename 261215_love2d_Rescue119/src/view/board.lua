local layout=require("src.view.layout")
local g = love.graphics
local art = require("src.view.art")
local rules = require("src.game.rules")
local style = require("src.view.style")
local fx = require("src.view.effects")
local box, label, oval = style.box, style.label, art.oval

local motion=require("src.view.motion")
local function crate(kind)
    if kind=="I" then
        box("344960",-24,-24,48,48,9)
        box("8fa8bc",-20,-20,40,40,6)
        for x=-14,14,28 do for y=-14,14,28 do oval("d5f2ff",x,y,3) end end
        box("4e6688",-12,-3,24,6,3)
    elseif kind then
        box("995331",-24,-24,48,48,8)
        box("ffbf70",-20,-20,40,40,5)
        style.color("bf6c38")
        g.setLineWidth(5)
        g.line(-16,-16,16,16)
        g.line(-16,16,16,-16)
        art.star("ffe787",0,0,11)
    end
end
local function tile(s,i,hover,t,a,u)
    local cell=s.map:sub(i,i)
    local danger=rules.danger(s,i)
    local dist=math.abs(i-s.pos)
    local follower=false
    for j,pos in ipairs(s.line) do if pos==i then follower=s.animals[j] end end
    local near=(dist==1 or dist==s.w) and not s.result
    if cell=="#" then
        box(s.level>5 and "4a8984" or "4976ac",-31,-31,62,62,13)
        box(s.level>5 and "9bdbcc" or "92c8f4",-31,-31,62,54,13)
        box(s.level>5 and "d4f9e7" or "c5eafa",-26,-28,52,5,3)
        if s.level>5 then
            oval("77c6ab",12,6,9,5)
            oval("77c6ab",3,0,4,8)
            if i%4==1 then
                for j=1,5 do oval("fffcec",10+6*math.cos(j*1.257),4+6*math.sin(j*1.257),3.6) end
                oval("ffae28",10,4,3.5)
            end
            return
        end
        oval("78b3e6",16,11,6,4)
        oval("78b3e6",5,13,3,2)
        return
    end
    local edge=danger and (s.clock==1 and "ce223b" or "ff9038") or near and (hover==i and "00796e" or "28b794") or "e3ba8c"
    box(edge,-31,-31,62,62,12)
    box(danger and "ffd097" or cell=="E" and (s.phase==3 and "85edbc" or "cad7e9") or cell=="~" and "b2ecff" or near and "e5fff0" or "fff3d6",
        -28,-28,56,55,10)
    if cell=="S" then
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
        if s.phase==3 then
            style.color("138560")
            g.setLineWidth(3)
            g.rectangle("line",-27,-27,54,54,10)
            art.star("ffffff",-18,-16+2*math.sin(5*t),7)
        end
        if i~=s.pos then
            style.color("097358")
            g.polygon("fill",0,-23,15,-8,-15,-8)
            box("097358",-5,-9,10,9,2)
        end
        if i~=s.pos then label("출구",-28,5,17,"085140",56) end
    elseif cell=="F" then
        g.push()
        if a and a.spread[i] then g.scale(.2+.8*u) end
        art.flame(t+i)
        g.pop()
    elseif cell=="C" then
        oval("dfae8c",0,22,18,4)
        g.push()
        g.translate(0,1+1.7*math.sin(t*3+i))
        art.actor(false,t+i,s.species[i])
        g.pop()
    elseif cell=="+" then
        for x=-12,12,12 do oval("ba7543",x,0,3) end
    elseif near and not follower and not s.boxes[i] then
        g.push()
        g.rotate(({[1]=0,[-1]=math.pi,[s.w]=math.pi/2,[-s.w]=-math.pi/2})[i-s.pos])
        style.color("138269")
        g.setLineWidth(4)
        g.line(-4,-7,4,0,-4,7)
        g.pop()
    end
    if a and a.target==i and s.event=="foam" and u<1 then
        g.push() g.scale(1-u) art.flame(t) g.pop()
    end
    if s.boxes[i] and not (a and a.to==i and u<1) then crate(s.boxes[i]) end
end

local function place(s,p,from,u,arc)
    local x,y,size=layout.center(s,p)
    local ox,oy=layout.center(s,from or p)
    local dx,dy=x-ox,y-oy
    local length=math.max(1,math.sqrt(dx*dx+dy*dy))
    local offset=(arc or 0)*math.sin(u*math.pi)*size
    g.push()
    g.translate(ox+dx*u-dy/length*offset,oy+dy*u+dx/length*offset)
    g.scale(size/64)
end
local function actors(s,t,a,u)
    local old=a and a.old or s
    local flipped=s.event=="reverse"
    local arc=flipped and .38 or (s.event=="join" and .23 or 0)
    if a and a.to and u<1 then
        place(s,a.to,a.from,u)
        crate(a.kind)
        g.pop()
    end
    for j=#s.line,1,-1 do
        local p=s.line[j]
        local from=p
        if flipped then
            if j==#s.line then from=old.pos end
        elseif s.event=="join" then
            if j==1 then from=s.pos end
        else from=(j==1 and old.line[1] or old.line[j]) or p end
        place(s,p,from,u,arc)
        local bounce=from~=p and math.sin(math.pi*u) or 0
        oval("4ba58c",0,2,25)
        g.translate(0,-4*bounce)
        g.scale(.82)
        art.actor(false,t+j,s.animals[j],0,bounce)
        g.pop()
    end
    place(s,s.pos,old.pos,u,arc)
    local bounce=old.pos~=s.pos and math.sin(math.pi*u) or 0
    if s.map:sub(s.pos,s.pos)~="E" then oval("bf9867",0,22,17,4) end
    g.push()
    if s.map:sub(s.pos,s.pos)=="E" then g.translate(0,-10) g.scale(.69) end
    g.translate(0,math.sin(t*3)*1.4-bounce*5)
    g.rotate(bounce*.08*(s.used%2==0 and 1 or -1))
    local look=s.face==-s.w and 2 or s.face==s.w and 0 or s.face
    art.actor(true,t,nil,look,bounce*(s.used%2==0 and 1 or -1))
    g.pop()
    if s.map:sub(s.pos,s.pos)=="E" then label("출구",-28,8,15,"085140",56) end
    g.rotate(({[1]=0,[-1]=math.pi,[s.w]=math.pi/2,[-s.w]=-math.pi/2})[s.face])
    style.color("233653")
    g.polygon("fill",31,0,21,-6,21,6)
    g.pop()
end
local function draw(s,hover)
    local t=motion.time
    local a,u=motion.get(s)
    local l,top,size=layout.grid(s)
    box("345884",l-8,top-5,s.w*size+16,s.h*size+17,20)
    box("558bc0",l-8,top-9,s.w*size+16,s.h*size+16,20)
    for i=1,#s.map do
        place(s,i,nil,1)
        tile(s,i,hover,t,a,u)
        g.pop()
    end
    actors(s,t,a,u)
    for i=1,#s.map do
        if rules.danger(s,i) then
            place(s,i,nil,1)
            oval(s.clock==1 and "d53620" or "b85c12",20,-20,12)
            label("!",8,-31,19,"ffffff",24)
            g.pop()
        end
    end
    fx.draw(s)
end
return {draw=draw}
