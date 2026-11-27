-- theme.lua
-- 共用的「外觀」：背景色、文字色、兩個字型、水平置中小工具。
-- 三個畫面都 require 同一份，字型因此只建立一次。

local theme = {}

theme.bg       = { 0.10, 0.10, 0.15 }   -- 背景色（0~1，不是 0~255）
theme.text     = { 1, 1, 1 }            -- 一般文字
theme.debug    = { 0.5, 0.5, 0.5 }      -- 除錯列
theme.fade     = { 0, 0, 0 }            -- 漸層遮罩的顏色（純黑；想換深藍就改這裡）

theme.fontBig   = nil                   -- 大字（標題）
theme.fontSmall = nil                   -- 小字（說明）

theme.debugPos  = { 8, 340 }            -- 除錯列的位置（視窗不可縮放，所以寫死沒問題）

-- 只會在 love.load 呼叫一次；不要在 draw 裡面每幀 newFont（浪費記憶體與時間）
function theme.init()
    theme.fontBig   = love.graphics.newFont(28)
    theme.fontSmall = love.graphics.newFont(14)
end

-- setColor 的寫法：從 { r, g, b } 一張表換成三個參數
function theme.setColor(c)
    love.graphics.setColor(c[1], c[2], c[3])
end

-- 小工具：把一行文字水平置中
function theme.center(text, y, font)
    love.graphics.setFont(font)
    local w = font:getWidth(text)                     -- 這行文字有幾像素寬
    love.graphics.print(text, (love.graphics.getWidth() - w) / 2, y)
end

return theme
