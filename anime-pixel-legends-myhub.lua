-- Anime Pixel Legends - My Hub v0.6 NO KEY - UI NATIVE
-- Baru di v0.6 (permintaan user 7 Des 11:57):
-- 1. Pilihan banner: LIMITED / STANDAR / SEMUA, bukan cuma Clover.
--    - LIMITED: Roll(amount, "cloverrivals", nil, nil, "normal")
--      (log spy Clover user, stabil sampai banner habis 5D 1H)
--    - STANDAR: Roll(amount, nil, nil, FeaturedId, "normal")
--      (log spy user saat Rimuru: arg ke-4 = "tempest")
--    - SEMUA: Roll(amount, nil, nil, nil, "normal") -- BELUM terverifikasi,
--      test pakai "Roll Sekali" dulu sebelum auto. Kalau gagal, kirim log spy
--      tab SEMUA PETARUNG ke aku.
-- 2. Featured Standard TIDAK di-hardcode mati: ada TextBox "tempest" yang
--    bisa diedit. Rimuru ganti tiap 20 menit (selanjutnya Child of Thorns),
--    jadi kalau featured sudah ganti, ketik id barunya di kotak itu.
--    Tombol "Cek Featured" akan scan ReplicatedStorage + print kandidat
--    id ke Delta Console, biar kita bisa ketemu sumber id dinamisnya.
-- 3. Tetap: toggle switch Activated, pilih x1/x10/x50, Roll Sekali, roll
--    di task terpisah supaya toggle OFF langsung respon.
-- Tanpa loadstring luar. Copy semua file ini -> paste di Delta -> Execute.

print("[MyHub v0.6] Script mulai di-execute...")

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- ===== REMOTE ROLL (spy user) =====
local RollRemote = nil
local okFind, remotesFolder = pcall(function()
    return ReplicatedStorage:WaitForChild("Remotes", 5)
end)
if okFind and remotesFolder then
    RollRemote = remotesFolder:FindFirstChild("Roll")
end
print("[MyHub v0.6] Roll remote ketemu:", RollRemote ~= nil)

local BannerMode = "limited" -- "limited" | "standard" | "all"
local FeaturedId = "tempest" -- id Mitos Unggulan Standar saat ini (Rimuru)
local RollAmount = 1
local AutoRoll = false
local isRolling = false
local RollCount = _G.MyHubRollCount or 0

local function doRoll()
    if not RollRemote then return false end
    if isRolling then return false end
    isRolling = true
    local ok, _res = pcall(function()
        if BannerMode == "limited" then
            return RollRemote:InvokeServer(RollAmount, "cloverrivals", nil, nil, "normal")
        elseif BannerMode == "standard" then
            return RollRemote:InvokeServer(RollAmount, nil, nil, FeaturedId, "normal")
        else -- all, belum terverifikasi
            return RollRemote:InvokeServer(RollAmount, nil, nil, nil, "normal")
        end
    end)
    isRolling = false
    if ok then
        RollCount = RollCount + 1
        _G.MyHubRollCount = RollCount
    end
    return ok
end

-- Scan kasar: cari StringValue / atribut di ReplicatedStorage yang mungkin
-- menyimpan id featured standar. Hasilnya di-print ke Delta Console.
local function scanFeatured()
    print("[MyHub v0.6] Scan featured standar...")
    local found = 0
    local ok, err = pcall(function()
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
    if not ok then print("[Scan] gagal:", tostring(err)) end
    print("[MyHub v0.6] Scan selesai, kandidat di atas. Featured saat ini di kotak:", FeaturedId)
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
for _, n in ipairs({"MyHubV05", "MyHubV04"}) do
    local o = parent:FindFirstChild(n)
    if o then o:Destroy() end
end
local old = parent:FindFirstChild("MyHubV06")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MyHubV06"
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
frame.Size = UDim2.new(0, 280, 0, 392)
frame.Position = UDim2.new(0.5, -140, 0.5, -196)
frame.BackgroundColor3 = Color3.fromRGB(21, 29, 54)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 36)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "My Hub v0.6 [NO KEY]"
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

-- Banner picker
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
local banners = {
    {id = "limited", text = "LIMITED"},
    {id = "standard", text = "STANDAR"},
    {id = "all", text = "SEMUA"},
}
for i, b in ipairs(banners) do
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

-- Featured Standard (editable)
local featLabel = Instance.new("TextLabel")
featLabel.Size = UDim2.new(1, -24, 0, 18)
featLabel.Position = UDim2.new(0, 12, 0, 126)
featLabel.BackgroundTransparency = 1
featLabel.Text = "Featured Standar (edit kalau Rimuru sudah ganti):"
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

local scanBtn = Instance.new("TextButton")
scanBtn.Size = UDim2.new(0, 96, 0, 32)
scanBtn.Position = UDim2.new(0, 172, 0, 146)
scanBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
scanBtn.Text = "Cek Featured"
scanBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
scanBtn.TextSize = 12
scanBtn.Font = Enum.Font.GothamBold
scanBtn.Parent = frame
Instance.new("UICorner", scanBtn).CornerRadius = UDim.new(0, 8)

-- Jumlah roll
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

-- Auto Roll + toggle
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

local infoLabel = Instance.new("TextLabel")
infoLabel.Size = UDim2.new(1, -24, 0, 36)
infoLabel.Position = UDim2.new(0, 12, 0, 354)
infoLabel.BackgroundTransparency = 1
infoLabel.Text = "LIMITED=Clover. STANDAR=featured di kotak. SEMUA=belum terverifikasi, test Roll Sekali dulu."
infoLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
infoLabel.TextSize = 11
infoLabel.Font = Enum.Font.Gotham
infoLabel.TextXAlignment = Enum.TextXAlignment.Left
infoLabel.TextYAlignment = Enum.TextYAlignment.Top
infoLabel.Parent = frame

local function bannerName()
    if BannerMode == "limited" then return "LIMITED (Clover)"
    elseif BannerMode == "standard" then return "STANDAR (" .. FeaturedId .. ")"
    else return "SEMUA" end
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
end

local toggleLock = false
local function setAuto(v)
    if toggleLock then return end
    toggleLock = true
    AutoRoll = v
    print("[MyHub v0.6] Auto Roll:", AutoRoll, bannerName(), "x" .. tostring(RollAmount))
    refreshUI()
    task.delay(0.3, function() toggleLock = false end)
end

toggleBtn.Activated:Connect(function() setAuto(not AutoRoll) end)

for id, b in pairs(bannerBtns) do
    b.Activated:Connect(function()
        BannerMode = id
        print("[MyHub v0.6] Banner dipilih:", bannerName())
        refreshUI()
    end)
end

for amt, b in pairs(amountBtns) do
    b.Activated:Connect(function()
        RollAmount = amt
        refreshUI()
    end)
end

featBox.FocusLost:Connect(function(enterPressed)
    local t = tostring(featBox.Text or ""):lower():gsub("%s+", "")
    if t ~= "" then
        FeaturedId = t
        featBox.Text = t
        print("[MyHub v0.6] Featured Standar diubah jadi:", FeaturedId)
        refreshUI()
    end
end)

scanBtn.Activated:Connect(function()
    scanFeatured()
    refreshUI()
end)

onceBtn.Activated:Connect(function()
    task.spawn(function()
        local ok = doRoll()
        print("[MyHub v0.6] Roll sekali", bannerName(), "x" .. tostring(RollAmount), "ok:", ok)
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

print("[MyHub v0.6] UI muncul. Banner: LIMITED/STANDAR/SEMUA, featured bisa diedit.")
refreshUI()
