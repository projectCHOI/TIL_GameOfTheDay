local files = require("data.assets")
local assets = {}
local cache = {}

local function get(name, kind, size)
    local key = kind .. "/" .. name .. "/" .. tostring(size)
    if cache[key] == nil then
        local path = "assets/" .. assert(files[name], name)
        if kind == "font" then
            if not love.filesystem.getInfo(path,"file") then path="assets/fonts/font.ttf" end
            cache[key] = love.graphics.newFont(path, size)
        elseif not love.filesystem.getInfo(path, "file") then
            cache[key] = false
        elseif kind == "image" then
            cache[key] = love.graphics.newImage(path)
        elseif love.audio then
            cache[key] = love.audio.newSource(path, kind)
        else
            cache[key] = false
        end
    end
    return cache[key]
end

function assets.font(size) return get("font", "font", size) end
function assets.image(name) return get(name, "image") end

function assets.play(name, loop)
    local source = get(name, loop and "stream" or "static")
    if source then
        source:stop()
        source:setLooping(loop or false)
        source:play()
    end
end

return assets
