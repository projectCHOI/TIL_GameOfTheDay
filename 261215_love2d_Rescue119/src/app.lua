local assets = require("src.core.assets")
local session = require("src.game.session")
local input = require("src.input")
local screen = require("src.view.screen")
local app = {}

function app.load()
    love.keyboard.setKeyRepeat(false)
    session.load()
    assets.play("music", true)
end

function app.draw()
    screen.draw(session.state, session.message, session.expires,session)
end

app.keypressed = input.keypressed
app.mousepressed = input.mousepressed
app.keyreleased = input.keyreleased
function app.focus(focused) if not focused then input.cancel() end end
return app
