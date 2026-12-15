local g=love.graphics
local function scale()
 local w,h=g.getDimensions()
 local a=math.min(w/960,h/660)
 return a,(w-960*a)/2,(h-660*a)/2
end
local function pointer(s,x,y)
 local a,b,c=scale()
 x,y=(x-b)/a,(y-c)/a
 if x>=32 and x<544 and y>=100 and y<612 then
  return math.floor((x-32)/64)+8*math.floor((y-100)/64)+1
 end
 if x>=584 and x<928 and y>=493 and y<545 then
  return s.result=="구조 완료" and "return" or s.result and "r" or "space"
 end
 if x>=584 and x<928 and y>=555 and y<605 then return x<756 and "z" or "r" end
end
return {scale=scale, pointer=pointer}
