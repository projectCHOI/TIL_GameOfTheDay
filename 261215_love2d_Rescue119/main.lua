local app = require("src.app")

love.load = app.load
love.update = app.update
love.draw = app.draw
love.keypressed = app.keypressed
love.mousepressed = app.mousepressed
