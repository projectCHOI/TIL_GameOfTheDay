local scenery=require("src.view.scenery")
local motion=require("src.view.motion")
local selectView=require("src.view.select")
local rules=require("src.game.rules")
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
    if s.phase==1 and s.level==4 and s.boxes then
        if s.boxes[s.pos-s.w] and s.pos+s.w<=#s.map and s.map:sub(s.pos+s.w,s.pos+s.w)=="." then
            return "상자 당기기","Space를 누른 채 아래 키를 눌러요.\n상자가 따라오는지 살펴요."
        elseif s.used>=3 then
            return "상자 옆으로","빈칸을 따라 친구에게 가요.\n길이 막혔다면 Z로 돌아가요."
        end
    end
    if s.phase==3 then return "3차 작전 · 탈출","초록색 출구에 도착하면\n모두 함께 탈출해요!" end
    if s.phase==2 then return "2차 작전 · 진압","남은 불을 모두 꺼요.\n느낌표 칸에는 불이 번져요." end
    return "1차 작전 · 구조",levels[s.level].tip
end

local function draw(s,msg,expires,session)
    local a,b,c=layout.scale()
    g.push()
    g.translate(b,c)
    g.scale(a)
    scenery(s,motion.time)
    if session.cursor then selectView.draw(session) g.pop() return end
    local hover=layout.pointer(s,love.mouse.getPosition())
    box("ef4842",32,22,82,45,18)
    label("119",32,27,29,white,82)
    label("꼬마 구조대",127,24,32)
    art.star("ffb41f",311,44,15)
    local l=levels[s.level]
    box(hover=="m" and "ffda73" or white,340,10,210,65,19)
    label(l.region.." "..l.number.."    /    선택 M",340,18,14,"456084",210)
    label(l.name,340,40,19,ink,210)
    board.draw(s,hover)
    label("Esc 본부   ·   Z 되돌리기   ·   Y 다시 실행   ·   H 힌트",26,631,16,ink,524)

    box("86bedf",568,27,376,596,28)
    box("f6fcff",568,21,376,596,28)
    box("ffe9af",584,38,164,85,20)
    label("남은 행동력",584,49,17,ink,164)
    label(s.phase==1 and s.ap.." / "..l.ap or "무제한",584,75,25,ink,164)
    box("ffe1d4",758,38,170,85,20)
    label("다음 화재 확산",758,49,17,ink,170)
    local fire=s.clock and s.clock.."회 후" or s.phase==1 and "멈춤" or "없음"
    label(fire,758,75,24,"a13524",170)
    local _,fires=s.map:gsub("F","")
    for i,v in ipairs({{"구조",s.total-s.waiting.."/"..s.total},{"불",fires},{"행동",s.used}}) do
        local x=584+(i-1)*116
        box("cdf5df",x,136,111,48,16)
        label(v[1].."  "..v[2],x,149,18,ink,111)
    end
    box("eee6ff",584,198,344,137,21)
    g.push()
    g.translate(619,229)
    g.scale(.89)
    art.actor(false,motion.time)
    g.pop()
    local head,tip=guide(s,msg,expires)
    label(head,654,216,21,"63389a")
    label(tip,588,263,18,ink,336)
    label("Space     불 끄기 / 문 부수기",599,354,17)
    label("Space + 방향키     상자 당기기",599,389,17)
    box("d7f5ea",584,422,344,49,15)
    local p=s.pos+s.face
    local t=s.map:sub(p,p)
    local hint="바로 뒤 친구 쪽을 눌러 대열 반전"
    if t=="F" then hint="Space로 눈앞의 불을 꺼요"
    elseif t=="D" then hint="Space로 눈앞의 문을 부숴요"
    elseif s.boxes[p] then hint="상자 쪽으로 한 걸음 밀어 봐요"
    elseif s.phase==1 and s.ap<=2 then hint="행동력이 "..s.ap.."회 남았어요!"
    elseif s.clock==1 then hint="다음 행동 뒤에 불이 번져요!" end
    if type(hover)=="number" and (math.abs(hover-s.pos)==1 or math.abs(hover-s.pos)==s.w) and not s.result then
        local d=hover-s.pos
        local nextState,why=rules.step(s,d,s.map:sub(hover,hover):match("[FD]") and "use")
        if not nextState then hint=why or hint
        elseif nextState.result and not nextState.score then hint="주의  ·  "..nextState.result
        else hint=({move="한 칸 이동",join="친구 구출",push="상자 밀기",reverse="대열 반전",foam="화재 진압",["break"]="문 부수기",sprinkle="스프링클러 작동"})[nextState.event] or hint end
    end
    if session.job then hint="경로를 찾고 있어요…"
    elseif session.clue then hint=session.clue end
    label("H  ·  "..hint,584,437,15,"146d5c",344)
    if session.target then
        local x,y,size=layout.center(s,session.target)
        style.color("ff9e19")
        g.setLineWidth(4)
        g.rectangle("line",x-size/2+3,y-size/2+3,size-6,size-6,10)
        oval("ffcb42",x-size*.3,y-size*.3,10)
        art.star(ink,x-size*.3,y-size*.3,8)
    end
    if s.score then
        box("f6fcff",580,34,352,448,21)
        label("작전 성공!",584,52,26,ink,344)
        local a=motion.get(s)
        for i=1,3 do
            local k=a and math.max(0,math.min(1,(a.age-i*.11)*5)) or 1
            art.star(i<=s.score.stars and "ffae11" or "c6d7e3",644+56*i,120,26*(.35+.65*k+.3*math.sin(k*math.pi)))
        end
        label(s.score.total.." 점",584,154,34,"63389a",344)
        local rows={{"구조 · 진압 · 탈출",600},{"구조 효율  /  "..s.rescueUsed.."회",s.score.rescue},
            {"화재 확산  /  "..s.spread.."칸",s.score.fire},{"전체 행동  /  "..s.used.."회",s.score.actions}}
        for j,row in ipairs(rows) do
            label(row[1],610,181+j*43,18)
            label("+"..row[2],832,181+j*43,18,"146d5c",78)
        end
        box("ffe9af",595,403,322,54,17)
        label("최고 기록   "..session.best[s.level].."점",595,419,18,ink,322)
    end
    local action=s.score and (s.level==#levels and "첫 단계" or "다음 단계") or s.result and "다시 도전" or "일시정지"
    button(584,493,344,action.."    Enter","return",hover,true)
    button(584,555,166,"되돌리기  Z","z",hover)
    button(762,555,166,"다시 시작  R","r",hover)
    label(session.saveFailed and "기록을 저장하지 못했어요" or "열린 작전   "..session.unlocked.." / "..#levels.."     ·     M 선택",568,631,16,ink,376)
    if session.paused then
        g.setColor(.08,.14,.28,.7)
        g.rectangle("fill",0,0,960,660)
        box(white,290,224,380,190,28)
        label("잠시 쉬는 중",290,259,27,ink,380)
        label("Enter를 누르면 계속해요",290,328,19,ink,380)
        button(584,493,344,"계속하기    Enter","return",hover,true)
    end
    g.pop()
end
return {draw=draw}
