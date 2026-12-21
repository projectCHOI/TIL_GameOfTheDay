local rules=require("src.game.rules")
local dir={U=-8,D=8,R=1,L=-1,X=0}
local paths={
 "RUURRRRULDLLLLDDX",
 "RUURRRRUUURULDDDLLLLDDX",
 "RURUURRUULLLLDDRRDDLLDXX",
 "RRURRRUUUUUDDDDLLLUULDDDXX",
 "RUUUULRUUURRRRDDLLDDDDDRRULDLLLLXXX"
}
local live=love~=nil
if not live then
    love={timer={getTime=os.clock},filesystem={getInfo=function()return nil end}}
end
local session=require("src.game.session")
for i,path in ipairs(paths) do
    session.reset(i)
    local beforeExit
    for k in path:gmatch(".") do
        local old=session.state
        if k=="X" then session.update(.5)
        else
            beforeExit=old
            session.act(dir[k])
            session.undo()
            assert(session.state==old)
            session.act(dir[k])
        end
        local s=session.state
        assert(s.ap==old.ap-1 and s.waiting+#s.line+s.saved==s.total)
        local seen={[s.pos]=true}
        for _,p in ipairs(s.line) do
            assert(not seen[p] and not s.boxes[p])
            seen[p]=true
        end
        if live then love.draw() end
    end
    assert(session.state.result=="구조 완료")
    print(i,session.state.used,session.state.result)
    session.undo()
    assert(session.state==beforeExit)
end

local function fixture()
    local s=rules.start(4)
    s.map=string.rep(".",64)
    s.interval=1
    s.pos=28
    s.line={27,26}
    s.waiting=0
    return s
end
local function put(s,p,t)
    s.map=s.map:sub(1,p-1)..t..s.map:sub(p+1)
end
local s=fixture()
assert(not rules.step(s,-1))
put(s,29,"D")
local n=rules.step(s,1)
assert(n.pos==28 and n.line[2]==26 and n.map:sub(29,29)=="+")
put(s,29,"F")
put(s,28,"+")
n=rules.step(s,1)
assert(n.pos==28 and not n.result and n.event=="foam")
s=fixture()
put(s,19,"F")
put(s,27,"+")
put(s,26,"+")
n=rules.step(s,1)
assert(n.result=="친구가 위험해요!" and n.map:sub(26,26)=="+")
s.leaving=true
s.pos=0
assert(rules.step(s,0).result=="친구가 위험해요!")
s.line={27}
s.saved=1
s.ap=1
assert(rules.step(s,0).result=="구조 완료")
s=fixture()
s.boxes[29]=true
put(s,30,"S")
put(s,33,"F")
n=rules.step(s,1)
assert(n.boxes[30] and not n.map:find("F") and s.boxes[29])
s.boxes[30]=true
assert(not rules.step(s,1))
s=fixture()
s.ap=1
assert(rules.step(s,1).result=="행동력을 다 썼어요")
print("rules OK")
