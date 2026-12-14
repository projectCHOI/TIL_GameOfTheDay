local g=love.graphics
local rules=require("rules")
local levels=require("levels")
local s,history,msg,untilTime
local fonts={}
local ink,white,gray,mint,gold,red="101923","f3f6fa","a5b6c9","62e6bc","ffce56","ff754d"
local function color(c)
 g.setColor(tonumber(c:sub(1,2),16)/255,tonumber(c:sub(3,4),16)/255,tonumber(c:sub(5),16)/255)
end
local function box(c,x,y,w,h,r)
 color(c)
 g.rectangle("fill",x,y,w,h,r or 0)
end
local function label(str,x,y,size,c,width)
 if not fonts[size] then fonts[size]=g.newFont("font.ttf",size) end
 g.setFont(fonts[size])
 color(c or white)
 if width then g.printf(str,x,y,width,"center") else g.print(str,x,y) end
end
local function reset(i)
 s,history,msg=rules.start(i),{},nil
end
function love.load() reset(1) end
local function act(d)
 local nextState,why=rules.step(s,d)
 msg,untilTime=why,love.timer.getTime()+1.6
 if nextState then
  history[#history+1]=s
  s=nextState
 end
end
local dirs={up=-8,down=8,left=-1,right=1,w=-8,s=8,a=-1,d=1,space=0}
function love.keypressed(k)
 if dirs[k] then act(dirs[k])
 elseif k=="z" then s=table.remove(history) or s msg=nil
 elseif k=="r" then reset(s.level)
 elseif k=="return" and s.result=="구조 완료" then reset(s.level%#levels+1)
 elseif levels[tonumber(k)] then reset(tonumber(k)) end
end
local function scale()
 local w,h=g.getDimensions()
 local a=math.min(w/960,h/660)
 return a,(w-960*a)/2,(h-660*a)/2
end
local function pointer(x,y)
 local a,b,c=scale()
 x,y=(x-b)/a,(y-c)/a
 if x>=32 and x<544 and y>=100 and y<612 then
  return math.floor((x-32)/64)+8*math.floor((y-100)/64)+1
 end
 if x>=584 and x<928 and y>=493 and y<545 then
  return s.result=="구조 완료" and "return" or "space"
 end
 if x>=584 and x<928 and y>=555 and y<605 then return x<756 and "z" or "r" end
end
function love.mousepressed(x,y,b)
 if b~=1 then return end
 local k=pointer(x,y)
 if type(k)=="string" then love.keypressed(k)
 elseif k and (math.abs(k-s.pos)==1 or math.abs(k-s.pos)==8) then act(k-s.pos) end
end
local function person(hero)
 local suit=hero and gold or "b9a2ff"
 box(ink,-17,8,34,14,6)
 box(suit,-14,3,28,15,5)
 box(hero and ink or white,-11,10,22,3)
 box("ffcd9a",-12,-13,24,19,5)
 box(hero and red or "563b39",-14,-21,28,12,6)
 if hero then
  box(red,-18,-13,36,5,2)
  box(gold,-3,-20,6,9)
  box(ink,-11,-6,22,8,3)
  box("91dbef",-8,-5,9,3)
 else
  box(ink,-7,-5,3,5)
  box(ink,4,-5,3,5)
 end
end
local function tile(i,hover)
 local t=s.map:sub(i,i)
 local d=math.abs(i-s.pos)
 local near=(d==1 or d==8) and t~="#"
 local danger=rules.danger(s,i)
 g.push()
 g.translate(64+(i-1)%8*64,132+math.floor((i-1)/8)*64)
 box(t=="F" and "723634" or t=="E" and "196458" or danger and "673f34" or "273646",-30,-30,60,60,5)
 if t=="#" then
  box("39495a",-30,-30,60,60,4)
  box("536579",-30,-30,60,51,4)
  box("687c91",-26,-27,52,3)
 elseif t=="D" then
  box("a96234",-18,-24,36,49,3)
  box("efaf65",-15,-21,30,43,2)
  box(ink,5,0,6,6)
 elseif t=="E" then
  label("EXIT",-30,9,14,mint,60)
  color(mint) g.polygon("fill",-5,-21,5,-21,5,-9,14,-9,0,5,-14,-9,-5,-9)
 elseif t=="F" then
  local h=math.sin(love.timer.getTime()*6+i)*3
  color(red) g.polygon("fill",-19,6,-13,-13,-7,-5,1,-25+h,17,-3,19,10,10,21,-10,21)
  color(gold) g.polygon("fill",-10,13,2,-5,10,13,5,21,-5,21)
 elseif t=="C" then person(false)
 elseif t=="+" then
  for x=-12,12,12 do box("bf895f",x-3,-3,6,6) end
 end
 if i==s.pos then
  if t=="E" then g.translate(0,-8) g.scale(.78) end
  person(true)
  if s.carry then box("b9a2ff",10,7,15,15,7) end
 end
 if danger or near then
  color(danger and red or hover==i and white or mint)
  g.setLineWidth(danger and 4 or 2)
  g.rectangle("line",-29,-29,58,58,5)
  if danger then label("!",17,-27,19,gold) end
 end
 g.pop()
end
function love.draw()
 local a,b,c=scale()
 g.push()
 g.translate(b,c) g.scale(a)
 box(ink,0,0,960,660)
 box(red,32,30,72,42,8)
 label("119",32,35,26,ink,72)
 label("구조 일지",120,32,29)
 local l=levels[s.level]
 label(("0%d   /   05     %s"):format(s.level,l[1]),584,37,22,gold)
 local hover=pointer(love.mouse.getPosition())
 for i=1,64 do tile(i,hover) end
 box("1c2938",584,102,344,173,12)
 label("현재 턴",606,121,16,gray)
 label("방수",725,121,16,gray)
 label("구조",824,121,16,gray)
 label(s.turn.." / "..l[2],606,148,24)
 label(s.water.." 회",725,148,24,"80caff")
 label(s.saved.." / "..s.total,824,148,24,mint)
 label("행동력",606,213,18)
 for i=1,4 do box(i<=s.ap and gold or "39495a",630+i*55,213,46,22,4) end
 label(s.result or (s.carry and "시민 동행 중  ·  출구로 이동" or "현장 안내"),584,296,22,s.result and gold or mint)
 local tip=l[4]
 if s.result then
  tip=s.result=="구조 완료" and (s.level==5 and "마지막 현장까지 모두 마쳤습니다!" or "모든 시민이 무사히 나왔습니다.") or "Z로 마지막 행동을 되돌릴 수 있어요."
 elseif msg and love.timer.getTime()<untilTime then tip=msg end
 label(tip,584,333,18)
 label("이동 · 문 열기 · 동행     각 1",584,406,17,gray)
 label("방수   2   +   물 1회",584,437,17,"80caff")
 box(mint,584,493,344,52,8)
 label(s.result=="구조 완료" and (s.level==5 and "처음부터   ENTER" or "다음 현장   ENTER") or "턴 종료   SPACE",584,508,18,ink,344)
 for i,v in ipairs({"되돌리기   Z","다시 시작   R"}) do
  local x=584+(i-1)*178
  box("304155",x,555,166,50,8)
  label(v,x,570,16,white,166)
 end
 label("방향키 또는 인접 칸 클릭    /    숫자 1~5로 현장 선택",32,625,15,gray)
 label("점 세 개  가연성    /    주황 테두리  확산 예정",584,625,15,red)
 g.pop()
end
