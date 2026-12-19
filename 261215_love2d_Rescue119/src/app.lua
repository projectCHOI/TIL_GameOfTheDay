local assets = require("src.core.assets")
local session = require("src.game.session")
local input = require("src.input")
local screen = require("src.view.screen")
local app = {}

function app.load()
    session.reset(1)
    assets.play("music", true)
end

function app.draw()
    screen.draw(session.state, session.message, session.expires)
end

app.keypressed = input.keypressed
app.mousepressed = input.mousepressed
app.update = session.update
return app
