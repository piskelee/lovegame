-- screens/gameover.lua
-- 結束畫面：按 R 回開始畫面。倒數已經歸零這件事，由 play.lua 負責，這裡只是結果。

local theme = require("theme")

local GameOver = {}

-- 結束畫面不需要重置任何東西（play 的 timeLeft 保留 0，下次進 play 才會重置）
function GameOver.enter()
end

function GameOver.update(dt)
    return nil
end

function GameOver.draw()
    theme.setColor(theme.text)
    theme.center("GAME OVER", 120, theme.fontBig)
    theme.center("press R to go back to title", 190, theme.fontSmall)
    theme.center("press ESC to quit", 215, theme.fontSmall)
end

function GameOver.keypressed(key)
    if key == "r" then
        return "title"
    end
    return nil
end

return GameOver
