-- Pixel Odyssey Hub v0.1 [NO KEY] - UI shell, fitur nunggu log spy
-- Loader: loadstring(game:HttpGet("https://raw.githubusercontent.com/aldirefaldi/animepixel/main/pixel-odyssey-hub.lua?v=1"))()

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

_G.PixelOdysseySession = (_G.PixelOdysseySession or 0) + 1
local Session = _G.PixelOdysseySession

local function getGuiParent()
	if gethui then
		local ok, res = pcall(gethui)
		if ok and res then return res end
	end
	local ok, core = pcall(function() return game:GetService("CoreGui") end)
	if ok and core then return core end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local Parent = getGuiParent()
for _, child in ipairs(Parent:GetChildren()) do
	if child:IsA("ScreenGui") and string.sub(child.Name, 1, 16) == "PixelOdysseyHub" then
		child:Destroy()
	end
end

-- Warna (gaya gelap ungu kayak video)
local C = {
	bg = Color3.fromRGB(16, 18, 26),
	panel = Color3.fromRGB(23, 26, 38),
	row = Color3.fromRGB(28, 31, 45),
	accent = Color3.fromRGB(139, 92, 246),
	accentDim = Color3.fromRGB(70, 60, 105),
	text = Color3.fromRGB(240, 241, 246),
	muted = Color3.fromRGB(148, 153, 172),
	red = Color3.fromRGB(220, 60, 70),
	green = Color3.fromRGB(64, 199, 120),
	off = Color3.fromRGB(52, 56, 74),
}

local function corner(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = obj
	return c
end

local function label(parent, text, size, color, bold)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	l.Text = text
	l.TextSize = size or 14
	l.TextColor3 = color or C.text
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = parent
	return l
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "PixelOdysseyHubV01"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.DisplayOrder = 999
Gui.Parent = Parent

local Frame = Instance.new("Frame")
Frame.Name = "Main"
Frame.Size = UDim2.fromOffset(640, 430)
Frame.AnchorPoint = Vector2.new(0.5, 0.5)
Frame.Position = UDim2.fromScale(0.5, 0.5)
Frame.BackgroundColor3 = C.bg
Frame.BorderSizePixel = 0
Frame.Parent = Gui
corner(Frame, 12)

local Scale = Instance.new("UIScale")
Scale.Parent = Frame

local function fitScale()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	local s = math.min((vp.X - 24) / 640, (vp.Y - 24) / 430, 1)
	Scale.Scale = math.max(s, 0.55)
end
fitScale()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale)
end

-- Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 46)
Header.BackgroundColor3 = C.panel
Header.BorderSizePixel = 0
Header.Parent = Frame
corner(Header, 12)

local Title = label(Header, "PIXEL ODYSSEY HUB", 16, C.text, true)
Title.Position = UDim2.fromOffset(14, 6)
Title.Size = UDim2.fromOffset(300, 20)

local Sub = label(Header, "v0.1 UI - fitur nunggu spy", 11, C.muted)
Sub.Position = UDim2.fromOffset(14, 26)
Sub.Size = UDim2.fromOffset(300, 14)

local function headerBtn(text, x, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(36, 36)
	b.Position = UDim2.new(1, x, 0, 5)
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.Text = text
	b.TextSize = 16
	b.TextColor3 = C.text
	b.AutoButtonColor = true
	b.Parent = Header
	corner(b, 8)
	return b
end

local MinBtn = headerBtn("-", -86, C.off)
local CloseBtn = headerBtn("X", -44, C.red)

-- Tombol melayang buat buka lagi
local Float = Instance.new("TextButton")
Float.Name = "Float"
Float.Size = UDim2.fromOffset(54, 54)
Float.Position = UDim2.new(1, -70, 1, -120)
Float.BackgroundColor3 = C.accent
Float.BorderSizePixel = 0
Float.Font = Enum.Font.GothamBold
Float.Text = "PO"
Float.TextSize = 16
Float.TextColor3 = C.text
Float.Visible = false
Float.Parent = Gui
corner(Float, 27)

-- Status bar bawah
local Status = label(Frame, "Siap. Toggle masih SPY DULU - kirim log spy biar kuwire.", 12, C.muted)
Status.Position = UDim2.fromOffset(14, 398)
Status.Size = UDim2.fromOffset(612, 22)
Status.TextWrapped = true

local function setStatus(msg, color)
	Status.Text = msg
	Status.TextColor3 = color or C.muted
end

-- Tab bar
local Tabs = { "RUNS", "COMBAT", "PARTY", "INFO" }
local Pages = {}
local TabBtns = {}

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -20, 0, 36)
TabBar.Position = UDim2.fromOffset(10, 54)
TabBar.BackgroundTransparency = 1
TabBar.Parent = Frame

local function showPage(name)
	for n, p in pairs(Pages) do p.Visible = (n == name) end
	for n, b in pairs(TabBtns) do
		b.BackgroundColor3 = (n == name) and C.accent or C.off
	end
end

for i, name in ipairs(Tabs) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(148, 34)
	b.Position = UDim2.fromOffset((i - 1) * 156, 0)
	b.BackgroundColor3 = C.off
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.Text = name
	b.TextSize = 13
	b.TextColor3 = C.text
	b.Parent = TabBar
	corner(b, 8)
	TabBtns[name] = b
	b.MouseButton1Click:Connect(function() showPage(name) end)

	local page = Instance.new("Frame")
	page.Size = UDim2.new(1, -20, 0, 296)
	page.Position = UDim2.fromOffset(10, 98)
	page.BackgroundTransparency = 1
	page.Visible = false
	page.Parent = Frame
	Pages[name] = page
end

-- Baris toggle gaya switch kayak video
local Features = {}

local function makeToggle(pageName, index, key, title, desc)
	local page = Pages[pageName]
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 62)
	row.Position = UDim2.fromOffset(0, (index - 1) * 70)
	row.BackgroundColor3 = C.row
	row.BorderSizePixel = 0
	row.Parent = page
	corner(row, 10)

	local t = label(row, title, 15, C.text, true)
	t.Position = UDim2.fromOffset(14, 9)
	t.Size = UDim2.fromOffset(460, 20)

	local d = label(row, desc, 12, C.muted)
	d.Position = UDim2.fromOffset(14, 33)
	d.Size = UDim2.fromOffset(460, 16)

	local sw = Instance.new("TextButton")
	sw.Size = UDim2.fromOffset(58, 30)
	sw.Position = UDim2.new(1, -72, 0.5, -15)
	sw.BackgroundColor3 = C.off
	sw.BorderSizePixel = 0
	sw.Text = ""
	sw.AutoButtonColor = false
	sw.Parent = row
	corner(sw, 15)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(24, 24)
	knob.Position = UDim2.fromOffset(3, 3)
	knob.BackgroundColor3 = C.text
	knob.BorderSizePixel = 0
	knob.Parent = sw
	corner(knob, 12)

	local state = { on = false, wired = false }
	Features[key] = state

	local function paint()
		sw.BackgroundColor3 = state.on and C.accent or C.off
		knob.Position = UDim2.fromOffset(state.on and 31 or 3, 3)
	end
	paint()

	sw.MouseButton1Click:Connect(function()
		if Session ~= _G.PixelOdysseySession then return end
		if not state.wired then
			setStatus("SPY DULU: " .. title .. " belum di-wire. Kirim log spy-nya, langsung kuwire.", C.red)
			return
		end
		state.on = not state.on
		paint()
		setStatus(title .. (state.on and " ON" or " OFF"), state.on and C.green or C.muted)
	end)

	return state
end

-- RUNS
makeToggle("RUNS", 1, "eclipse", "Auto Farm Eclipse Rift", "Loop Eclipse Rift otomatis, masuk lagi habis selesai")
makeToggle("RUNS", 2, "act", "Auto Act", "Push Act tertinggi yang sudah terbuka")
makeToggle("RUNS", 3, "lanjut", "Auto Lanjut Stage", "Klik lanjut / continue otomatis habis menang")
-- COMBAT
makeToggle("COMBAT", 1, "perfect", "Auto Perfect QTE", "QTE jarum jam selalu kena Perfect")
-- PARTY
makeToggle("PARTY", 1, "party", "Auto Party", "Vote continue + ready otomatis di party")

-- INFO
local info = label(Pages.INFO, table.concat({
	"Ini UI v0.1 - tombolnya belum jalan, nunggu log spy.",
	"",
	"Yang perlu kamu capture pas main:",
	"1. Mulai Eclipse Rift",
	"2. Mulai Act / masuk stage",
	"3. Tombol lanjut habis menang",
	"4. Vote continue / ready di party",
	"5. QTE jarum jam pas kena Perfect",
	"",
	"Kirim log-nya ke chat, fiturnya kuwire satu-satu",
	"sampai terbukti jalan di HP kamu.",
}, "\n"), 13, C.text)
info.Position = UDim2.fromOffset(6, 4)
info.Size = UDim2.fromOffset(600, 290)
info.TextYAlignment = Enum.TextYAlignment.Top

showPage("RUNS")

-- Drag header
local dragging, dragStart, frameStart = false, nil, nil
Header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		frameStart = Frame.Position
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = (input.Position - dragStart) / Scale.Scale
		Frame.Position = UDim2.new(
			frameStart.X.Scale, frameStart.X.Offset + delta.X,
			frameStart.Y.Scale, frameStart.Y.Offset + delta.Y)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

-- Minimize / close -> tombol melayang; tap tombol -> buka lagi (drag dibedakan dari tap)
local function hideFrame()
	Frame.Visible = false
	Float.Visible = true
end
MinBtn.MouseButton1Click:Connect(hideFrame)
CloseBtn.MouseButton1Click:Connect(hideFrame)

local floatDrag, floatStart, floatPos, floatMoved = false, nil, nil, false
Float.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		floatDrag = true
		floatMoved = false
		floatStart = input.Position
		floatPos = Float.Position
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if floatDrag and (input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - floatStart
		if delta.Magnitude > 8 then floatMoved = true end
		if floatMoved then
			Float.Position = UDim2.new(
				floatPos.X.Scale, floatPos.X.Offset + delta.X,
				floatPos.Y.Scale, floatPos.Y.Offset + delta.Y)
		end
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if floatDrag and (input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch) then
		floatDrag = false
		if not floatMoved then
			Frame.Visible = true
			Float.Visible = false
		end
	end
end)

print("[Pixel Odyssey Hub] v0.1 UI loaded")
