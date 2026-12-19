local fire = {}
function fire.danger(s,p)
    if s.interval==0 or not s.map:sub(p,p):match("[+C]") then return false end
    for _,d in ipairs({1,-1,8,-8}) do
        if s.map:sub(p+d,p+d)=="F" then return true end
    end
    return false
end

function fire.tick(s)
    if s.interval==0 or s.used%s.interval~=0 then return end
    -- 모두 같은 시점의 불을 기준으로 한 칸만 확산합니다.
    local map=s.map
    for p in s.map:gmatch("()[+C]") do
        if fire.danger(s,p) then
            if s.map:sub(p,p)=="C" or s.pos==p or s.boxes[p] then
                if s.pos==p then s.result="소방관이 위험해요!"
                elseif s.map:sub(p,p)=="C" then s.result="친구가 위험해요!" end
                s.boxes[p]=nil
            end
            for _,friend in ipairs(s.line) do
                if friend==p then s.result="친구가 위험해요!" end
            end
            map=map:sub(1,p-1).."F"..map:sub(p+1)
        end
    end
    s.map=map
end
return fire
