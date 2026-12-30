local levels=require("data.levels")
local movement=require("src.game.movement")
local fire=require("src.game.fire")
local score=require("src.game.score")
local rules={danger=fire.danger}
function rules.start(i)
    local l=levels[i]
    local map=table.concat(l.map)

    local boxes,species,total={},{},0
    for p,t in map:gmatch("()([BI])") do boxes[p]=t end
    for p in map:gmatch("()C") do
        species[p]=(total+i-1)%5+1
        total=total+1
    end
    return {w=l.width,h=l.height,level=i,map=map:gsub("[BI]","."),boxes=boxes,species=species,
        pos=map:find("E"),face=-l.width,line={},animals={},phase=1,
        total=total,waiting=total,ap=l.ap,used=0,spread=0,interval=l.interval}
end
local function copy(t)
    local n={}
    for k,v in pairs(t) do n[k]=v end
    return n
end
function rules.step(old,d,mode)
    if old.result or (d~=1 and d~=-1 and math.abs(d)~=old.w) then return end
    local s=copy(old)
    s.line,s.boxes,s.animals=copy(old.line),copy(old.boxes),copy(old.animals)
    s.face=d
    local action,why=movement.move(s,d,mode)
    if not action then return nil,why end
    s.event=action
    s.used=s.used+1
    if old.phase==1 then
        s.ap=s.ap-1
        if s.waiting==0 then
            s.rescueUsed=s.used
            s.phase=2
            if s.interval>0 then s.clock=math.min(10,3+s.ap) end
        elseif s.ap==0 then s.result="행동력을 다 썼어요" end
    end
    if s.phase==2 then
        if not s.map:find("F") then s.phase=3 s.clock=nil
        elseif old.phase==2 and s.clock then fire.tick(s) end
    end
    if s.phase==3 and s.map:sub(s.pos,s.pos)=="E" then
        s.result="구조 완료"
        s.score=score(s)
        s.line,s.animals={},{}
    end
    return s
end
return rules
