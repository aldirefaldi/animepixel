-- Anime Pixel Legends - Gacha 50x v1.3 NO KEY
-- Kotak kecil: auto roll x50 (LIMITED / STANDAR / SEMUA), tanpa fitur lain.
-- Loader: loadstring(game:HttpGet("https://raw.githubusercontent.com/aldirefaldi/animepixel/main/gacha50.lua"))()
-- 1x roll = 5.000 gems, jeda 2 detik. Kotak bisa digeser (drag header),
-- minimize (-) jadi tombol bulat 50x yang bisa digeser (tap = buka lagi,
-- auto tetap jalan), X = tutup total (execute ulang buat buka lagi).
-- v1.3: minimize ala My Hub + kalau server bilang "too fast", tunggu
-- 3 detik lalu coba lagi (tidak langsung berhenti).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- matikan loop versi sebelumnya kalau re-execute
_G.Gacha50Session = (_G.Gacha50Session or 0) + 1
local mySession = _G.Gacha50Session

-- parent GUI sama seperti My Hub: gethui -> CoreGui -> PlayerGui.
-- Di Delta, GUI yang di-parent ke PlayerGui tidak muncul; gethui yang jalan.
local function getGuiParent()
    local ok, hui = pcall(gethui)
    if ok and hui then return hui end
    local ok2, core = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and core then return core end
    return LocalPlayer:WaitForChild("PlayerGui")
end
local guiParent = getGuiParent()

local oldGui = guiParent:FindFirstChild("Gacha50")
if oldGui then oldGui:Destroy() end

local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
local RollRemote = remotesFolder and remotesFolder:FindFirstChild("Roll") or nil

local gui = Instance.new("ScreenGui")
gui.Name = "Gacha50"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.Parent = guiParent

local function buildUI()
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 260, 0, 208)
    frame.Position = UDim2.new(0.5, -130, 0.5, -104)
    frame.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 36)
    header.Position = UDim2.new(0, 0, 0, 0)
    header.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
    header.BorderSizePixel = 0
    header.Parent = frame
    Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(0, 160, 0, 36)
    title.Position = UDim2.new(0, 12, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "GACHA 50x • v1.3"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextSize = 13
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = header

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 28, 0, 28)
    minBtn.Position = UDim2.new(0, 188, 0, 4)
    minBtn.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
    minBtn.Text = "-"
    minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    minBtn.TextSize = 16
    minBtn.Font = Enum.Font.GothamBold
    minBtn.Parent = header
    Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 8)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 28, 0, 28)
    closeBtn.Position = UDim2.new(0, 222, 0, 4)
    closeBtn.BackgroundColor3 = Color3.fromRGB(220, 38, 38)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.TextSize = 14
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Parent = header
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

    -- tombol bulat hasil minimize (ala tombol HUB di My Hub)
    local floatBtn = Instance.new("TextButton")
    floatBtn.Size = UDim2.new(0, 56, 0, 56)
    floatBtn.Position = UDim2.new(1, -70, 1, -90)
    floatBtn.BackgroundColor3 = Color3.fromRGB(230, 57, 70)
    floatBtn.Text = "50x"
    floatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    floatBtn.TextSize = 16
    floatBtn.Font = Enum.Font.GothamBold
    floatBtn.Visible = false
    floatBtn.Parent = gui
    Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(0, 28)

    -- pilihan banner: LIMITED / STANDAR / SEMUA
    local Banner = "limited"
    local bannerBtns = {}
    local function refreshBannerUI()
        for name, btn in pairs(bannerBtns) do
            btn.BackgroundColor3 = (name == Banner) and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(51, 65, 85)
        end
    end
    local function makeBannerBtn(text, name, x)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 76, 0, 30)
        b.Position = UDim2.new(0, x, 0, 44)
        b.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
        b.Text = text
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.TextSize = 11
        b.Font = Enum.Font.GothamBold
        b.Parent = frame
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        b.Activated:Connect(function()
            Banner = name
            refreshBannerUI()
            print("[Gacha50 v1.3] Banner:", name)
        end)
        bannerBtns[name] = b
        return b
    end
    makeBannerBtn("LIMITED", "limited", 10)
    makeBannerBtn("STANDAR", "standar", 92)
    makeBannerBtn("SEMUA", "semua", 174)
    refreshBannerUI()

    -- featured STANDAR (rotasi ~20 menit, ganti manual kalau berubah)
    local featuredBox = Instance.new("TextBox")
    featuredBox.Size = UDim2.new(0, 240, 0, 26)
    featuredBox.Position = UDim2.new(0, 10, 0, 82)
    featuredBox.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
    featuredBox.Text = "tempest"
    featuredBox.PlaceholderText = "featured standar (cth: tempest)"
    featuredBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    featuredBox.TextSize = 12
    featuredBox.Font = Enum.Font.Gotham
    featuredBox.ClearTextOnFocus = false
    featuredBox.Parent = frame
    Instance.new("UICorner", featuredBox).CornerRadius = UDim.new(0, 8)

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 240, 0, 40)
    toggleBtn.Position = UDim2.new(0, 10, 0, 118)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
    toggleBtn.Text = "AUTO 50x: OFF"
    toggleBtn.TextColor3 = Color3.fromRGB(251, 191, 36)
    toggleBtn.TextSize = 15
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.Parent = frame
    Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 10)

    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(0, 240, 0, 36)
    statusLabel.Position = UDim2.new(0, 10, 0, 166)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = RollRemote and "Siap. 1x roll = 5.000 gems." or "Remote Roll tidak ketemu."
    statusLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
    statusLabel.TextSize = 11
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.TextYAlignment = Enum.TextYAlignment.Top
    statusLabel.TextWrapped = true
    statusLabel.Parent = frame

    local AutoOn = false
    local RollCount = 0
    local GemsSpent = 0
    local function setAuto(v)
        AutoOn = v
        toggleBtn.Text = v and "AUTO 50x: ON" or "AUTO 50x: OFF"
        toggleBtn.BackgroundColor3 = v and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(51, 65, 85)
        toggleBtn.TextColor3 = v and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(251, 191, 36)
        floatBtn.BackgroundColor3 = v and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(230, 57, 70)
    end

    local function doRoll()
        local featured = string.lower(featuredBox.Text or "tempest")
        if featured == "" then featured = "tempest" end
        if Banner == "limited" then
            return pcall(function() return RollRemote:InvokeServer(50, "cloverrivals", nil, nil, "normal") end)
        elseif Banner == "standar" then
            return pcall(function() return RollRemote:InvokeServer(50, nil, nil, featured, "normal") end)
        else
            return pcall(function() return RollRemote:InvokeServer(50, nil, nil, nil, "normal") end)
        end
    end

    local function bestRarity(res)
        local mitos, leg = 0, 0
        if type(res) == "table" and type(res.results) == "table" then
            for _, r in ipairs(res.results) do
                if type(r) == "table" and type(r.stars) == "number" then
                    if r.stars == 3 or r.stars == 6 then
                        mitos = mitos + 1
                    elseif r.stars == 2 or r.stars == 5 then
                        leg = leg + 1
                    end
                end
            end
        end
        return mitos, leg
    end

    local function startLoop()
        task.spawn(function()
            local fastFails = 0
            while AutoOn and mySession == _G.Gacha50Session do
                if not RollRemote then
                    statusLabel.Text = "Remote Roll tidak ketemu."
                    setAuto(false)
                    break
                end
                local ok, res = doRoll()
                if not ok then
                    statusLabel.Text = "Roll error: " .. string.sub(tostring(res), 1, 60)
                    setAuto(false)
                    break
                end
                if type(res) == "table" and res.ok == false then
                    local msg = type(res.msg) == "string" and res.msg or ""
                    if string.find(string.lower(msg), "too fast", 1, true) then
                        fastFails = fastFails + 1
                        if fastFails >= 5 then
                            statusLabel.Text = "Ditolak server terus: " .. msg
                            setAuto(false)
                            break
                        end
                        statusLabel.Text = "Terlalu cepat, tunggu 3 dtk... (" .. fastFails .. ")"
                        task.wait(3)
                    else
                        statusLabel.Text = "Ditolak server: " .. msg
                        setAuto(false)
                        break
                    end
                else
                    fastFails = 0
                    RollCount = RollCount + 1
                    GemsSpent = GemsSpent + 5000
                    local mitos, leg = bestRarity(res)
                    statusLabel.Text = "Roll " .. RollCount .. "x (habis " .. GemsSpent .. " gems)\nTerakhir: Mitos " .. mitos .. ", Legendaris " .. leg
                    print("[Gacha50 v1.3] Roll", RollCount, "banner", Banner, "mitos", mitos, "leg", leg)
                    task.wait(2)
                end
            end
        end)
    end

    toggleBtn.Activated:Connect(function()
        setAuto(not AutoOn)
        print("[Gacha50 v1.3] Auto 50x:", AutoOn and "ON" or "OFF", "banner", Banner)
        if AutoOn then startLoop() end
    end)

    -- minimize jadi tombol bulat; auto tetap jalan
    minBtn.Activated:Connect(function()
        frame.Visible = false
        floatBtn.Visible = true
    end)

    -- tombol bulat: tap = buka kotak, geser = pindah posisi
    local floatDragging = false
    local floatMoved = false
    local floatStart = nil
    local floatBtnStart = nil
    floatBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            floatDragging = true
            floatMoved = false
            floatStart = input.Position
            floatBtnStart = floatBtn.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if floatDragging and floatBtn.Parent and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - floatStart
            if math.abs(delta.X) > 8 or math.abs(delta.Y) > 8 then floatMoved = true end
            floatBtn.Position = UDim2.new(floatBtnStart.X.Scale, floatBtnStart.X.Offset + delta.X, floatBtnStart.Y.Scale, floatBtnStart.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if floatDragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            floatDragging = false
            if not floatMoved then
                frame.Visible = true
                floatBtn.Visible = false
            end
        end
    end)

    -- drag kotak dari header
    local dragging = false
    local dragStart = nil
    local frameStart = nil
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            frameStart = frame.Position
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and frame.Parent and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(frameStart.X.Scale, frameStart.X.Offset + delta.X, frameStart.Y.Scale, frameStart.Y.Offset + delta.Y)
        end
    end)

    closeBtn.Activated:Connect(function()
        AutoOn = false
        dragging = false
        floatDragging = false
        _G.Gacha50Session = _G.Gacha50Session + 1
        print("[Gacha50 v1.3] Ditutup. Total roll:", RollCount, "habis:", GemsSpent, "gems")
        gui:Destroy()
    end)
end

local okBuild, errBuild = pcall(buildUI)
if okBuild then
    print("[Gacha50 v1.3] UI muncul. Roll remote:", RollRemote and "ketemu" or "TIDAK ketemu")
else
    local errLabel = Instance.new("TextLabel")
    errLabel.Size = UDim2.new(0, 420, 0, 44)
    errLabel.Position = UDim2.new(0.5, -210, 0, 10)
    errLabel.BackgroundColor3 = Color3.fromRGB(220, 38, 38)
    errLabel.Text = "GACHA50 ERROR: " .. tostring(errBuild)
    errLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    errLabel.TextSize = 14
    errLabel.Font = Enum.Font.GothamBold
    errLabel.TextWrapped = true
    errLabel.Parent = gui
    Instance.new("UICorner", errLabel).CornerRadius = UDim.new(0, 10)
    print("[Gacha50 v1.3] ERROR bangun UI:", tostring(errBuild))
end
