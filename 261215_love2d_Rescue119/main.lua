local app = require("src.app")


love.load = app.load
love.keyreleased = app.keyreleased
love.focus = app.focus
love.draw = app.draw
love.keypressed = app.keypressed
love.mousepressed = app.mousepressed
