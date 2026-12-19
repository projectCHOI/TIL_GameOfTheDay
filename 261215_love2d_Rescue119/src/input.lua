local levels = require("data.levels")
local session = require("src.game.session")
local layout = require("src.view.layout")
local input = {}
local dirs={up=-8,down=8,left=-1,right=1,w=-8,s=8,a=-1,d=1}
function input.keypressed(k)
    local s = session.state
    if dirs[k] and not s.leaving then session.act(dirs[k])
    elseif k == "z" then session.undo()
    elseif k == "r" then session.reset(s.level)
    elseif k == "return" and s.result == "구조 완료" then session.reset(s.level % #levels + 1)
    elseif levels[tonumber(k)] then session.reset(tonumber(k)) end
end

function input.mousepressed(x,y,button)
    if button ~= 1 then return end
    local s = session.state
    local k = layout.pointer(s,x,y)
    if type(k) == "string" then
        input.keypressed(k)
    elseif k and (math.abs(k-s.pos)==1 or math.abs(k-s.pos)==8) then
        session.act(k-s.pos)
    end
end
return input
