local rules=require("src.game.rules")
local function solve(i)
    local q={{rules.start(i),""}}
    local seen={}
    local j=1
    while j<=#q do
        local s,path=q[j][1],q[j][2]
        j=j+1
        if s.result=="구조 완료" then return path,s.used end
        if not s.result then
            local boxes={}
            for p in pairs(s.boxes) do boxes[#boxes+1]=p end
            table.sort(boxes)
            local key=table.concat({s.map,s.pos,table.concat(s.line,","),table.concat(boxes,","),s.saved,s.used%math.max(1,s.interval)},"/")
            if not seen[key] then
                seen[key]=true
                for _,a in ipairs({{"R",1},{"U",-8},{"L",-1},{"D",8},{"X",0}}) do
                    local n=rules.step(s,a[2])
                    if n then q[#q+1]={n,path..a[1]} end
                end
            end
        end
    end
end
for i=1,5 do print(i,solve(i)) end
