local session=require("src.game.session")
local layout=require("src.view.layout")
local levels=require("data.levels")
local input={}
local dirs={up=-8,down=8,left=-1,right=1,w=-8,s=8,a=-1,d=1}
local held,combo=false,false
function input.cancel()
    held,combo=false,false
end
function input.keypressed(k,_,repeated)
    if repeated then return end
    local s=session.state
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
    local k=layout.pointer(s,x,y)
    if session.paused then
        if k=="return" then input.keypressed("return") end
        return
    end
    if type(k)=="string" and b==1 then input.keypressed(k)
    elseif type(k)=="number" and (math.abs(k-s.pos)==1 or math.abs(k-s.pos)==8) then
        if held then combo=true end
        if b==2 or held then session.act(k-s.pos,"pull")
        elseif b==1 then session.act(k-s.pos,s.map:sub(k,k):match("[FD]") and "use") end
    end
end
return input
