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
    if s.result then return s.result,"되돌리기로 다시 도전해요!" end
    if msg and love.timer.getTime()<expires then return "잠깐만요!",msg end
    if s.leaving then return "한 명씩 탈출 중","마지막 친구까지 지켜봐요." end
    if s.waiting==0 then
        return "이제 출구로!", "출구에 들어간 뒤 친구 수만큼\n행동력이 더 필요해요."
    end
    return "도와주세요!",levels[s.level].tip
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
    label(s.level.."단계   "..l.name,348,34,17,ink,195)
    board.draw(s,hover)
    label("방향키 또는 옆 칸 클릭    /    숫자 1~5로 단계 선택",26,631,16,ink,524)

    box("86bedf",568,27,376,596,28)
    box("f6fcff",568,21,376,596,28)
    box("ffe9af",584,38,164,85,20)
    label("남은 행동력",584,49,17,ink,164)
    label(s.ap.." / "..l.ap,584,75,25,ink,164)
    box("ffe1d4",758,38,170,85,20)
    label("다음 화재 확산",758,49,17,ink,170)
    local fire=s.interval>0 and s.map:find("F") and (s.interval-s.used%s.interval).."회 후" or "없음"
    label(fire,758,75,24,"a13524",170)
    for i,v in ipairs({{"대기",s.waiting},{"동행",#s.line},{"탈출",s.saved}}) do
        local x=584+(i-1)*116
        box("cdf5df",x,136,111,48,16)
        label(v[1].."  "..v[2],x,149,18,ink,111)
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
    label("이동 · 친구 만나기 · 상자 밀기",591,351,17)
    label("각 1회",858,351,17)
    label("소화기 사용 · 문 부수기",591,385,17)
    label("각 1회",858,385,17)
    box("ffe3d4",584,420,344,48,16)
    local hint=s.interval>0 and "!  다음에 불이 번질 칸" or "불과 문 앞에서는 제자리에 서요"
    label(hint,584,433,17,"a13524",344)
    if s.result then
        local win=s.result=="구조 완료"
        local action=win and (s.level==#levels and "처음부터   Enter" or "다음 단계   Enter") or "다시 도전   R"
        button(584,493,344,action,win and "return" or "r",hover,true)
    else
        label("목표   친구 "..s.total.."명과 함께 탈출하기",584,504,19,"146d5c",344)
    end
    button(584,555,166,"되돌리기  Z","z",hover)
    button(762,555,166,"다시 시작  R","r",hover)
    g.pop()
end
return {draw=draw}
