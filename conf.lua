-- conf.lua
-- LÖVE 啟動時「最先」讀的檔案，用來設定視窗和引擎行為。
-- 它只跑一次，跑完才會輪到 love.load / love.update / love.draw。
-- 函式的參數 t 就是 LÖVE 準備好的「設定表」，改 t 裡面的欄位就是改設定。

function love.conf(t)
    t.title = "Game1"          -- 視窗標題（寫在專案層也有效）
    t.window.title = "Game1 教學"
    t.window.width = 1280       -- 視窗寬（像素）
    t.window.height = 768      -- 視窗高（像素）
    t.window.resizable = false -- 不讓視窗被拖曳縮放，座標才不会跑掉
    t.console = true           -- Windows 上同時開控制台，print 與錯誤訊息看得到
end
