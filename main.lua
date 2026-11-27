-- main.lua
-- 這一輪新增：三個畫面（title 開始畫面 / play 主畫面 / gameover 結束畫面）
-- 以及切換它們的「狀態機」。
--
-- 核心只有一個變數：state 記住「現在在哪個畫面」。
-- love.update 和 love.draw 都先看 state，再決定要呼叫哪一個小函式。

local state = "title"     -- 只能是 "title" / "play" / "gameover"
local timeLeft = 10       -- play 畫面的倒數秒數
local fontBig = nil       -- 大字（標題）
local fontSmall = nil     -- 小字（說明）

-- 每次要開始一局時，把局內數值回復成初始值
local function resetRun()
    timeLeft = 10
end

-- 小工具：把一行文字水平置中
local function center(text, y, font)
    love.graphics.setFont(font)
    local w = font:getWidth(text)              -- 這行文字有幾像素寬
    love.graphics.print(text, (love.graphics.getWidth() - w) / 2, y)
end

local function drawTitle()
    center("GAME1", 120, fontBig)
    center("press ENTER to start", 190, fontSmall)
    center("press ESC to quit", 215, fontSmall)
end

local function drawPlay()
    center("PLAY", 110, fontBig)
    center(string.format("time left %.1f", timeLeft), 170, fontSmall)
    center("(countdown reaches 0 -> game over)", 200, fontSmall)
end

local function drawGameOver()
    center("GAME OVER", 120, fontBig)
    center("press R to go back to title", 190, fontSmall)
    center("press ESC to quit", 215, fontSmall)
end

function love.load()
    love.graphics.setBackgroundColor(0.10, 0.10, 0.15)  -- 0~1，不是 0~255

    -- 字型只建立一次就好，不要在 draw 裡面每幀新建（浪費記憶體與時間）
    fontBig = love.graphics.newFont(28)
    fontSmall = love.graphics.newFont(14)

    state = "title"
    resetRun()
end

-- love.keypressed 是「按下的那一次」才呼叫，不是每幀都呼叫。
-- 選單切換一定要用它：如果用 love.keyboard.isDown 檢查，
-- 按住 Enter 不放就會每幀觸發一次，畫面會亂跳。
function love.keypressed(key)
    if state == "title" then
        if key == "return" or key == "kpenter" or key == "space" then
            state = "play"
            resetRun()
        elseif key == "escape" then
            love.event.quit()
        end

    elseif state == "play" then
        if key == "escape" then
            love.event.quit()
        end

    else  -- state == "gameover"
        if key == "r" then
            state = "title"
            resetRun()
        elseif key == "escape" then
            love.event.quit()
        end
    end

    -- conf.lua 裡 console = true，所以狀態變化會印在黑色控制台
    print("state = " .. state)
end

function love.update(dt)
    -- 只有 play 畫面需要倒數；其他畫面現在的 update 沒有事要做
    if state == "play" then
        timeLeft = timeLeft - dt      -- 用 dt 不用 1，幀率不同才會跑得一样快
        if timeLeft <= 0 then
            timeLeft = 0
            state = "gameover"        -- 倒數結束就進結束畫面
        end
    end
end

function love.draw()
    love.graphics.setColor(1, 1, 1)   -- 文字顏色（0~1）

    if state == "title" then
        drawTitle()
    elseif state == "play" then
        drawPlay()
    else
        drawGameOver()
    end

    -- 除錯列：永遠顯示目前 state，方便確認狀態機有沒有正常切換
    love.graphics.setFont(fontSmall)
    love.graphics.setColor(0.5, 0.5, 0.5)
    love.graphics.print("state: " .. state, 8, 340)
end
