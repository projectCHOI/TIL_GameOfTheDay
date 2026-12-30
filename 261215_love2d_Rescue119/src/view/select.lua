local layout=require("src.view.layout")
local style=require("src.view.style")
local art=require("src.view.art")
local levels=require("data.levels")
local box,label=style.box,style.label
local M={}
local function card(i)
    return 65+((i-1)%5)*168,116+math.floor((i-1)/5)*146
end
function M.pick(session,x,y)
    local a,b,c=layout.scale()
    x,y=(x-b)/a,(y-c)/a
    local page=math.floor((session.cursor-1)/15)
    for i=1,15 do
        local l,t=card(i)
        if x>=l and x<l+156 and y>=t and y<t+130 then return page*15+i end
    end
    if y>=562 and y<621 and x>674 and x<896 then return "m" end
end
function M.draw(session)
    box("eaf8ff",24,18,912,624,32)
    label("작전 선택",67,47,32)
    label("방향키로 선택하고 Enter로 시작해요",385,57,18)
    local hover=M.pick(session,love.mouse.getPosition())
    local start=math.floor((session.cursor-1)/15)*15
    for j=1,15 do
        local i=start+j
        local l=levels[i]
        if not l then break end
        local x,y=card(j)
        local locked=i>session.unlocked
        local active=not locked and (session.cursor==i or i==hover)
        local best=session.best[i]
        box(active and "ffae28" or "b7d6ea",x,y,156,132,19)
        box(locked and "dae6f0" or active and "fff0c8" or "ffffff",x+3,y+3,150,123,16)
        label(l.region.."  "..l.number,x,y+15,14,locked and "58728b" or "15685c",156)
        label(l.name,x,y+42,18,style.ink,156)
        if best then
            for k=1,3 do art.star(best>=({600,750,900})[k] and "ffab10" or "dbe5f0",x+34+k*22,y+83,10) end
        else label(locked and "잠김" or "도전",x,y+74,15,style.ink,156) end
        label(best and best.."점" or l.width.." x "..l.height,x,y+99,14,"52627b",156)
    end
    local l=levels[session.cursor]
    label("행동력 "..l.ap.."    /    만점 목표    구조 "..l.rescueGoal.."회 · 전체 "..l.goal.."회",66,580,17)
    box("ffd158",676,563,213,54,18)
    label("돌아가기    M",676,579,18,style.ink,213)
end
return M
