-- Anime Pixel Legends - My Hub v0.5 NO KEY - UI NATIVE
-- Perbaikan dari v0.4 (laporan user 7 Des 11:46, Roll 13x jalan):
-- 1. Tombol ON/OFF v0.4 kadang tidak respon saat dimatikan -> sekarang pakai
--    toggle switch beneran + event Activated (bukan MouseButton1Click),
--    yang jauh lebih responsif di sentuhan HP / Delta.
-- 2. Roll cuma x1 -> sekarang ada pilihan jumlah: x1 / x10 / x50, pilih dulu
--    baru nyalain toggle. Argumen pertama Roll = jumlah (1 / 10 / 50).
-- 3. Roll tidak lagi blokir UI: tiap roll jalan di task terpisah + guard
--    isRolling, jadi matiin toggle langsung kepotong walau server lagi lambat.
-- Tanpa loadstring luar sama sekali. Copy semua file ini -> paste di Delta -> Execute.

print("[MyHub v0.5] Script mulai di-execute...")

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- ===== REMOTE ROLL (spy 7 Des 09:08) =====
local BANNER = "cloverrivals"
local RollRemote = nil
local okFind, remotesFolder = pcall(function()
    return ReplicatedStorage:WaitForChild("Remotes", 5)
end)
if okFind and remotesFolder then
    RollRemote = remotesFolder:FindFirstChild("Roll")
end
print("[MyHub v0.5] Roll remote ketemu:", RollRemote ~= nil)

local AutoRollClover = false
local RollAmount = 1 -- 1 / 10 / 50, dipilih dari tombol x1/x10/x50
local isRolling = false
local RollCount = _G.MyHubRollCount or 0

local function doRollClover()
    if not RollRemote then return false end
    if isRolling then return false end
    isRolling = true
    local ok, _res = pcall(function()
        return RollRemote:InvokeServer(RollAmount, BANNER, nil, nil, "normal")
    end)
    isRolling = false
    if ok then
        RollCount = RollCount + 1
        _G.MyHubRollCount = RollCount
    end
    return ok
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
local old = parent:FindFirstChild("MyHubV05")
if old then old:Destroy() end
local old4 = parent:FindFirstChild("MyHubV04")
if old4 then old4:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MyHubV05"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.Parent = parent

local floatBtn = Instance.new("TextButton")
floatBtn.Name = "FloatBtn"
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
frame.Name = "MainFrame"
frame.Size = UDim2.new(0, 280, 0, 268)
frame.Position = UDim2.new(0.5, -140, 0.5, -134)
frame.BackgroundColor3 = Color3.fromRGB(21, 29, 54)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 36)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "My Hub v0.5 [NO KEY]"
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

-- Label jumlah
local amountLabel = Instance.new("TextLabel")
amountLabel.Size = UDim2.new(1, -24, 0, 20)
amountLabel.Position = UDim2.new(0, 12, 0, 62)
amountLabel.BackgroundTransparency = 1
amountLabel.Text = "Jumlah Roll (pilih dulu):"
amountLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
amountLabel.TextSize = 13
amountLabel.Font = Enum.Font.GothamBold
amountLabel.TextXAlignment = Enum.TextXAlignment.Left
amountLabel.Parent = frame

-- Tombol x1 / x10 / x50
local amountBtns = {}
local amounts = {1, 10, 50}
for i, amt in ipairs(amounts) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 78, 0, 38)
    b.Position = UDim2.new(0, 12 + (i - 1) * 86, 0, 86)
    b.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    b.Text = "x" .. tostring(amt)
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 15
    b.Font = Enum.Font.GothamBold
    b.Parent = frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    amountBtns[amt] = b
end

-- Baris Auto Roll + toggle switch
local autoLabel = Instance.new("TextLabel")
autoLabel.Size = UDim2.new(0, 170, 0, 32)
autoLabel.Position = UDim2.new(0, 12, 0, 136)
autoLabel.BackgroundTransparency = 1
autoLabel.Text = "Auto Roll Clover"
autoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
autoLabel.TextSize = 15
autoLabel.Font = Enum.Font.GothamBold
autoLabel.TextXAlignment = Enum.TextXAlignment.Left
autoLabel.Parent = frame

-- Toggle switch beneran: track + knob
local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "ToggleSwitch"
toggleBtn.Size = UDim2.new(0, 60, 0, 30)
toggleBtn.Position = UDim2.new(1, -72, 0, 137)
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
stateLabel.Position = UDim2.new(0, 12, 0, 172)
stateLabel.BackgroundTransparency = 1
stateLabel.Text = "Status: OFF"
stateLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
stateLabel.TextSize = 12
stateLabel.Font = Enum.Font.Gotham
stateLabel.TextXAlignment = Enum.TextXAlignment.Left
stateLabel.Parent = frame

-- Tombol roll sekali (buat tes jumlah baru tanpa auto)
local onceBtn = Instance.new("TextButton")
onceBtn.Size = UDim2.new(1, -24, 0, 36)
onceBtn.Position = UDim2.new(0, 12, 0, 194)
onceBtn.BackgroundColor3 = Color3.fromRGB(245, 197, 24)
onceBtn.Text = "Roll Sekali"
onceBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
onceBtn.TextSize = 14
onceBtn.Font = Enum.Font.GothamBold
onceBtn.Parent = frame
Instance.new("UICorner", onceBtn).CornerRadius = UDim.new(0, 10)

local infoLabel = Instance.new("TextLabel")
infoLabel.Size = UDim2.new(1, -24, 0, 28)
infoLabel.Position = UDim2.new(0, 12, 0, 236)
infoLabel.BackgroundTransparency = 1
infoLabel.Text = "x1=100 | x10=1000 | x50=5000 permata. Test di akun alt."
infoLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
infoLabel.TextSize = 11
infoLabel.Font = Enum.Font.Gotham
infoLabel.TextXAlignment = Enum.TextXAlignment.Left
infoLabel.TextYAlignment = Enum.TextYAlignment.Top
infoLabel.Parent = frame

local function refreshUI()
    for amt, b in pairs(amountBtns) do
        if amt == RollAmount then
            b.BackgroundColor3 = Color3.fromRGB(245, 197, 24)
            b.TextColor3 = Color3.fromRGB(0, 0, 0)
        else
            b.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
            b.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
    if AutoRollClover then
        toggleBtn.BackgroundColor3 = Color3.fromRGB(34, 139, 34)
        knob.Position = UDim2.new(0, 32, 0, 2)
        stateLabel.Text = "Status: ON  •  x" .. tostring(RollAmount) .. "  •  1 detik"
    else
        toggleBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 90)
        knob.Position = UDim2.new(0, 2, 0, 2)
        stateLabel.Text = "Status: OFF  •  x" .. tostring(RollAmount)
    end
    if RollRemote then
        statusLabel.Text = "Roll: ketemu | Roll: " .. tostring(RollCount) .. "x"
    else
        statusLabel.Text = "Roll: TIDAK KETEMU - cek Remotes"
    end
    onceBtn.Text = "Roll Sekali (x" .. tostring(RollAmount) .. ")"
end

-- Debounce toggle supaya tap dobel tidak bolak-balik
local toggleLock = false
local function setAuto(v)
    if toggleLock then return end
    toggleLock = true
    AutoRollClover = v
    print("[MyHub v0.5] Auto Roll Clover:", AutoRollClover, "x" .. tostring(RollAmount))
    refreshUI()
    task.delay(0.3, function() toggleLock = false end)
end

toggleBtn.Activated:Connect(function()
    setAuto(not AutoRollClover)
end)
-- Label juga bisa diketuk buat toggle (area sentuh lebih besar)
autoLabel.Active = true

for amt, b in pairs(amountBtns) do
    b.Activated:Connect(function()
        RollAmount = amt
        print("[MyHub v0.5] Jumlah roll dipilih: x" .. tostring(amt))
        refreshUI()
    end)
end

onceBtn.Activated:Connect(function()
    task.spawn(function()
        local ok = doRollClover()
        print("[MyHub v0.5] Roll sekali x" .. tostring(RollAmount) .. " ok:", ok)
        refreshUI()
    end)
end)

closeBtn.Activated:Connect(function()
    frame.Visible = false
end)

floatBtn.Activated:Connect(function()
    frame.Visible = not frame.Visible
end)

-- Drag dari title bar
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

-- Loop roll terpisah, 1 detik sekali, tidak blokir UI
task.spawn(function()
    while task.wait(1) do
        if AutoRollClover and not isRolling then
            task.spawn(function()
                doRollClover()
                refreshUI()
            end)
        end
    end
end)

print("[MyHub v0.5] UI muncul. Toggle pakai Activated, jumlah x1/x10/x50.")
refreshUI()
