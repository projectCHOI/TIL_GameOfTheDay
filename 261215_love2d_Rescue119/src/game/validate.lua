return function(l)
    local function check(ok,why) assert(ok,(l.id or "?").." - "..why) end
    check(type(l.name)=="string" and type(l.tip)=="string","이름과 설명 확인")
    for _,k in ipairs({"ap","goal","rescueGoal","interval"}) do
        check(type(l[k])=="number" and l[k]>=0 and l[k]%1==0,k)
    end
    check(l.rescueGoal>=1 and l.rescueGoal<=l.ap and l.rescueGoal<=l.goal,"행동 목표 확인")
    local w,h=#l.map[1],#l.map
    check(w>=5 and h>=5 and w<=16 and h<=16,"가로와 세로는 각각 5~16")
    for y,row in ipairs(l.map) do
        check(#row==w and not row:find("[^#.ECDF+BSI]"),y.."행 길이 또는 기호")
        check(row:match("^#.*#$") and ((y>1 and y<h) or not row:find("[^#]")),y.."행 외벽")
    end
    local map=table.concat(l.map)
    check(select(2,map:gsub("E",""))==1 and map:find("C"),"출구 한 개와 친구 필요")
    return w,h
end
