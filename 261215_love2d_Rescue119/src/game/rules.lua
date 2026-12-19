local levels=require("data.levels")
local move=require("src.game.movement")
local fire=require("src.game.fire")
local rules={danger=fire.danger}

function rules.start(i)
    local l=levels[i]
    local map=table.concat(l)
    assert(#map==64)
    local _,total=map:gsub("C","")
    local boxes={}
    for p in map:gmatch("()B") do boxes[p]=true end
    return {level=i,map=map:gsub("B","."),line={},boxes=boxes,
        pos=assert(map:find("E")),ap=l.ap,used=0,interval=l.interval,
        total=total,waiting=total,saved=0}
end

local function copy(t)
    local new={}
    for k,v in pairs(t) do new[k]=v end
    return new
end

function rules.step(old,d)
    if old.result or (old.leaving and d~=0) then return end
    if not old.leaving and d~=1 and d~=-1 and d~=8 and d~=-8 then return end
    local s=copy(old)
    s.line,s.boxes=copy(old.line),copy(old.boxes)
    local action,reason
    if s.leaving then action=move.leave(s) else action,reason=move.move(s,d) end
    if not action then return nil,reason end
    s.event=action
    s.ap,s.used=s.ap-1,s.used+1
    if s.saved==s.total then s.result="구조 완료"
    else
        fire.tick(s)
        if s.ap==0 then s.result=s.result or "행동력을 다 썼어요" end
    end
    return s
end
return rules
