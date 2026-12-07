-- Anime Pixel Legends - My Hub v0.7 NO KEY - UI NATIVE
-- Baru di v0.7 (permintaan user 7 Des 12:00):
-- 1. Tombol "Update Banner" - update banner Standar TANPA execute ulang.
--    Tap tombol itu -> hub pindah ke STANDAR + mode AUTO, server yang pilih
--    featured terbaru (Rimuru -> Child of Thorns -> dst). Jadi tidak perlu
--    edit kotak "tempest" manual lagi tiap 20 menit, dan tidak perlu
--    execute ulang. Mode AUTO = arg ke-4 dikirim nil, server pakai featured
--    yang sedang tampil. BELUM terverifikasi 100% - test pakai Roll Sekali
--    x1 dulu. Kalau AUTO gagal, balik ke Manual: ketik id di kotak.
-- 2. Hasil gacha - cuma Mitos + Legendaris aja, Epik ke bawah diabaikan.
--    Setiap roll, hub baca hasil InvokeServer, kalau rarity-nya Mitos /
--    Legendaris, masuk ke daftar "Hasil Gacha" di bawah + counter naik.
--    Epik / Langka / biasa tidak masuk daftar. Riwayat dimulai dari v0.7,
--    roll lama sebelum v0.7 (13x, 4x, dst) tidak tercatat karena dulu hub
--    tidak menyimpan hasil return-nya.
--    CATATAN JUJUR: struktur return Roll belum kami lihat langsung - hub
--    coba baca field Name/Rarity/Tier/Stars. Kalau hasil tidak terbaca,
--    hub print raw-nya ke Delta Console, kirim log itu ke aku biar parser
--    diperbaiki. Jangan kaget kalau 1-2 roll pertama muncul "tidak terbaca".
-- Tanpa loadstring luar. Copy semua file ini -> paste di Delta -> Execute.

print("[MyHub v0.7] Script mulai di-execute...")

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local RollRemote = nil
local okFind, remotesFolder = pcall(function()
    return ReplicatedStorage:WaitForChild("Remotes", 5)
end)
if okFind and remotesFolder then
    RollRemote = remotesFolder:FindFirstChild("Roll")
end
print("[MyHub v0.7] Roll remote ketemu:", RollRemote ~= nil)

local BannerMode = "limited" -- "limited" | "standard" | "all"
local FeaturedId = "tempest"
local FeaturedAuto = false -- true = kirim nil, server pilih featured terbaru
local RollAmount = 1
local AutoRoll = false
local isRolling = false
local RollCount = _G.MyHubRollCount or 0

-- Riwayat cuma Mitos + Legendaris
local History = _G.MyHubHistory or {}
_G.MyHubHistory = History
local MythicCount = _G.MyHubMythicCount or 0
local LegendaryCount = _G.MyHubLegendCount or 0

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

-- Coba baca hasil roll. Return: name, rarity ("Mitos"/"Legendaris"/"Epik"/...)
local function parseRollResult(res)
    if type(res) == "table" then
        -- kadang hasil dibungkus di [1]
        if type(res[1]) == "table" then return parseRollResult(res[1]) end
        local name = getField(res, "Name", "name", "Character", "character", "Hero", "hero", "Id", "id")
        if type(res[1]) == "string" and not name then name = res[1] end
        local stars = getField(res, "Stars", "stars", "Star", "star")
        if stars then
            local n = tonumber(stars)
            if n == 6 then return name, "Mitos" end
            if n == 5 then return name, "Legendaris" end
            if n == 4 then return name, "Epik" end
        end
        local rar = getField(res, "Rarity", "rarity", "Tier", "tier")
        if rar then return name, normRarity(rar) end
        return name, nil
    elseif type(res) == "string" then
        return res, normRarity(res)
    end
    return nil, nil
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
        local name, rarity = parseRollResult(res)
        if rarity == "Mitos" or rarity == "Legendaris" then
            if rarity == "Mitos" then MythicCount = MythicCount + 1 else LegendaryCount = LegendaryCount + 1 end
            _G.MyHubMythicCount = MythicCount
            _G.MyHubLegendCount = LegendaryCount
            table.insert(History, 1, rarity .. " - " .. tostring(name or "???"))
            if #History > 8 then table.remove(History) end
            print("[MyHub v0.7] DAPAT " .. rarity .. ": " .. tostring(name))
        elseif rarity then
            print("[MyHub v0.7] Dapat " .. rarity .. " (" .. tostring(name) .. ") - tidak masuk daftar, cuma Mitos/Legendaris.")
        else
            local okJ, js = pcall(function() return HttpService:JSONEncode(res) end)
            print("[MyHub v0.7] Hasil roll tidak terbaca, raw:", okJ and js or tostring(res))
        end
    else
        print("[MyHub v0.7] Roll gagal:", tostring(res))
    end
    return ok
end

local function scanFeatured()
    print("[MyHub v0.7] Scan featured standar...")
    local found = 0
    pcall(function()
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
    print("[MyHub v0.7] Scan selesai.")
    return found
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
for _, n in ipairs({"MyHubV05", "MyHubV04", "MyHubV06"}) do
    local o = parent:FindFirstChild(n)
    if o then o:Destroy() end
end
local old = parent:FindFirstChild("MyHubV07")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MyHubV07"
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
frame.Size = UDim2.new(0, 280, 0, 500)
frame.Position = UDim2.new(0.5, -140, 0.5, -250)
frame.BackgroundColor3 = Color3.fromRGB(21, 29, 54)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 36)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "My Hub v0.7 [NO KEY]"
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

-- Hasil gacha, cuma Mitos + Legendaris
local histTitle = Instance.new("TextLabel")
histTitle.Size = UDim2.new(1, -24, 0, 20)
histTitle.Position = UDim2.new(0, 12, 0, 356)
histTitle.BackgroundTransparency = 1
histTitle.Text = "Hasil Gacha - Mitos + Legendaris aja:"
histTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
histTitle.TextSize = 13
histTitle.Font = Enum.Font.GothamBold
histTitle.TextXAlignment = Enum.TextXAlignment.Left
histTitle.Parent = frame

local histBox = Instance.new("TextLabel")
histBox.Size = UDim2.new(1, -24, 0, 76)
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

local infoLabel = Instance.new("TextLabel")
infoLabel.Size = UDim2.new(1, -24, 0, 28)
infoLabel.Position = UDim2.new(0, 12, 0, 462)
infoLabel.BackgroundTransparency = 1
infoLabel.Text = "Update Banner = STANDAR AUTO, server pilih featured terbaru. Epik ke bawah tidak dicatat."
infoLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
infoLabel.TextSize = 11
infoLabel.Font = Enum.Font.Gotham
infoLabel.TextXAlignment = Enum.TextXAlignment.Left
infoLabel.TextYAlignment = Enum.TextYAlignment.Top
infoLabel.Parent = frame

local function bannerName()
    if BannerMode == "limited" then return "LIMITED (Clover)"
    elseif BannerMode == "standard" then
        if FeaturedAuto then return "STANDAR (AUTO)" else return "STANDAR (" .. FeaturedId .. ")" end
    else return "SEMUA" end
end

local function refreshHistory()
    histTitle.Text = "Hasil Gacha - Mitos: " .. tostring(MythicCount) .. "  •  Legendaris: " .. tostring(LegendaryCount)
    if #History == 0 then
        histBox.Text = "Belum ada Mitos/Legendaris di sesi ini.\nRoll lama sebelum v0.7 tidak tercatat."
    else
        histBox.Text = table.concat(History, "\n")
    end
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
    print("[MyHub v0.7] Auto Roll:", AutoRoll, bannerName(), "x" .. tostring(RollAmount))
    refreshUI()
    task.delay(0.3, function() toggleLock = false end)
end

toggleBtn.Activated:Connect(function() setAuto(not AutoRoll) end)

for id, b in pairs(bannerBtns) do
    b.Activated:Connect(function()
        BannerMode = id
        if id == "standard" then FeaturedAuto = false end
        print("[MyHub v0.7] Banner dipilih:", bannerName())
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
        print("[MyHub v0.7] Featured Standar manual jadi:", FeaturedId)
        refreshUI()
    end
end)

-- TOMBOL UPDATE BANNER: tanpa execute ulang, pindah ke STANDAR AUTO
updateBtn.Activated:Connect(function()
    BannerMode = "standard"
    FeaturedAuto = true
    FeaturedId = ""
    featBox.Text = "AUTO"
    scanFeatured()
    print("[MyHub v0.7] Update Banner: STANDAR AUTO - server pilih featured terbaru, tidak perlu execute ulang.")
    refreshUI()
end)

onceBtn.Activated:Connect(function()
    task.spawn(function()
        local ok = doRoll()
        print("[MyHub v0.7] Roll sekali", bannerName(), "x" .. tostring(RollAmount), "ok:", ok)
        refreshUI()
    end)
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

print("[MyHub v0.7] UI muncul. Update Banner = STANDAR AUTO. Hasil cuma Mitos/Legendaris.")
refreshUI()
