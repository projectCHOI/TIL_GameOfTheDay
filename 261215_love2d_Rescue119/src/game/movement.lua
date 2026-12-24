local M={}
local function put(s,p,t)
    s.map=s.map:sub(1,p-1)..t..s.map:sub(p+1)
end
local function occupied(s,p)
    for _,v in ipairs(s.line) do if v==p then return true end end
end
local function boxMove(s,p,q)
    s.boxes[q],s.boxes[p]=s.boxes[p],nil
    if s.map:sub(q,q)=="S" then
        s.map=s.map:gsub("F","~")
        return "sprinkle"
    end
end
local function reverse(s)
    -- 양 끝만 교환하고 중간 동물의 실제 좌표는 유지합니다.
    local n=#s.line
    s.pos,s.line[n]=s.line[n],s.pos
    for i=1,math.floor((n-1)/2) do
        s.line[i],s.line[n-i]=s.line[n-i],s.line[i]
        s.animals[i],s.animals[n-i]=s.animals[n-i],s.animals[i]
    end
    s.face=s.pos-s.line[1]
    return "reverse"
end

function M.move(s,d,mode)
    local p=s.pos+d
    local t=s.map:sub(p,p)
    if mode=="use" then
        if t=="F" then put(s,p,"~") return "foam" end
        if t=="D" then put(s,p,"+") return "break" end
        return nil,"불이나 문 쪽을 바라봐요."
    end
    local event="move"
    if mode=="pull" then
        if not s.boxes[s.pos-d] then return nil,"상자에서 멀어지는 쪽을 눌러요." end
        if not t:match("[.+~SE]") or s.boxes[p] or occupied(s,p)
            or s.map:sub(s.pos,s.pos)=="E" then return nil,"당길 자리가 없어요." end
        -- 이동 직전의 소방관 자리는 첫 친구도 밟아야 합니다.
        if #s.line>0 then return nil,"친구를 만나기 전에 당겨요." end
        event=boxMove(s,s.pos-d,s.pos) or "pull"
    elseif p==s.line[1] then return reverse(s)
    elseif occupied(s,p) and p~=s.line[#s.line] then return nil,"친구가 있는 칸이에요."
    elseif t=="#" then return nil,"벽은 지나갈 수 없어요."
    elseif t=="F" or t=="D" then return nil,"Space를 눌러요!"
    elseif s.boxes[p] then
        local q=p+d
        if s.boxes[q] or occupied(s,q) or not s.map:sub(q,q):match("[.+~S]") then
            return nil,"상자를 밀 공간이 필요해요."
        end
        event=boxMove(s,p,q) or "push"
    end
    if t=="C" then
        put(s,p,"+")
        table.insert(s.animals,1,s.species[p])
        table.insert(s.line,1,s.pos)
        s.waiting=s.waiting-1
        event="join"
    elseif #s.line>0 then
        table.remove(s.line)
        table.insert(s.line,1,s.pos)
    end
    s.pos=p
    return event
end
return M
