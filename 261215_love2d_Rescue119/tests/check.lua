local R=require("src.game.rules")
local paths={
 "RUURRRRULDLLLLDD","RUUrRRRuUURULDDDLLLLDD",
 "RURUURRUUDDLLLLRDDLLD","UUURDDRRRudUUUULLLlRRDDDDLLLLD",
 "RRRRRULLuUURRUULLLLlLDDRdDDLD"
}
local dirs={R=1,L=-1,U=-8,D=8}
for i,path in ipairs(paths) do
    local s=R.start(i)
    for a in path:gmatch(".") do
        s=assert(R.step(s,dirs[a:upper()],a:lower()==a and "use"))
    end
    assert(s.score.total==1000)
    print(i,s.used,s.rescueUsed,s.score.total)
end
local s=R.start(5)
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
s.boxes[36]="I"
assert(not R.step(s,1).result)
s.boxes[36]=nil
put(36,".")
s.boxes[45]="B"
put(46,"+")
n=R.step(s,8)
assert(n.spread==1 and not n.boxes[45] and n.map:sub(46,46)=="+")
put(35,"+")
put(34,"F")
assert(R.step(s,8).result=="소방관이 위험해요!")
s=R.start(4)
s.pos=19
s.waiting=1
s.ap=1
put(20,"C")
n=R.step(s,1)
assert(n.phase==2 and n.ap==0 and n.clock==3 and not n.result)
s.ap=20
assert(R.step(s,1).clock==10)
s=R.start(3)
s.pos=43
n=assert(R.step(s,-1,"pull"))
assert(n.boxes[43] and n.pos==42)
assert(not R.step(s,1).map:find("F"))
s=R.start(2)
s.pos=35
assert(not R.step(s,1))
n=R.step(s,1,"use")
assert(n.map:sub(36,36)=="~" and n.pos==35)
assert(require("src.game.score")({level=1,used=21,rescueUsed=11,spread=1}).total==920)
print("OK")
return paths
