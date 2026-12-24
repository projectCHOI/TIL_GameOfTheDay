local fx=require("src.view.effects")
local rules=require("src.game.rules")
local assets=require("src.core.assets")
local session={unlocked=1,best={}}
local history={}
local function save()
    local entries={}
    for i=1,#require("data.levels") do entries[i]=session.best[i] or 0 end
    love.filesystem.write("rescue119-v05.txt",table.concat(entries,","))
end
function session.load()
    local file=love.filesystem.read("rescue119-v05.txt") or ""
    local i=1
    for value in file:gmatch("%d+") do
        if i>#require("data.levels") or tonumber(value)<600 or tonumber(value)>1000 then break end
        session.best[i]=tonumber(value)
        i=i+1
    end
    session.unlocked=math.min(i,#require("data.levels"))
    session.reset(1)
end
function session.hint(text)
    session.message=text
    session.expires=love.timer.getTime()+2
end
function session.reset(i)
    if i>session.unlocked then return session.hint("먼저 앞 단계를 완료해요.") end
    history={}
    fx.clear()
    session.state=rules.start(i)
    session.message=nil
    session.paused=false
end
function session.undo()
    session.state=table.remove(history) or session.state
    session.message=nil
    fx.clear()
end
function session.act(d,mode)
    local old=session.state
    if session.paused or old.result then return end
    local s,why=rules.step(old,d,mode)
    if not s then
        if mode~="pull" then old.face=d end
        return session.hint(why)
    end
    history[#history+1]=old
    session.state=s
    session.message=nil
    fx.start(old,s,d)
    if s.event=="join" or s.score then assets.play("rescue") end
    if s.score then
        session.best[s.level]=math.max(session.best[s.level] or 0,s.score.total)
        session.unlocked=math.max(session.unlocked,math.min(s.level+1,#require("data.levels")))
        save()
    end
end
return session
