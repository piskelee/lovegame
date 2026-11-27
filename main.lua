-- main.lua
-- 這一輪把「漸層跳轉」搬出去成 fade.lua，所以 main.lua 只剩狀態機與派工。
--
-- 目前這個專案有四組檔案，每組只管一件事：
--   main.lua          流程：state + screens 對照表，把 update / draw / keypressed 派給目前畫面
--   fade.lua          漸層跳轉的動畫與遮罩（不知道有哪些畫面，也不改 state）
--   theme.lua         共用的顏色、字型、置中小工具
--   screens/*.lua     三個畫面，各自畫自己的東西、決定自己要去哪個畫面
--
-- 跳轉的分工：畫面回傳「想去哪」→ main.lua 檢查那個畫面存在 → 交給 fade.start 排淡出
-- → fade 走到全黑時把目標交還 main.lua → main.lua 才真的改 state 並叫 enter()。

local theme = require("theme")
local fade  = require("fade")

-- 畫面名稱 -> 模組。鍵就是 state 會出現的值。
local screens = {
    title    = require("screens.title"),
    play     = require("screens.play"),
    gameover = require("screens.gameover"),
}

local state = "title"     -- 只能是 "title" / "play" / "gameover"

-- 唯一的跳轉入口：名稱存在才排淡出（不直接改 state）。
local function goTo(name)
    if not screens[name] then
        print("錯誤：不存在的畫面名稱 " .. tostring(name))
        return
    end
    fade.start(name)
end

function love.load()
    love.graphics.setBackgroundColor(theme.bg[1], theme.bg[2], theme.bg[3])
    theme.init()            -- 字型只建立一次

    state = "title"
    screens[state].enter()

    fade.startFromBlack()   -- 開場也走一次淡入：一開始全黑，慢慢顯現
end

-- love.keypressed 是「按下的那一次」才呼叫，不是每幀都呼叫。
-- 選單切換一定要用它：如果用 love.keyboard.isDown 檢查，
-- 按住 Enter 不放就會每幀觸發一次，畫面會亂跳。
function love.keypressed(key)
    -- ESC 隨時直接離開，不必等淡出跑完
    if key == "escape" then
        love.event.quit()
        return
    end

    -- 淡出進行中（fade.busy() 是 true）先把按鍵忽略：
    -- 否則連按兩次 Enter 會排兩次隊，畫面會跳過頭。
    if fade.busy() then
        return
    end

    -- 交給目前的畫面判斷，它只會回傳「想去哪個畫面」
    local target = screens[state].keypressed(key)
    if target then
        goTo(target)
    end

    -- conf.lua 裡 console = true，所以狀態變化會印在黑色控制台
    print("state = " .. state)
end

function love.update(dt)
    -- 1) 遮罩交給 fade 推進。它只在全黑那一幀回傳目標名稱。
    local switchedTo = fade.update(dt)
    if switchedTo then
        state = switchedTo
        screens[state].enter()      -- 進場時讓那個畫面自己重置局內數值
        print("state = " .. state)
    end

    -- 2) 跳轉過程中不呼叫畫面的 update（所以倒數會暫停）
    if not fade.busy() then
        local target = screens[state].update(dt)
        if target then
            goTo(target)            -- 一樣只排行程，這幀不會立刻換畫面
        end
    end
end

function love.draw()
    screens[state].draw()

    -- 漸層遮罩：蓋一層黑色半透明矩形，厚度由 fade.overlayAlpha() 決定
    fade.drawOverlay()

    -- 除錯列：畫在遮罩「上面」，所以跳轉過程中也看得到 state 與 fade.phase
    love.graphics.setFont(theme.fontSmall)
    theme.setColor(theme.debug)
    love.graphics.print(string.format("state: %-9s fade: %s", state, fade.phase),
                        theme.debugPos[1], theme.debugPos[2])
end
