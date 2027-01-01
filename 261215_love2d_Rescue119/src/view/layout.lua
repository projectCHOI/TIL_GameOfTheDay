local g=love.graphics
local function scale()
    local w,h=g.getDimensions()
    local a=math.min(w/960,h/660)
    return a,(w-960*a)/2,(h-660*a)/2
end
local function grid(s)
    local size=math.floor(512/math.max(s.w,s.h))
    return 288-size*s.w/2,356-size*s.h/2,size
end
local function center(s,p)
    local x,y,size=grid(s)
    return x+((p-1)%s.w+.5)*size,y+(math.floor((p-1)/s.w)+.5)*size,size
end
local function pointer(s,x,y)
    local a,b,c=scale()
    x,y=(x-b)/a,(y-c)/a
    if x>=584 and x<928 and y>=422 and y<=471 then return "h" end
    local left,top,size=grid(s)
    local col,row=math.floor((x-left)/size),math.floor((y-top)/size)
    if col>=0 and col<s.w and row>=0 and row<s.h then return row*s.w+col+1 end
    if x>=340 and x<=550 and y>=10 and y<=80 then return "m" end
    if x>=584 and x<928 and y>=493 and y<545 then return "return" end
    if x>=584 and x<928 and y>=555 and y<605 then return x<756 and "z" or "r" end
end
return {scale=scale,pointer=pointer,grid=grid,center=center}
