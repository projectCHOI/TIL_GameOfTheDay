local session=require("src.game.session")
local layout=require("src.view.layout")
local levels=require("data.levels")
local input={}
local selectView=require("src.view.select")
local held,combo=false,false
function input.cancel()
    held,combo=false,false
end
function input.keypressed(k,_,repeated)
    if repeated then return end
    local s=session.state
    local dirs={up=-s.w,down=s.w,left=-1,right=1,w=-s.w,s=s.w,a=-1,d=1}
    if k=="m" then
        input.cancel()
        if session.cursor then session.cursor=nil else session.cursor=s.level end
        return
    end
    if session.cursor then
        local delta=({up=-5,down=5,left=-1,right=1})[k]
        if delta then session.cursor=math.max(1,math.min(session.unlocked,session.cursor+delta))
        elseif k=="return" or k=="kpenter" then session.reset(session.cursor) end
        return
    end
    if k=="return" or k=="kpenter" then
        input.cancel()
        if s.score then session.reset(s.level%#levels+1)
        elseif s.result then session.reset(s.level)
        else session.paused=not session.paused end
        return
    end
    if session.paused then return end
    if k=="space" then held=true combo=false
    elseif dirs[k] then
        if held then combo=true end
        session.act(dirs[k],held and "pull" or nil)
    else
        input.cancel()
        if k=="z" then session.undo()
        elseif k=="y" then session.redo()
        elseif k=="r" then session.reset(s.level)
        elseif levels[tonumber(k)] then session.reset(tonumber(k)) end
    end
end
function input.keyreleased(k)
    if k~="space" then return end
    if held and not combo then session.act(session.state.face,"use") end
    input.cancel()
end
function input.mousepressed(x,y,b)
    local s=session.state
    if session.cursor then
        local i=selectView.pick(session,x,y)
        if i=="m" then input.keypressed("m")
        elseif i and i<=session.unlocked then session.reset(i) end
        return
    end
    local k=layout.pointer(s,x,y)
    if session.paused then
        if k=="return" then input.keypressed("return") end
        return
    end
    if type(k)=="string" and b==1 then input.keypressed(k)
    elseif type(k)=="number" and (math.abs(k-s.pos)==1 or math.abs(k-s.pos)==s.w) then
        if held then combo=true end
        if b==2 or held then session.act(k-s.pos,"pull")
        elseif b==1 then session.act(k-s.pos,s.map:sub(k,k):match("[FD]") and "use") end
    end
end
return input
