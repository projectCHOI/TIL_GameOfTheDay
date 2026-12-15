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
        if nextState.saved > current.saved then assets.play("rescue") end
    end
end

return session
