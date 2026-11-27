-- screens/title.lua
-- 開始畫面：畫標題，以及「按 Enter / Space 就回傳 "play"」。
-- 畫面自己不換 state，只回傳想去哪個畫面，交給 main.lua 處理。

local theme = require("theme")

local Title = {}

-- 換到這個畫面時（遮罩全黑那一刻）被呼叫；開始畫面沒有局內數值要重置
function Title.enter()
end

function Title.update(dt)
    return nil            -- nil = 不改畫面；回傳畫面名稱 = 請 main.lua 排一次淡出跳轉
end

function Title.draw()
    theme.setColor(theme.text)
    theme.center("GAME1", 120, theme.fontBig)
    theme.center("press ENTER to start", 190, theme.fontSmall)
    theme.center("press ESC to quit", 215, theme.fontSmall)
end

-- 注意：ESC 不會走到這裡，main.lua 已經先攔掉（直接離開遊戲）
function Title.keypressed(key)
    if key == "return" or key == "kpenter" or key == "space" then
        return "play"
    end
    return nil
end

return Title
