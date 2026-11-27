-- main.lua
-- 遊戲本體。LÖVE 的運作方式：
--   love.load() 啟動時跑一次
--   然後每一幀重複： love.update(dt)  ->  love.draw()
-- 60 FPS 大約就是每秒更新 60 次、畫 60 次。

local elapsed = 0  -- 遊戲已經執行了幾秒
local frames = 0   -- 已經畫了幾幀

function love.load()
    -- 初始值全部放在這裡：啟動時執行一次。
    elapsed = 0
    frames = 0
    love.graphics.setBackgroundColor(0.10, 0.10, 0.15)  -- 數值 0~1，不是 0~255
end

function love.update(dt)
    -- 每幀執行一次，負責「改變遊戲狀態」。
    -- dt = delta time = 上一幀到這一幀過了幾秒（60 FPS 約 0.0167 秒）。
    elapsed = elapsed + dt
    frames = frames + 1
end

function love.draw()
    -- 每幀執行一次，只負責「畫」，不要在這裡修改狀態。
    love.graphics.print(string.format("elapsed %.2f s   frames %d", elapsed, frames), 50, 70)
end
