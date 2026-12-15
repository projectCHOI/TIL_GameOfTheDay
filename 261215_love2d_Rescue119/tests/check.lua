local noop=function()end
love={graphics=setmetatable({getDimensions=function()return 960,660 end},{__index=function()return noop end}),timer={getTime=function()return 0 end},mouse={getPosition=function()return 0,0 end}}
love.filesystem={getInfo=function() return nil end}
love.graphics.newFont=function(path)
 local f=assert(io.open(path,"rb"))
 f:close()
 return {}
end
require("main")
love.load()
local function state() return require("src.game.session").state end
love.mousepressed(192,516,1)
assert(state().ap==3)
love.keypressed("z")
assert(state().ap==4)
for i,p in ipairs({"RUURRRRULLLLDDL","RUSURRRRUUURULDDLLLDDL","UUURRRRRUUDLLLLLDDD","RRURRUUUUUDDDLLDLLUUUDD","RRURUUURRUUDLLDDLDLLRRURRRLLDLLRUUUULDDDL"}) do
 assert(state().level==i)
 for c in p:gmatch(".") do
 local key=({R="right",L="left",U="up",D="down",S="space"})[c]
 local before=state()
 love.keypressed(key)
 love.draw()
 love.keypressed("z")
 assert(state()==before)
 love.keypressed(key)
 end
 print(i,state().result)
 assert(state().result=="구조 완료")
 love.keypressed("return")
end
