local fx=require("src.view.effects")
local rules=require("src.game.rules")
local assets=require("src.core.assets")
local session={unlocked=1,best={}}
local progress=require("src.core.progress")
local history,future={},{}
function session.load()
    session.best,session.unlocked=progress.read()
    session.reset(session.unlocked)
end
function session.hint(text)
    session.message=text
    session.expires=love.timer.getTime()+2
end
function session.reset(i)
    if i>session.unlocked then return session.hint("먼저 앞 단계를 완료해요.") end
    history,future={},{}
    session.cursor=nil
    fx.clear()
    session.state=rules.start(i)
    session.message=nil
    session.paused=false
end
function session.undo()
    if #history==0 then return end
    future[#future+1]=session.state
    session.state=table.remove(history)
    session.message=nil
    fx.clear()
end
function session.redo()
    if #future==0 then return end
    history[#history+1]=session.state
    session.state=table.remove(future)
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
    future={}
    history[#history+1]=old
    session.state=s
    session.message=nil
    fx.start(old,s,d)
    if s.event=="join" or s.score then assets.play("rescue") end
    if s.score then
        session.best[s.level]=math.max(session.best[s.level] or 0,s.score.total)
        session.unlocked=math.max(session.unlocked,math.min(s.level+1,#require("data.levels")))
        session.saveFailed=not progress.write(session.best)
    end
end
return session
