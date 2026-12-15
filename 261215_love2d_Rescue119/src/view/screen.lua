local g = love.graphics
local levels = require("data.levels")
local layout = require("src.view.layout")
local board = require("src.view.board")
local art = require("src.view.art")
local style = require("src.view.style")
local box, label, oval = style.box, style.label, art.oval
local ink,white=style.ink,style.white

local function button(x,y,w,text,key,hover,primary)
    local c=primary and "ffca48" or white
    box(primary and "d78426" or "84b6d9",x,y+5,w,48,18)
    box(key==hover and "ffeba0" or c,x,y,w,48,18)
    label(text,x,y+12,primary and 20 or 17,ink,w)
end

local function guide(s,msg,expires)
    if s.result=="구조 완료" then return "참 잘했어요!", "모두 안전하게 돌아왔어요!" end
    if s.result then
        return s.result=="시간 초과" and "시간이 다 됐어요" or "불이 번졌어요", "되돌리기를 눌러 다시 해 봐요."
    end
    if msg and love.timer.getTime()<expires then return "잠깐만요!",msg end
    if s.carry then return "함께 가요!", "초록색 출구까지 데려다줘요." end
    return "도와주세요!", levels[s.level][4]
end

local function draw(s,msg,expires)
    local a,b,c=layout.scale()
    g.push()
    g.translate(b,c)
    g.scale(a)
    box("c7edff",0,0,960,660)
    for i=1,6 do
        local x=i*183-130
        oval("e7f9ff",x,655,148,50)
        oval("e7f9ff",x,45,66,22)
        oval("e7f9ff",x+15,30,32)
    end
    local hover=layout.pointer(s,love.mouse.getPosition())
    box("ef4842",32,22,82,45,18)
    label("119",32,27,29,white,82)
    label("꼬마 구조대",127,24,32)
    art.star("ffb41f",311,44,15)
    local l=levels[s.level]
    box(white,348,24,195,40,20)
    label(s.level.."단계   "..l[1],348,34,17,ink,195)
    board.draw(s,hover)
    label("방향키 또는 옆 칸 클릭    /    숫자 1~5로 단계 선택",26,631,16,ink,524)

    box("86bedf",568,27,376,596,28)
    box("f6fcff",568,21,376,596,28)
    for i,v in ipairs({{"남은 턴",l[2]-s.turn+1,"ffe9af"},{"물",s.water.."회","c6edff"},{"구조",s.saved.." / "..s.total,"cdf5df"}}) do
        local x=584+(i-1)*116
        box(v[3],x,38,111,85,20)
        label(v[1],x,49,17,ink,111)
        label(tostring(v[2]),x,75,26,ink,111)
    end
    label("행동력",593,148,20)
    for i=1,4 do
        local x=647+60*i
        oval("e2eaf5",x,160,23)
        art.star(i<=s.ap and "ffb209" or "adbfd4",x,160,21)
    end
    box("eee6ff",584,198,344,137,21)
    g.push()
    g.translate(619,229)
    g.scale(.89)
    art.actor(false,love.timer.getTime())
    g.pop()
    local head,tip=guide(s,msg,expires)
    label(head,654,216,21,"63389a")
    label(tip,588,263,18,ink,336)
    label("이동 · 문 열기 · 친구 데려가기",593,354,17)
    label("별 1개",858,354,17)
    label("불 끄기",593,389,17)
    label("별 2개 + 물 1회",786,389,17)
    box("ffe3d4",584,430,344,46,16)
    label("!   턴이 끝나면 불이 번질 칸",584,442,17,"a13524",344)
    local win=s.result=="구조 완료"
    local action=win and (s.level==#levels and "처음부터   Enter" or "다음 단계   Enter") or "턴 마치기   Space"
    if s.result and not win then action="다시 도전   R" end
    button(584,493,344,action,win and "return" or s.result and "r" or "space",hover,true)
    button(584,555,166,"되돌리기  Z","z",hover)
    button(762,555,166,"다시 시작  R","r",hover)
    g.pop()
end
return {draw=draw}
