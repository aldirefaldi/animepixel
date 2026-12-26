-- Pixel Odyssey Spy v1.0 [NO KEY] - rekam semua remote, copy sekali / simpan jadi file
-- Loader: loadstring(game:HttpGet("https://raw.githubusercontent.com/aldirefaldi/animepixel/main/pixel-odyssey-spy.lua?v=1"))()

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local genv = (getgenv and getgenv()) or _G
genv.PixelOdysseySpy = genv.PixelOdysseySpy or { logs = {}, counts = {}, recording = false }
local Spy = genv.PixelOdysseySpy
Spy.session = (Spy.session or 0) + 1
local Session = Spy.session

-- ===== Serialize argumen / return jadi teks =====
local function serialize(v, depth)
	depth = depth or 0
	local t = typeof(v)
	if t == "nil" then
		return "nil"
	elseif t == "boolean" or t == "number" then
		return tostring(v)
	elseif t == "string" then
		return string.format("%q", v)
	elseif t == "Instance" then
		return "Instance(" .. v:GetFullName() .. ")"
	elseif t == "table" then
		if depth >= 3 then return "{...}" end
		local parts = {}
		local n = 0
		for k, val in pairs(v) do
			n = n + 1
			if n > 20 then
				table.insert(parts, "...")
				break
			end
			if type(k) == "number" then
				table.insert(parts, serialize(val, depth + 1))
			else
				table.insert(parts, tostring(k) .. "=" .. serialize(val, depth + 1))
			end
		end
		return "{" .. table.concat(parts, ", ") .. "}"
	else
		return t .. "(" .. tostring(v) .. ")"
	end
end

local function record(method, remote, args, retStr)
	if not Spy.recording then return end
	local argStrs = {}
	for i = 1, #args do
		argStrs[i] = serialize(args[i])
	end
	local line = method .. " " .. remote:GetFullName() .. "(" .. table.concat(argStrs, ", ") .. ")"
	if retStr then
		line = line .. " -> " .. retStr
	end
	Spy.counts[line] = (Spy.counts[line] or 0) + 1
	if Spy.counts[line] <= 3 then
		table.insert(Spy.logs, line)
		if Spy.onLog then Spy.onLog() end
	elseif Spy.counts[line] == 4 then
		table.insert(Spy.logs, line .. "  [berulang terus, sisanya disembunyikan]")
		if Spy.onLog then Spy.onLog() end
	end
end

-- ===== Hook namecall (sekali saja, execute ulang tidak menumpuk) =====
if not Spy.hooked then
	Spy.hooked = true
	local mt = getrawmetatable(game)
	local oldNamecall = mt.__namecall
	setreadonly(mt, false)
	mt.__namecall = newcclosure(function(self, ...)
		local method = getnamecallmethod()
		if (method == "FireServer" or method == "InvokeServer")
			and typeof(self) == "Instance"
			and (self:IsA("RemoteEvent") or self:IsA("RemoteFunction")) then
			local args = { ... }
			if method == "InvokeServer" then
				local results = { n = 0 }
				local packed = { pcall(oldNamecall, self, ...) }
				results.n = #packed
				for i = 1, #packed do results[i] = packed[i] end
				if results[1] then
					local rets = {}
					for i = 2, results.n do
						rets[#rets + 1] = serialize(results[i])
					end
					record(method, self, args, table.concat(rets, ", "))
					return table.unpack(results, 2, results.n)
				else
					record(method, self, args, "ERROR: " .. tostring(results[2]))
					error(results[2], 0)
				end
			else
				record(method, self, args, nil)
			end
		end
		return oldNamecall(self, ...)
	end)
	setreadonly(mt, true)
end

-- ===== UI =====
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
	if child:IsA("ScreenGui") and string.sub(child.Name, 1, 15) == "PixelOdysseySpy" then
		child:Destroy()
	end
end

local C = {
	bg = Color3.fromRGB(16, 18, 26),
	panel = Color3.fromRGB(23, 26, 38),
	row = Color3.fromRGB(28, 31, 45),
	accent = Color3.fromRGB(139, 92, 246),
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
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "PixelOdysseySpyV10"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.DisplayOrder = 1000
Gui.Parent = Parent

local Frame = Instance.new("Frame")
Frame.Size = UDim2.fromOffset(480, 360)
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
	local s = math.min((vp.X - 24) / 480, (vp.Y - 24) / 360, 1)
	Scale.Scale = math.max(s, 0.55)
end
fitScale()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale)
end

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 44)
Header.BackgroundColor3 = C.panel
Header.BorderSizePixel = 0
Header.Parent = Frame
corner(Header, 12)

local Title = Instance.new("TextLabel")
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.Text = "SPY REMOTE v1.0"
Title.TextSize = 15
Title.TextColor3 = C.text
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Position = UDim2.fromOffset(14, 4)
Title.Size = UDim2.fromOffset(280, 20)
Title.Parent = Header

local Sub = Instance.new("TextLabel")
Sub.BackgroundTransparency = 1
Sub.Font = Enum.Font.Gotham
Sub.Text = "rekam semua remote, copy sekali aja"
Sub.TextSize = 11
Sub.TextColor3 = C.muted
Sub.TextXAlignment = Enum.TextXAlignment.Left
Sub.Position = UDim2.fromOffset(14, 24)
Sub.Size = UDim2.fromOffset(280, 14)
Sub.Parent = Header

local function headerBtn(text, x, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(34, 34)
	b.Position = UDim2.new(1, x, 0, 5)
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.Text = text
	b.TextSize = 15
	b.TextColor3 = C.text
	b.Parent = Header
	corner(b, 8)
	return b
end

local MinBtn = headerBtn("-", -82, C.off)
local CloseBtn = headerBtn("X", -42, C.red)

local Float = Instance.new("TextButton")
Float.Size = UDim2.fromOffset(54, 54)
Float.Position = UDim2.new(1, -70, 1, -190)
Float.BackgroundColor3 = C.red
Float.BorderSizePixel = 0
Float.Font = Enum.Font.GothamBold
Float.Text = "SPY"
Float.TextSize = 14
Float.TextColor3 = C.text
Float.Visible = false
Float.Parent = Gui
corner(Float, 27)

-- Tombol aksi
local function actionBtn(text, x, w, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(w, 38)
	b.Position = UDim2.fromOffset(x, 52)
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.Text = text
	b.TextSize = 13
	b.TextColor3 = C.text
	b.Parent = Frame
	corner(b, 8)
	return b
end

local RecBtn = actionBtn("MULAI REKAM", 10, 130, C.green)
local CopyBtn = actionBtn("COPY SEMUA", 148, 120, C.accent)
local SaveBtn = actionBtn("SIMPAN FILE", 276, 110, C.off)
local ClearBtn = actionBtn("BERSIHKAN", 394, 76, C.off)

-- Area log
local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -20, 0, 216)
Scroll.Position = UDim2.fromOffset(10, 98)
Scroll.BackgroundColor3 = C.row
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 5
Scroll.CanvasSize = UDim2.fromOffset(0, 0)
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.Parent = Frame
corner(Scroll, 10)

local LogLabel = Instance.new("TextLabel")
LogLabel.BackgroundTransparency = 1
LogLabel.Font = Enum.Font.Code
LogLabel.Text = "(belum ada log)"
LogLabel.TextSize = 11
LogLabel.TextColor3 = C.text
LogLabel.TextXAlignment = Enum.TextXAlignment.Left
LogLabel.TextYAlignment = Enum.TextYAlignment.Top
LogLabel.TextWrapped = true
LogLabel.AutomaticSize = Enum.AutomaticSize.Y
LogLabel.Size = UDim2.new(1, -12, 0, 0)
LogLabel.Position = UDim2.fromOffset(6, 4)
LogLabel.Parent = Scroll

local Status = Instance.new("TextLabel")
Status.BackgroundTransparency = 1
Status.Font = Enum.Font.Gotham
Status.Text = "Pencet MULAI REKAM, lalu main seperti biasa."
Status.TextSize = 12
Status.TextColor3 = C.muted
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.TextWrapped = true
Status.Position = UDim2.fromOffset(12, 320)
Status.Size = UDim2.fromOffset(456, 34)
Status.Parent = Frame

local function setStatus(msg, color)
	Status.Text = msg
	Status.TextColor3 = color or C.muted
end

local function refreshLog()
	local total = #Spy.logs
	if total == 0 then
		LogLabel.Text = "(belum ada log)"
		return
	end
	local from = math.max(1, total - 59)
	local lines = {}
	for i = from, total do
		lines[#lines + 1] = Spy.logs[i]
	end
	LogLabel.Text = table.concat(lines, "\n")
	task.defer(function()
		Scroll.CanvasPosition = Vector2.new(0, math.max(0, LogLabel.AbsoluteSize.Y - Scroll.AbsoluteSize.Y + 10))
	end)
end

Spy.onLog = function()
	if Session == Spy.session then
		refreshLog()
	end
end
refreshLog()

local function paintRec()
	if Spy.recording then
		RecBtn.Text = "STOP REKAM"
		RecBtn.BackgroundColor3 = C.red
		Float.BackgroundColor3 = C.red
	else
		RecBtn.Text = "MULAI REKAM"
		RecBtn.BackgroundColor3 = C.green
		Float.BackgroundColor3 = C.off
	end
end
paintRec()

RecBtn.MouseButton1Click:Connect(function()
	Spy.recording = not Spy.recording
	paintRec()
	if Spy.recording then
		setStatus("Merekam... lakukan aksinya: Eclipse, Act, lanjut, party, QTE.", C.red)
	else
		setStatus("Berhenti. " .. #Spy.logs .. " baris terekam. Pencet COPY SEMUA.", C.green)
	end
end)

local function fullText()
	local head = "-- Pixel Odyssey Spy log, " .. #Spy.logs .. " baris, " .. os.date("%Y-%m-%d %H:%M:%S")
	return head .. "\n" .. table.concat(Spy.logs, "\n")
end

CopyBtn.MouseButton1Click:Connect(function()
	if #Spy.logs == 0 then
		setStatus("Log masih kosong, rekam dulu.", C.red)
		return
	end
	if setclipboard then
		setclipboard(fullText())
		setStatus("Tercopy " .. #Spy.logs .. " baris. Paste sekali ke chat.", C.green)
	else
		setStatus("Executor ini tidak ada setclipboard, pakai SIMPAN FILE.", C.red)
	end
end)

SaveBtn.MouseButton1Click:Connect(function()
	if #Spy.logs == 0 then
		setStatus("Log masih kosong, rekam dulu.", C.red)
		return
	end
	if not writefile then
		setStatus("Executor ini tidak ada writefile, pakai COPY SEMUA.", C.red)
		return
	end
	local folder = "PixelOdysseySpy"
	if makefolder then
		pcall(makefolder, folder)
	end
	local name = folder .. "/spy-" .. os.date("%Y%m%d-%H%M%S") .. ".txt"
	local ok, err = pcall(writefile, name, fullText())
	if ok then
		setStatus("Tersimpan: workspace/" .. name, C.green)
	else
		setStatus("Gagal simpan: " .. tostring(err), C.red)
	end
end)

ClearBtn.MouseButton1Click:Connect(function()
	Spy.logs = {}
	Spy.counts = {}
	refreshLog()
	setStatus("Log dibersihkan.", C.muted)
end)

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

print("[Pixel Odyssey Spy] v1.0 loaded")
