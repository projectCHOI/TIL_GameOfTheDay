local M={}
local function put(s,p,t)
    s.map=s.map:sub(1,p-1)..t..s.map:sub(p+1)
end
local function occupied(s,p,limit)
    for i=1,limit do if s.line[i]==p then return true end end
end

function M.move(s,d)
    local p=s.pos+d
    local t=s.map:sub(p,p)
    if t=="#" then return nil,"벽은 지나갈 수 없어요." end
    if t=="F" or t=="D" then
        put(s,p,t=="D" and "+" or ".")
        return t=="F" and "foam" or "break"
    end
    if occupied(s,p,#s.line-1) then return nil,"친구와 겹칠 수 없어요." end
    local event="move"
    local following=#s.line>0
    if s.boxes[p] then
        local q=p+d
        local dest=s.map:sub(q,q)
        if s.boxes[q] or occupied(s,q,#s.line) or not dest:match("[.+S]") then
            return nil,"상자를 밀 공간이 필요해요."
        end
        s.boxes[p],s.boxes[q]=nil,true
        event="push"
        if dest=="S" then
            s.map=s.map:gsub("F",".")
            event="sprinkle"
        end
    end
    if t=="C" then
        put(s,p,"+")
        event="join"
    elseif following then
        table.remove(s.line)
    end
    if event=="join" or following then
        table.insert(s.line,1,s.pos)
    end
    if event=="join" then s.waiting=s.waiting-1 end
    s.pos=p
    if t=="E" and s.waiting==0 then
        s.leaving=true
        s.pos=0
        event="exit"
    end
    return event
end

function M.leave(s)
    -- 맨 앞 친구가 나가고 나머지는 바로 앞 친구의 자리로 이동합니다.
    table.remove(s.line)
    s.saved=s.saved+1
    return "escape"
end
return M
