-- fade.lua
-- 「漸層跳轉」整個獨立成這一個檔案：動畫、遮罩、幾秒走完，全部由它管。
--
-- 它不知道有哪些畫面、也不改 state。它只負責兩件事：
--   1) 別人叫 fade.start("play") 就是「請排一次淡出，淡出跑完後告訴我該換到 play」
--   2) fade.update(dt) 只有在「遮罩全黑、該換畫面」的那一幀會回傳那個目標名稱，
--      其他幀回傳 nil。換不換畫面、換到哪裡，是 main.lua 的決定。
--
-- 這樣 fade.lua 可以原封不動搬給別的專案用。

local theme = require("theme")   -- 遮罩顏色交給 theme 管

local fade = {}

fade.time = 0.35      -- 單程秒數：淡出 0.35 秒、淡入 0.35 秒（一次跳轉共 0.7 秒）
fade.phase = "in"     -- "in" 淡入中（遮罩由全黑變透明）/ "out" 淡出中（由透明變全黑）

local elapsed = 0     -- 這一個單程已經走了幾秒（0 ~ fade.time）
local target  = nil   -- 淡出跑完後該換到哪個畫面；nil 表示「目前沒有在跳轉」

-- 排一次「先淡出，跑完再換到 to」。已經在跳轉中就忽略，
-- 否則連按兩次 Enter 會排兩次隊，畫面會跳過頭。
function fade.start(to)
    if target then return end
    target = to
    fade.phase = "out"
    elapsed = 0
    print("fade out -> " .. to)
end

-- 開場用：一開始全黑，fade.time 秒內慢慢顯現（沒有目標，只是淡入）。
function fade.startFromBlack()
    target = nil
    fade.phase = "in"
    elapsed = 0
end

-- 淡出還在跑、畫面還沒換 = true。main.lua 用它決定要不要忽略按鍵、要不要暫停畫面的 update。
function fade.busy()
    return target ~= nil
end

-- 每幀推進。回傳值：
--   目標名稱字串 → 這一幀遮罩剛走到全黑，main.lua 就在此刻換 state
--   nil          → 其餘所有幀（含淡入中、靜止狀態）
function fade.update(dt)
    elapsed = elapsed + dt

    if fade.phase == "out" then
        if elapsed >= fade.time then
            local to = target
            target = nil          -- 交還控制權：從這一幀起 fade.busy() 變 false
            fade.phase = "in"
            elapsed = 0
            return to
        end
    elseif elapsed > fade.time then
        elapsed = fade.time       -- 淡入跑完就停在「完全透明」，不要再往上累加
    end

    return nil
end

-- 這一幀該蓋多厚的黑色遮罩：0 = 畫面完全看得見，1 = 全黑。
-- 注意 elapsed 是除以 fade.time 得來的，所以 fade.time 不要設成 0（除零會得到 inf/nan）。
function fade.overlayAlpha()
    local k = elapsed / fade.time
    if k > 1 then k = 1 end
    if fade.phase == "out" then
        return k                  -- 0 → 1：越變越黑
    end
    return 1 - k                  -- 1 → 0：慢慢顯現
end

-- 蓋一層黑色半透明矩形蓋滿整個視窗；alpha 小到幾乎看不見就乾脆不畫。
function fade.drawOverlay()
    local alpha = fade.overlayAlpha()
    if alpha <= 0.001 then return end
    love.graphics.setColor(theme.fade[1], theme.fade[2], theme.fade[3], alpha)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
end

return fade
