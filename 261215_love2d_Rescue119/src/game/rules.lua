local levels=require("data.levels")
local M={}
function M.start(i)
 local l=levels[i]
 local s={level=i,map=table.concat(l,"",5,12),turn=1,ap=4,water=l[3],saved=0}
 s.pos=s.map:find("E")
 s.total=select(2,s.map:gsub("C",""))
 return s
end
local function put(s,p,v)
 s.map=s.map:sub(1,p-1)..v..s.map:sub(p+1)
end
function M.danger(s,p)
 if not s.map:sub(p,p):match("[+C]") then return false end
 for _,d in ipairs({1,-1,8,-8}) do
  if s.map:sub(p+d,p+d)=="F" then return true end
 end
 return false
end
-- Return a fresh state for each valid action. Zero ends the turn.
function M.step(old,d)
 if old.result then return end
 local s={}
 for k,v in pairs(old) do s[k]=v end
 local p=s.pos+d
 local t=s.map:sub(p,p)
 if d==0 then s.ap=0
 elseif t=="#" then return
 elseif t=="F" then
  if s.water==0 then return nil,"물이 없습니다" end
  if s.ap<2 then return nil,"행동력 2가 필요합니다" end
  s.water=s.water-1
  s.ap=s.ap-2
  put(s,p,".")
 else
  if t=="C" then
   if s.carry then return nil,"먼저 출구로 돌아가세요" end
   s.carry=true
   put(s,p,"+")
  elseif t=="D" then put(s,p,".")
  else s.pos=p end
  s.ap=s.ap-1
 end
 if s.carry and s.map:sub(s.pos,s.pos)=="E" then
  s.saved=s.saved+1
  s.carry=nil
  if s.saved==s.total then s.result="구조 완료" return s end
 end
 if s.ap==0 then
  local before={map=s.map}
  for i=1,64 do
   if M.danger(before,i) then
    if i==s.pos or s.map:sub(i,i)=="C" then s.result="화재로 구조 실패" end
    put(s,i,"F")
   end
  end
  if s.turn==levels[s.level][2] then s.result=s.result or "시간 초과" end
  if not s.result then s.ap=4 s.turn=s.turn+1 end
 end
 return s
end
return M
