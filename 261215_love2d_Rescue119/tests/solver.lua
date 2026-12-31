-- 최단 행동 탐색. 방위 변경은 무료이므로 도구 방향을 바로 지정합니다.
local rules=require("src.game.rules")
local function solve(i)
    local q={{rules.start(i),""}}
    local head=1
    local best={}
    while head<=#q do
        if head>300000 then return "search limit" end
        local s,path=q[head][1],q[head][2]
        q[head]=false
        head=head+1
        if s.score and s.score.total==1000 then return path,s.used,s.rescueUsed end
        if not s.result and s.spread==0 and s.used<require("data.levels")[i].goal then
            local boxes={}
            for p,v in pairs(s.boxes) do boxes[#boxes+1]=p..v end
            table.sort(boxes)
            local key=table.concat({s.map,s.pos,table.concat(s.line,","),table.concat(boxes,","),s.clock or 0},"/")
            if (s.rescueUsed or s.used)<=require("data.levels")[i].rescueGoal and not best[key] then
                best[key]=true
                for _,a in ipairs({{"R",1},{"U",-s.w},{"L",-1},{"D",s.w}}) do
                    local d=a[2]
                    local use=s.map:sub(s.pos+d,s.pos+d):match("[FD]")
                    local n=rules.step(s,d,use and "use")
                    if n then q[#q+1]={n,path..(use and a[1]:lower() or a[1])} end
                    if s.boxes[s.pos-d] then
                        n=rules.step(s,d,"pull")
                        if n then q[#q+1]={n,path.."!"..a[1]} end
                    end
                end
            end
        end
    end
    return "no perfect route"
end
for i=1,#require("data.levels") do print(i,solve(i)) end
