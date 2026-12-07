-- Anime Pixel Legends - My Hub v0.4 NO KEY - UI NATIVE (tanpa Rayfield)
-- v0.3 gagal muncul menu di Delta karena Rayfield di-load dari luar
-- (sirius.menu) dan bisa diblokir / gagal di Delta mobile.
-- v0.4 ini TANPA loadstring luar sama sekali. UI dibuat langsung dari
-- Instance.new, jadi menu PASTI muncul kalau script ke-execute.
-- Cara pakai: copy SEMUA isi file ini -> paste di Delta -> Execute.
-- Kalau menu muncul = script jalan. Kalau tidak muncul sama sekali,
-- berarti file yang di-execute bukan file ini / Delta belum attach.

print("[MyHub v0.4] Script mulai di-execute...")

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- ===== REMOTE ROLL (sudah terisi dari spy 7 Des 09:08) =====
local BANNER = "cloverrivals"
local RollRemote = nil
local okFind, remotesFolder = pcall(function()
    return ReplicatedStorage:WaitForChild("Remotes", 5)
end)
if okFind and remotesFolder then
    RollRemote = remotesFolder:FindFirstChild("Roll")
end
print("[MyHub v0.4] Roll remote ketemu:", RollRemote ~= nil)

local AutoRollClover = false
local RollCount = 0

local function doRollClover()
    if not RollRemote then return false end
    local ok, result = pcall(function()
        return RollRemote:InvokeServer(1, BANNER, nil, nil, "normal")
    end)
    if ok then RollCount = RollCount + 1 end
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

-- Hapus UI lama kalau ada (biar tidak dobel pas re-execute)
local old = parent:FindFirstChild("MyHubV04")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MyHubV04"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.Parent = parent

-- Tombol kecil buat buka/tutup (selalu kelihatan)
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

-- Frame utama
local frame = Instance.new("Frame")
frame.Name = "MainFrame"
frame.Size = UDim2.new(0, 280, 0, 190)
frame.Position = UDim2.new(0.5, -140, 0.5, -95)
frame.BackgroundColor3 = Color3.fromRGB(21, 29, 54)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 36)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "My Hub v0.4 [NO KEY]"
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
if RollRemote then
    statusLabel.Text = "Roll: ketemu | Roll: 0x"
else
    statusLabel.Text = "Roll: TIDAK KETEMU - cek Remotes"
end
statusLabel.TextColor3 = Color3.fromRGB(245, 197, 24)
statusLabel.TextSize = 13
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = frame

local rollBtn = Instance.new("TextButton")
rollBtn.Size = UDim2.new(1, -24, 0, 44)
rollBtn.Position = UDim2.new(0, 12, 0, 66)
rollBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
rollBtn.Text = "Auto Roll Clover: OFF"
rollBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
rollBtn.TextSize = 15
rollBtn.Font = Enum.Font.GothamBold
rollBtn.Parent = frame
Instance.new("UICorner", rollBtn).CornerRadius = UDim.new(0, 10)

local infoLabel = Instance.new("TextLabel")
infoLabel.Size = UDim2.new(1, -24, 0, 52)
infoLabel.Position = UDim2.new(0, 12, 0, 120)
infoLabel.BackgroundTransparency = 1
infoLabel.Text = "Banner: cloverrivals | 1x | 1 detik\nTest di akun alt. Matikan setelah 10 detik."
infoLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
infoLabel.TextSize = 12
infoLabel.Font = Enum.Font.Gotham
infoLabel.TextXAlignment = Enum.TextXAlignment.Left
infoLabel.TextYAlignment = Enum.TextYAlignment.Top
infoLabel.Parent = frame

local function refreshBtn()
    if AutoRollClover then
        rollBtn.Text = "Auto Roll Clover: ON"
        rollBtn.BackgroundColor3 = Color3.fromRGB(34, 139, 34)
    else
        rollBtn.Text = "Auto Roll Clover: OFF"
        rollBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    end
    if RollRemote then
        statusLabel.Text = "Roll: ketemu | Roll: " .. tostring(RollCount) .. "x"
    end
end

rollBtn.MouseButton1Click:Connect(function()
    AutoRollClover = not AutoRollClover
    print("[MyHub v0.4] Auto Roll Clover:", AutoRollClover)
    refreshBtn()
end)

closeBtn.MouseButton1Click:Connect(function()
    frame.Visible = false
end)

floatBtn.MouseButton1Click:Connect(function()
    frame.Visible = not frame.Visible
end)

-- Drag frame dari title bar (biar bisa dipindah, tidak nutupin game)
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

-- Loop roll terpisah, 1 detik sekali
task.spawn(function()
    while task.wait(1) do
        if AutoRollClover then
            doRollClover()
            refreshBtn()
        end
    end
end)

print("[MyHub v0.4] UI muncul. Kalau kamu baca ini di Delta Console, script jalan.")
refreshBtn()

--[[
KENAPA v0.3 TIDAK MUNCUL:
- v0.3 pakai Rayfield: loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
- Kalau HttpGet itu gagal / diblokir Delta, script berhenti di baris itu,
  window tidak pernah dibuat, menu tidak muncul, console sering kosong.
- v0.4 tidak pakai HttpGet sama sekali. Semua UI dari Instance.new.

TES v0.4:
1. Paste SEMUA file ini di Delta (bukan via loadstring link lama).
2. Execute. Harusnya langsung muncul tombol merah bulat "HUB" di kanan.
3. Tap HUB -> frame "My Hub v0.4" muncul.
4. Tap "Auto Roll Clover: OFF" -> jadi ON hijau, tunggu 10 detik, cek hero.
5. Kalau tombol HUB saja tidak muncul, berarti file yang di-execute bukan
   file ini, atau Delta belum attach ke game. Cek Delta Console, harus ada
   tulisan "[MyHub v0.4] UI muncul."

FITUR LAIN (Story, Dungeon, dll) masih placeholder, diisi setelah spy.
]]
