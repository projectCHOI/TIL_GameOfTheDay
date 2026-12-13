local BUTTON_WIDTH = 160
local BUTTON_HEIGHT = 48
local TOP_MARGIN = 12
local PRESS_DURATION = 0.2
local SHAKE_DISTANCE = 6
local SHAKE_CYCLES = 3
local MENU_SIZE = 48
local ROW_HEIGHT = 48
local SLIDE_DURATION = 0.18
local FONT_PATH = "assets/fonts/SLEIGothicOTF.otf"
local MENU_FONT_SIZE = 16

local activeSidebar
local sidebarOpen = false
local sidebarProgress = 0
local toggles = {false, false, false}
local spawnEffects = {"기본 낙하", "반동 착지"}
local selectedEffect = 1
local dice = {}
local DROP_DURATION = 0.55
local BOUNCE_DURATION = 0.30
local pipOffsets = {{0.24, 0.24}, {0.76, 0.24}, {0.24, 0.50}, {0.76, 0.50},
    {0.24, 0.76}, {0.76, 0.76}}
local dieFaces = {
    {color = {0.99, 0.99, 1}, origin = {-0.68, -0.34}, u = {0.68, -0.30}, v = {0.68, 0.30}, pips = {1, 2, 3, 4, 5, 6}},
    {color = {0.91, 0.92, 0.94}, origin = {-0.68, -0.34}, u = {0.68, 0.30}, v = {0, 0.70}, pips = {1, 2, 5, 6}},
    {color = {0.81, 0.83, 0.86}, origin = {0, -0.04}, u = {0.68, -0.30}, v = {0, 0.70},
        pips = {1, 6}, centerPip = true},
}
local menuFont

local normalColor = {1, 1, 56 / 255, 1}
local pressedColor = {146 / 255, 1, 56 / 255, 1}
local buttons = {
    {label = "주사위 추가", atBottom = false, pressTime = PRESS_DURATION},
    {label = "주사위 삭제", atBottom = true, pressTime = PRESS_DURATION},
}

local function safeArea()
    if love.window.getSafeArea then
        return love.window.getSafeArea()
    end
    return 0, 0, love.graphics.getDimensions()
end

local function buttonBounds(button)
    local safeX, safeY, safeWidth, safeHeight = safeArea()
    local width = math.min(BUTTON_WIDTH, math.max(1, safeWidth - 2 * (MENU_SIZE + 2 * TOP_MARGIN + SHAKE_DISTANCE)))
    local x = safeX + (safeWidth - width) / 2
    local y = safeY + TOP_MARGIN
    if button.atBottom then
        y = safeY + safeHeight - TOP_MARGIN - BUTTON_HEIGHT
    end
    return x, y, width, BUTTON_HEIGHT
end

local function contains(x, y, left, top, width, height)
    return x >= left and x <= left + width and y >= top and y <= top + height
end

local function menuPosition(side)
    local x, y, width = safeArea()
    if side == "right" then
        x = x + width - MENU_SIZE - TOP_MARGIN
    else
        x = x + TOP_MARGIN
    end
    return x, y + TOP_MARGIN
end

local function sidebarLayout()
    local safeX, safeY, safeWidth = safeArea()
    local screenWidth = love.graphics.getWidth()
    local width = math.min(280, safeWidth * 0.78)
    local progress = 1 - (1 - sidebarProgress)^3
    local edge = TOP_MARGIN
    local panelX, panelWidth = 0, (safeX + width) * progress
    local rowX = panelWidth - width + edge
    if activeSidebar == "right" then
        local rightInset = screenWidth - safeX - safeWidth
        panelWidth = (rightInset + width) * progress
        panelX = screenWidth - panelWidth
        rowX = panelX + edge
    end
    local rowWidth = width - 2 * edge
    local iconX = activeSidebar == "right" and rowX + rowWidth - MENU_SIZE or rowX
    return panelX, panelWidth, rowX, safeY + TOP_MARGIN, rowWidth, iconX
end

local function rowTop(top, index)
    return top + MENU_SIZE + 8 + (index - 1) * ROW_HEIGHT
end

local function handlePress(x, y)
    if sidebarOpen then
        if sidebarProgress == 0 then