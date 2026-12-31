local R=require("src.game.rules")
local levels=require("data.levels")
local paths=require("tests.routes")
local validate=require("src.game.validate")
assert(#levels==#paths)
for i,path in ipairs(paths) do
    local s=R.start(i)
    local dirs={U=-s.w,D=s.w,L=-1,R=1}
    for pull,k in path:gmatch("(!?)(%a)") do
        s=assert(R.step(s,dirs[k:upper()],pull=="!" and "pull" or k==k:lower() and "use"))
        local seen={[s.pos]=true}
        for _,p in ipairs(s.line) do
            assert(not seen[p] and not s.boxes[p])
            seen[p]=true
        end
    end
    assert(s.score and s.score.total==1000,levels[i].id)
end

local function sample(w,h)
    local l={ap=10,rescueGoal=6,goal=12,interval=4,map={},name="test",tip=""}
    local edge=string.rep("#",w)
    l.map[1]=edge
    for y=2,h-1 do l.map[y]="#"..string.rep(".",w-2).."#" end
    l.map[2]="#EC"..string.rep(".",w-4).."#"
    l.map[h]=edge
    l.width,l.height=validate(l)
    return l
end
for _,size in ipairs({{5,5},{5,16},{16,5},{16,16}}) do
    local l=sample(size[1],size[2])
    levels[16]=l
    local s=R.start(16)
    assert(not R.step(s,-s.w))
    assert(R.step(s,s.w).pos==s.pos+s.w)
    s.ap=1
    assert(R.step(s,1).phase==3)
    assert(R.step(s,s.w).result)
    l.map[1]="wrong"
    assert(not pcall(validate,l))
    levels[16]=nil
end
local s=R.start(14)
s.map=string.rep(".",64)
s.pos=20
s.line={28,36,35}
s.animals={2,3,4}
s.waiting=0
s.phase=2
s.clock=1
local function put(p,t) s.map=s.map:sub(1,p-1)..t..s.map:sub(p+1) end
put(44,"F")
local n=R.step(s,8)
assert(n.pos==35 and n.line[1]==36 and n.line[2]==28 and n.line[3]==20)
assert(n.animals[1]==3 and n.animals[2]==2 and n.animals[3]==4)
assert(s.line[1]==28)
put(36,"+")
assert(R.step(s,8).result=="친구가 위험해요!")
put(36,".")
s.boxes[45]="B"
s.boxes[43]="I"
put(43,"+")
put(46,"+")
n=R.step(s,8)
assert(n.spread==1 and not n.boxes[45] and n.map:sub(46,46)=="+" and n.boxes[43]=="I")
put(35,"+")
put(34,"F")
assert(R.step(s,8).result=="소방관이 위험해요!")
s=R.start(5)
s.pos=s.map:find("C")-1
s.ap=1
n=R.step(s,1)
assert(n.phase==2 and n.ap==0 and n.clock==3 and not n.result)
s.ap=20
assert(R.step(s,1).clock==10)
print("15 routes, map limits and rule checks passed")
