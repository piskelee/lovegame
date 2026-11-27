-- screens/play.lua
-- 主畫面：倒數 TOTAL 秒。倒數的資料留在這個檔案裡，main.lua 不需要知道它。

local theme = require("theme")

local Play = {}

local TOTAL = 10            -- 一局幾秒
local timeLeft = TOTAL      -- 局內數值（每次 enter 重置）

-- main.lua 在遮罩全黑、真的換到這個畫面時呼叫：把局內數值回復成初始值
function Play.enter()
    timeLeft = TOTAL
end

function Play.update(dt)
    timeLeft = timeLeft - dt        -- 用 dt 不用 1，幀率不同才會跑得一樣快
    if timeLeft <= 0 then
        timeLeft = 0
        return "gameover"           -- 請 main.lua 淡出到結束畫面
    end
    return nil
end

function Play.draw()
    theme.setColor(theme.text)
    theme.center("PLAY", 110, theme.fontBig)
    theme.center(string.format("time left %.1f", timeLeft), 170, theme.fontSmall)
    theme.center("(countdown reaches 0 -> game over)", 200, theme.fontSmall)
end

function Play.keypressed(key)
    return nil                      -- 主畫面沒有跳轉按鍵（ESC 由 main.lua 處理）
end

return Play
