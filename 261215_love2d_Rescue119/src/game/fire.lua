local fire={}
function fire.danger(s,p)
    if not s.clock or s.map:sub(p,p):match("[~S]") or s.boxes[p]=="I" then return false end
    if s.map:sub(p,p)~="+" and s.boxes[p]~="B" then return false end
    for _,d in ipairs({1,-1,s.w,-s.w}) do
        if s.map:sub(p+d,p+d)=="F" then return true end
    end
    return false
end
function fire.tick(s)
    s.clock=s.clock-1
    if s.clock>0 then return end
    s.clock=s.interval
    -- 한 번의 확산은 이전 지도를 기준으로 동시에 처리합니다.
    local map=s.map
    for p=1,#s.map do
        if fire.danger(s,p) then
            if p==s.pos then s.result="소방관이 위험해요!" end
            for _,v in ipairs(s.line) do
                if v==p then s.result="친구가 위험해요!" end
            end
            s.boxes[p]=nil
            map=map:sub(1,p-1).."F"..map:sub(p+1)
            s.spread=s.spread+1
        end
    end
    s.map=map
end
return fire
