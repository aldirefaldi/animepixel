-- Anime Pixel Legends - My Hub v0.10 NO KEY - UI NATIVE
-- Baru di v0.10 (permintaan user 7 Des 12:17): Mitos/Legendaris di-PIN di ATAS,
-- Epik/Langka di bawah garis pemisah, jadi Mitos tidak kegeser Langka.
-- Perbaikan dari v0.8 (permintaan user 7 Des 12:16): tampilkan SEMUA hasil
-- gacha, bukan cuma Mitos/Legendaris. Epik, Langka, dll sekarang masuk
-- daftar + counter. Juga perbaiki double-count di parser v0.8.
-- Perbaikan dari v0.7 (laporan user 7 Des 12:14):
-- User dapat Asta (ANTI-MAGIC SWORDSMAN, Mitos) di pity, tapi Hasil Gacha
-- tetap 0. Penyebab paling mungkin:
-- 1. Roll x10 mengembalikan 10 hero sekaligus. Parser v0.7 cuma cek hero
--    PERTAMA (res[1]). Kalau Mitos-nya di posisi ke-2..10, kelewat.
-- 2. Return InvokeServer mungkin bukan langsung hero, tapi hero dikirim
--    lewat RemoteEvent terpisah. v0.7 tidak mendengarkan event itu.
-- Perbaikan v0.8:
-- - Parser baru: scan SEMUA isi tabel hasil roll secara rekursif (semua
--   10 hero di x10), bukan cuma yang pertama. Setiap Mitos/Legendaris
--   yang ketemu masuk daftar.
-- - Listener RemoteEvent: hub juga dengarkan semua RemoteEvent di
--   ReplicatedStorage.Remotes, kalau ada event yang membawa hero Mitos /
--   Legendaris, langsung masuk daftar juga.
-- - Debug terlihat di hub: label "Debug terakhir" nunjukin raw return
--   roll terakhir (dipotong), jadi user bisa screenshot tanpa buka Console.
-- - Catat manual: kalau auto masih gagal, ketik nama hero di kotak manual
--   lalu tap "+ Mitos" / "+ Legendaris" - langsung masuk daftar, tanpa
--   execute ulang. Buat catat Asta yang tadi kelewat.
-- Tanpa loadstring luar. Copy semua file ini -> paste di Delta -> Execute.

print("[MyHub v0.10] Script mulai di-execute...")

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local RollRemote = nil
local remotesFolder = nil
local okFind, rf = pcall(function()
    return ReplicatedStorage:WaitForChild("Remotes", 5)
end)
if okFind then remotesFolder = rf end
if remotesFolder then RollRemote = remotesFolder:FindFirstChild("Roll") end
print("[MyHub v0.10] Roll remote ketemu:", RollRemote ~= nil)

local BannerMode = "limited"
local FeaturedId = "tempest"
local FeaturedAuto = false
local RollAmount = 1
local AutoRoll = false
local isRolling = false
local RollCount = _G.MyHubRollCount or 0
local LastDebug = "Belum ada roll di sesi ini."

local HistoryTop = _G.MyHubHistoryTop or {}
local HistoryRest = _G.MyHubHistoryRest or {}
_G.MyHubHistoryTop = HistoryTop
_G.MyHubHistoryRest = HistoryRest
-- Migrasi daftar lama (campur) ke atas/bawah
if _G.MyHubHistory and #HistoryTop == 0 and #HistoryRest == 0 then
    for _, v in ipairs(_G.MyHubHistory) do
        if tostring(v):find("Mitos") or tostring(v):find("Legendaris") then
            table.insert(HistoryTop, v)
        else
            table.insert(HistoryRest, v)
        end
    end
    _G.MyHubHistory = nil
end
local History = HistoryTop -- kompatibilitas: kode lama yang pakai History = daftar atas
local MythicCount = _G.MyHubMythicCount or 0
local LegendaryCount = _G.MyHubLegendCount or 0
local EpicCount = _G.MyHubEpicCount or 0
local RareCount = _G.MyHubRareCount or 0

local function normRarity(raw)
    if raw == nil then return nil end
    local s = tostring(raw):lower()
    if s:find("mitos") or s:find("mythic") then return "Mitos" end
    if s:find("legend") then return "Legendaris" end
    if s:find("epik") or s:find("epic") then return "Epik" end
    if s:find("langka") or s:find("rare") then return "Langka" end
    return nil
end

local function getField(t, ...)
    if type(t) ~= "table" then return nil end
    for _, k in ipairs({...}) do
        if t[k] ~= nil then return t[k] end
    end
    return nil
end

local function addHistory(name, rarity)
    if rarity == nil then return false end
    if rarity == "Mitos" then MythicCount = MythicCount + 1
    elseif rarity == "Legendaris" then LegendaryCount = LegendaryCount + 1
    elseif rarity == "Epik" then EpicCount = EpicCount + 1
    elseif rarity == "Langka" then RareCount = RareCount + 1 end
    _G.MyHubMythicCount = MythicCount
    _G.MyHubLegendCount = LegendaryCount
    _G.MyHubEpicCount = EpicCount
    _G.MyHubRareCount = RareCount
    if rarity == "Mitos" or rarity == "Legendaris" then
        table.insert(HistoryTop, 1, rarity .. " - " .. tostring(name or "???"))
        if #HistoryTop > 6 then table.remove(HistoryTop) end
    else
        table.insert(HistoryRest, 1, rarity .. " - " .. tostring(name or "???"))
        if #HistoryRest > 6 then table.remove(HistoryRest) end
    end
    print("[MyHub v0.10] DAPAT " .. rarity .. ": " .. tostring(name))
    return true
end

-- Scan satu tabel hero, return name, rarity
local function parseSingle(t)
    if type(t) ~= "table" then return nil, nil end
    local name = getField(t, "Name", "name", "Character", "character", "Hero", "hero", "Id", "id", "DisplayName")
    local stars = getField(t, "Stars", "stars", "Star", "star")
    if stars then
        local n = tonumber(stars)
        if n == 6 then return name, "Mitos" end
        if n == 5 then return name, "Legendaris" end
        if n == 4 then return name, "Epik" end
    end
    local rar = getField(t, "Rarity", "rarity", "Tier", "tier")
    if rar then return name, normRarity(rar) end
    -- nama bisa jadi key? atau string di dalam tabel
    return name, nil
end

-- Scan rekursif SEMUA hero di hasil roll (penting buat x10)
local function scanForHeroes(t, depth, visited)
    if type(t) ~= "table" then return 0 end
    if depth > 3 then return 0 end
    if visited[t] then return 0 end
    visited[t] = true
    local name, rarity = parseSingle(t)
    if rarity then
        if addHistory(name, rarity) then return 1 end
        return 0
    end
    local added = 0
    for _, v in pairs(t) do
        if type(v) == "table" then
            added = added + scanForHeroes(v, depth + 1, visited)
        elseif type(v) == "string" then
            local r = normRarity(v)
            if r then
                local n = name or (type(t[1]) == "string" and t[1] or nil)
                if addHistory(n or v, r) then added = added + 1 end
                break
            end
        end
    end
    return added
end

local function doRoll()
    if not RollRemote then return false end
    if isRolling then return false end
    isRolling = true
    local ok, res = pcall(function()
        if BannerMode == "limited" then
            return RollRemote:InvokeServer(RollAmount, "cloverrivals", nil, nil, "normal")
        elseif BannerMode == "standard" then
            if FeaturedAuto then
                return RollRemote:InvokeServer(RollAmount, nil, nil, nil, "normal")
            else
                return RollRemote:InvokeServer(RollAmount, nil, nil, FeaturedId, "normal")
            end
        else
            return RollRemote:InvokeServer(RollAmount, nil, nil, nil, "normal")
        end
    end)
    isRolling = false
    if ok then
        RollCount = RollCount + 1
        _G.MyHubRollCount = RollCount
        local okJ, js = pcall(function() return HttpService:JSONEncode(res) end)
        local raw = okJ and js or tostring(res)
        LastDebug = "Roll #" .. tostring(RollCount) .. ": " .. string.sub(raw, 1, 120)
        print("[MyHub v0.10] Roll return raw:", raw)
        local visited = {}
        local added = 0
        if type(res) == "table" then
            added = scanForHeroes(res, 0, visited)
        elseif type(res) == "string" then
            local r = normRarity(res)
            if r then addHistory(res, r) added = 1 end
        end
        if added == 0 then
            print("[MyHub v0.10] Tidak ada hasil terbaca di return ini. Cek Debug di hub.")
        end
    else
        LastDebug = "Roll gagal: " .. tostring(res)
        print("[MyHub v0.10] Roll gagal:", tostring(res))
    end
    return ok
end

-- Listener RemoteEvent: tangkap hasil summon yang dikirim lewat event,
-- bukan lewat return InvokeServer.
local function hookRemoteEvents()
    if not remotesFolder then return end
    pcall(function()
        for _, rem in pairs(remotesFolder:GetDescendants()) do
            if rem:IsA("RemoteEvent") then
                rem.OnClientEvent:Connect(function(...)
                    local args = {...}
                    for _, a in ipairs(args) do
                        if type(a) == "table" then
                            local visited = {}
                            scanForHeroes(a, 0, visited)
                        end
                    end
                end)
            end
        end
    end)
    print("[MyHub v0.10] Listener RemoteEvent dipasang.")
end

local function scanFeatured()
    print("[MyHub v0.10] Scan featured standar...")
    pcall(function()
        local found = 0
        for _, v in pairs(ReplicatedStorage:GetDescendants()) do
            if v:IsA("StringValue") then
                local val = tostring(v.Value or "")
                if val ~= "" and #val < 40 then
                    print("[Scan] StringValue:", v:GetFullName(), "=", val)
                    found = found + 1
                    if found > 30 then break end
                end
            end
        end
    end)
    print("[MyHub v0.10] Scan selesai.")
end

-- ===== UI NATIVE =====
local function getGuiParent()
    local ok, hui = pcall(gethui)
    if ok and hui then return hui end
    local ok2, core = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and core then return core end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local parent = getGuiParent()
for _, n in ipairs({"MyHubV05", "MyHubV04", "MyHubV06", "MyHubV08"}) do
    local o = parent:FindFirstChild(n)
    if o then o:Destroy() end
end
local old = parent:FindFirstChild("MyHubV10")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MyHubV10"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.Parent = parent

local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(0, 56, 0, 56)
floatBtn.Position = UDim2.new(1, -70, 0, 120)
floatBtn.BackgroundColor3 = Color3.fromRGB(230, 57, 70)
floatBtn.Text = "HUB"
floatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
floatBtn.TextSize = 16
floatBtn.Font = Enum.Font.GothamBold
floatBtn.Parent = gui
Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(0, 28)

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 280, 0, 584)
frame.Position = UDim2.new(0.5, -140, 0.5, -292)
frame.BackgroundColor3 = Color3.fromRGB(21, 29, 54)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 36)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "My Hub v0.10 [NO KEY]"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 16
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -34, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(230, 57, 70)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 14
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = frame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -24, 0, 20)
statusLabel.Position = UDim2.new(0, 12, 0, 38)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Roll: ketemu | Roll: 0x"
statusLabel.TextColor3 = Color3.fromRGB(245, 197, 24)
statusLabel.TextSize = 13
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = frame

local bannerLabel = Instance.new("TextLabel")
bannerLabel.Size = UDim2.new(1, -24, 0, 20)
bannerLabel.Position = UDim2.new(0, 12, 0, 62)
bannerLabel.BackgroundTransparency = 1
bannerLabel.Text = "Banner (pilih dulu):"
bannerLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
bannerLabel.TextSize = 13
bannerLabel.Font = Enum.Font.GothamBold
bannerLabel.TextXAlignment = Enum.TextXAlignment.Left
bannerLabel.Parent = frame

local bannerBtns = {}
for i, b in ipairs({{id="limited", text="LIMITED"}, {id="standard", text="STANDAR"}, {id="all", text="SEMUA"}}) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 78, 0, 34)
    btn.Position = UDim2.new(0, 12 + (i - 1) * 86, 0, 86)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    btn.Text = b.text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamBold
    btn.Parent = frame
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
    bannerBtns[b.id] = btn
end

local featLabel = Instance.new("TextLabel")
featLabel.Size = UDim2.new(1, -24, 0, 18)
featLabel.Position = UDim2.new(0, 12, 0, 126)
featLabel.BackgroundTransparency = 1
featLabel.Text = "Featured Standar (manual, kalau tidak AUTO):"
featLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
featLabel.TextSize = 11
featLabel.Font = Enum.Font.Gotham
featLabel.TextXAlignment = Enum.TextXAlignment.Left
featLabel.Parent = frame

local featBox = Instance.new("TextBox")
featBox.Size = UDim2.new(0, 150, 0, 32)
featBox.Position = UDim2.new(0, 12, 0, 146)
featBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
featBox.Text = "tempest"
featBox.TextColor3 = Color3.fromRGB(0, 0, 0)
featBox.TextSize = 14
featBox.Font = Enum.Font.GothamBold
featBox.ClearTextOnFocus = false
featBox.Parent = frame
Instance.new("UICorner", featBox).CornerRadius = UDim.new(0, 8)

local updateBtn = Instance.new("TextButton")
updateBtn.Size = UDim2.new(0, 96, 0, 32)
updateBtn.Position = UDim2.new(0, 172, 0, 146)
updateBtn.BackgroundColor3 = Color3.fromRGB(34, 139, 34)
updateBtn.Text = "Update Banner"
updateBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
updateBtn.TextSize = 12
updateBtn.Font = Enum.Font.GothamBold
updateBtn.Parent = frame
Instance.new("UICorner", updateBtn).CornerRadius = UDim.new(0, 8)

local amountLabel = Instance.new("TextLabel")
amountLabel.Size = UDim2.new(1, -24, 0, 20)
amountLabel.Position = UDim2.new(0, 12, 0, 186)
amountLabel.BackgroundTransparency = 1
amountLabel.Text = "Jumlah Roll:"
amountLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
amountLabel.TextSize = 13
amountLabel.Font = Enum.Font.GothamBold
amountLabel.TextXAlignment = Enum.TextXAlignment.Left
amountLabel.Parent = frame

local amountBtns = {}
for i, amt in ipairs({1, 10, 50}) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 78, 0, 36)
    b.Position = UDim2.new(0, 12 + (i - 1) * 86, 0, 210)
    b.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    b.Text = "x" .. tostring(amt)
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 15
    b.Font = Enum.Font.GothamBold
    b.Parent = frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    amountBtns[amt] = b
end

local autoLabel = Instance.new("TextLabel")
autoLabel.Size = UDim2.new(0, 170, 0, 32)
autoLabel.Position = UDim2.new(0, 12, 0, 254)
autoLabel.BackgroundTransparency = 1
autoLabel.Text = "Auto Roll"
autoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
autoLabel.TextSize = 15
autoLabel.Font = Enum.Font.GothamBold
autoLabel.TextXAlignment = Enum.TextXAlignment.Left
autoLabel.Parent = frame

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 60, 0, 30)
toggleBtn.Position = UDim2.new(1, -72, 0, 255)
toggleBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 90)
toggleBtn.Text = ""
toggleBtn.Parent = frame
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 15)

local knob = Instance.new("Frame")
knob.Size = UDim2.new(0, 26, 0, 26)
knob.Position = UDim2.new(0, 2, 0, 2)
knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
knob.BorderSizePixel = 0
knob.Parent = toggleBtn
Instance.new("UICorner", knob).CornerRadius = UDim.new(0, 13)

local stateLabel = Instance.new("TextLabel")
stateLabel.Size = UDim2.new(1, -24, 0, 18)
stateLabel.Position = UDim2.new(0, 12, 0, 290)
stateLabel.BackgroundTransparency = 1
stateLabel.Text = "Status: OFF"
stateLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
stateLabel.TextSize = 12
stateLabel.Font = Enum.Font.Gotham
stateLabel.TextXAlignment = Enum.TextXAlignment.Left
stateLabel.Parent = frame

local onceBtn = Instance.new("TextButton")
onceBtn.Size = UDim2.new(1, -24, 0, 36)
onceBtn.Position = UDim2.new(0, 12, 0, 312)
onceBtn.BackgroundColor3 = Color3.fromRGB(245, 197, 24)
onceBtn.Text = "Roll Sekali"
onceBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
onceBtn.TextSize = 14
onceBtn.Font = Enum.Font.GothamBold
onceBtn.Parent = frame
Instance.new("UICorner", onceBtn).CornerRadius = UDim.new(0, 10)

local histTitle = Instance.new("TextLabel")
histTitle.Size = UDim2.new(1, -24, 0, 20)
histTitle.Position = UDim2.new(0, 12, 0, 356)
histTitle.BackgroundTransparency = 1
histTitle.Text = "Hasil Gacha - Semua:"
histTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
histTitle.TextSize = 13
histTitle.Font = Enum.Font.GothamBold
histTitle.TextXAlignment = Enum.TextXAlignment.Left
histTitle.Parent = frame

local histBox = Instance.new("TextLabel")
histBox.Size = UDim2.new(1, -24, 0, 88)
histBox.Position = UDim2.new(0, 12, 0, 378)
histBox.BackgroundColor3 = Color3.fromRGB(10, 14, 30)
histBox.Text = "Belum ada Mitos/Legendaris di sesi ini."
histBox.TextColor3 = Color3.fromRGB(255, 255, 255)
histBox.TextSize = 12
histBox.Font = Enum.Font.Gotham
histBox.TextXAlignment = Enum.TextXAlignment.Left
histBox.TextYAlignment = Enum.TextYAlignment.Top
histBox.TextWrapped = true
histBox.Parent = frame
Instance.new("UICorner", histBox).CornerRadius = UDim.new(0, 8)

local debugLabel = Instance.new("TextLabel")
debugLabel.Size = UDim2.new(1, -24, 0, 28)
debugLabel.Position = UDim2.new(0, 12, 0, 470)
debugLabel.BackgroundTransparency = 1
debugLabel.Text = "Debug terakhir: belum ada roll."
debugLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
debugLabel.TextSize = 10
debugLabel.Font = Enum.Font.Gotham
debugLabel.TextXAlignment = Enum.TextXAlignment.Left
debugLabel.TextYAlignment = Enum.TextYAlignment.Top
debugLabel.TextWrapped = true
debugLabel.Parent = frame

local manualBox = Instance.new("TextBox")
manualBox.Size = UDim2.new(1, -24, 0, 30)
manualBox.Position = UDim2.new(0, 12, 0, 502)
manualBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
manualBox.PlaceholderText = "Nama hero manual, misal ANTI-MAGIC SWORDSMAN"
manualBox.Text = ""
manualBox.TextColor3 = Color3.fromRGB(0, 0, 0)
manualBox.TextSize = 12
manualBox.Font = Enum.Font.Gotham
manualBox.ClearTextOnFocus = false
manualBox.Parent = frame
Instance.new("UICorner", manualBox).CornerRadius = UDim.new(0, 8)

local manualMitosBtn = Instance.new("TextButton")
manualMitosBtn.Size = UDim2.new(0, 60, 0, 30)
manualMitosBtn.Position = UDim2.new(0, 12, 0, 538)
manualMitosBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 220)
manualMitosBtn.Text = "+ Mitos"
manualMitosBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
manualMitosBtn.TextSize = 12
manualMitosBtn.Font = Enum.Font.GothamBold
manualMitosBtn.Parent = frame
Instance.new("UICorner", manualMitosBtn).CornerRadius = UDim.new(0, 8)

local manualLegBtn = Instance.new("TextButton")
manualLegBtn.Size = UDim2.new(0, 60, 0, 30)
manualLegBtn.Position = UDim2.new(0, 76, 0, 538)
manualLegBtn.BackgroundColor3 = Color3.fromRGB(245, 197, 24)
manualLegBtn.Text = "+ Leg."
manualLegBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
manualLegBtn.TextSize = 12
manualLegBtn.Font = Enum.Font.GothamBold
manualLegBtn.Parent = frame
Instance.new("UICorner", manualLegBtn).CornerRadius = UDim.new(0, 8)

local manualEpicBtn = Instance.new("TextButton")
manualEpicBtn.Size = UDim2.new(0, 60, 0, 30)
manualEpicBtn.Position = UDim2.new(0, 140, 0, 538)
manualEpicBtn.BackgroundColor3 = Color3.fromRGB(120, 80, 200)
manualEpicBtn.Text = "+ Epik"
manualEpicBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
manualEpicBtn.TextSize = 12
manualEpicBtn.Font = Enum.Font.GothamBold
manualEpicBtn.Parent = frame
Instance.new("UICorner", manualEpicBtn).CornerRadius = UDim.new(0, 8)

local manualRareBtn = Instance.new("TextButton")
manualRareBtn.Size = UDim2.new(0, 60, 0, 30)
manualRareBtn.Position = UDim2.new(0, 204, 0, 538)
manualRareBtn.BackgroundColor3 = Color3.fromRGB(60, 120, 200)
manualRareBtn.Text = "+ Langka"
manualRareBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
manualRareBtn.TextSize = 12
manualRareBtn.Font = Enum.Font.GothamBold
manualRareBtn.Parent = frame
Instance.new("UICorner", manualRareBtn).CornerRadius = UDim.new(0, 8)

local function bannerName()
    if BannerMode == "limited" then return "LIMITED (Clover)"
    elseif BannerMode == "standard" then
        if FeaturedAuto then return "STANDAR (AUTO)" else return "STANDAR (" .. FeaturedId .. ")" end
    else return "SEMUA" end
end

local function refreshHistory()
    histTitle.Text = "Hasil Gacha - Mitos:" .. tostring(MythicCount) .. " Leg:" .. tostring(LegendaryCount) .. " Epik:" .. tostring(EpicCount) .. " Langka:" .. tostring(RareCount)
    local lines = {}
    if #HistoryTop == 0 then
        table.insert(lines, "Belum ada Mitos/Legendaris.")
    else
        for _, v in ipairs(HistoryTop) do table.insert(lines, v) end
    end
    table.insert(lines, "--- Epik / Langka ---")
    if #HistoryRest == 0 then
        table.insert(lines, "(belum ada)")
    else
        for _, v in ipairs(HistoryRest) do table.insert(lines, v) end
    end
    histBox.Text = table.concat(lines, "\n")
    debugLabel.Text = "Debug terakhir: " .. LastDebug
end

local function refreshUI()
    for id, b in pairs(bannerBtns) do
        if id == BannerMode then
            b.BackgroundColor3 = Color3.fromRGB(245, 197, 24)
            b.TextColor3 = Color3.fromRGB(0, 0, 0)
        else
            b.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
            b.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
    for amt, b in pairs(amountBtns) do
        if amt == RollAmount then
            b.BackgroundColor3 = Color3.fromRGB(245, 197, 24)
            b.TextColor3 = Color3.fromRGB(0, 0, 0)
        else
            b.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
            b.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
    if AutoRoll then
        toggleBtn.BackgroundColor3 = Color3.fromRGB(34, 139, 34)
        knob.Position = UDim2.new(0, 32, 0, 2)
        stateLabel.Text = "Status: ON  •  " .. bannerName() .. "  •  x" .. tostring(RollAmount)
    else
        toggleBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 90)
        knob.Position = UDim2.new(0, 2, 0, 2)
        stateLabel.Text = "Status: OFF  •  " .. bannerName() .. "  •  x" .. tostring(RollAmount)
    end
    if RollRemote then
        statusLabel.Text = "Roll: ketemu | Roll: " .. tostring(RollCount) .. "x"
    else
        statusLabel.Text = "Roll: TIDAK KETEMU - cek Remotes"
    end
    onceBtn.Text = "Roll Sekali (" .. bannerName() .. " x" .. tostring(RollAmount) .. ")"
    refreshHistory()
end

local toggleLock = false
local function setAuto(v)
    if toggleLock then return end
    toggleLock = true
    AutoRoll = v
    print("[MyHub v0.10] Auto Roll:", AutoRoll, bannerName(), "x" .. tostring(RollAmount))
    refreshUI()
    task.delay(0.3, function() toggleLock = false end)
end

toggleBtn.Activated:Connect(function() setAuto(not AutoRoll) end)

for id, b in pairs(bannerBtns) do
    b.Activated:Connect(function()
        BannerMode = id
        if id == "standard" then FeaturedAuto = false end
        refreshUI()
    end)
end

for amt, b in pairs(amountBtns) do
    b.Activated:Connect(function()
        RollAmount = amt
        refreshUI()
    end)
end

featBox.FocusLost:Connect(function()
    local t = tostring(featBox.Text or ""):lower():gsub("%s+", "")
    if t ~= "" and t ~= "auto" then
        FeaturedId = t
        FeaturedAuto = false
        featBox.Text = t
        refreshUI()
    end
end)

updateBtn.Activated:Connect(function()
    BannerMode = "standard"
    FeaturedAuto = true
    FeaturedId = ""
    featBox.Text = "AUTO"
    scanFeatured()
    print("[MyHub v0.10] Update Banner: STANDAR AUTO.")
    refreshUI()
end)

onceBtn.Activated:Connect(function()
    task.spawn(function()
        local ok = doRoll()
        print("[MyHub v0.10] Roll sekali", bannerName(), "x" .. tostring(RollAmount), "ok:", ok)
        refreshUI()
    end)
end)

manualMitosBtn.Activated:Connect(function()
    local t = tostring(manualBox.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if t ~= "" then
        addHistory(t, "Mitos")
        manualBox.Text = ""
        refreshUI()
    end
end)

manualLegBtn.Activated:Connect(function()
    local t = tostring(manualBox.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if t ~= "" then
        addHistory(t, "Legendaris")
        manualBox.Text = ""
        refreshUI()
    end
end)

manualEpicBtn.Activated:Connect(function()
    local t = tostring(manualBox.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if t ~= "" then
        addHistory(t, "Epik")
        manualBox.Text = ""
        refreshUI()
    end
end)

manualRareBtn.Activated:Connect(function()
    local t = tostring(manualBox.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if t ~= "" then
        addHistory(t, "Langka")
        manualBox.Text = ""
        refreshUI()
    end
end)

closeBtn.Activated:Connect(function() frame.Visible = false end)
floatBtn.Activated:Connect(function() frame.Visible = not frame.Visible end)

local dragging = false
local dragStart, startPos
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)
title.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

hookRemoteEvents()

task.spawn(function()
    while task.wait(1) do
        if AutoRoll and not isRolling then
            task.spawn(function()
                doRoll()
                refreshUI()
            end)
        end
    end
end)

print("[MyHub v0.10] UI muncul. Semua hasil gacha ditampilkan.")
refreshUI()
