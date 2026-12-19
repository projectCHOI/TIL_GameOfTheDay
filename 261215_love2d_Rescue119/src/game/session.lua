local fx = require("src.view.effects")
local rules = require("src.game.rules")
local assets = require("src.core.assets")
local session = {}
local history

function session.reset(index)
    fx.clear()
    session.state = rules.start(index)
    history = {}
    session.message = nil
end

function session.undo()
    while session.state.leaving and #history>0 do
        session.state=table.remove(history)
        if not session.state.leaving then fx.clear() session.message=nil return end
    end
    fx.clear()
    session.state = table.remove(history) or session.state
    session.message = nil
end

function session.act(direction)
    local current = session.state
    local nextState, reason = rules.step(current, direction)
    session.message = reason
    session.expires = love.timer.getTime() + 1.6
    if nextState then
        fx.start(current, nextState, direction)
        history[#history + 1] = current
        session.state = nextState
        session.delay=.48
        if nextState.saved > current.saved then assets.play("rescue") end
    end
end

function session.update(dt)
    local s=session.state
    if s and s.leaving and not s.result then
        session.delay=session.delay-dt
        if session.delay<=0 then session.act(0) end
    end
end

return session
