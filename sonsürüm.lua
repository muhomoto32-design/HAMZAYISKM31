local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local Config = {
	AimbotEnabled = false,
	AimHoldKey = Enum.UserInputType.MouseButton2,
	TargetPart = "Head",
	MinSmooth = 0.05,
	MaxSmooth = 1.00,
	Smooth = 0.25,
	MinFOV = 60,
	MaxFOV = 500,
	AimFOV = 175,                      -- FOV kaydırıcısı ile 60px - 500px arası ayarlanır
	ShowFOV = true,

	ShiftLockEnabled = true,
	ShiftLockKey = Enum.KeyCode.LeftShift,

	ESPEnabled = true,
	ShowNames = true,
	ShowHealth = true,
	MaxDistance = 450,
	AlwaysRedColor = Color3.fromRGB(255, 50, 70),

	TeamProtection = true,
	FriendProtection = true,

	FlyEnabled = false,
	FlySpeed = 65,
	NoClipEnabled = false,

	MenuKey = Enum.KeyCode.P,
	PanicOffKey = Enum.KeyCode.Slash,

	ChristmasBgId = "rbxassetid://10799413050",
	MenuTransparency = 0.26,
}

local aimHolding = false
local menuVisible = true
local lockedTarget = nil
local activeSliderDrag = nil
local hasDrawing = type(Drawing) == "table" and type(Drawing.new) == "function"

local function isPanicKey(input)
	if input.KeyCode == Config.PanicOffKey then return true end
	if input.KeyCode == Enum.KeyCode.LeftBracket or input.KeyCode == Enum.KeyCode.RightBracket then return true end
	if input.KeyCode == Enum.KeyCode.Slash then return true end
	return false
end

local function getUIParent()
	local parent = nil
	if type(gethui) == "function" then
		pcall(function() parent = gethui() end)
	end
	if not parent then
		pcall(function() parent = CoreGui end)
	end
	if not parent then
		parent = LocalPlayer:WaitForChild("PlayerGui")
	end
	return parent
end

local uiParent = getUIParent()
local oldGui = uiParent:FindFirstChild("XenoHolidayHub_V6")
if oldGui then oldGui:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "XenoHolidayHub_V6"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = uiParent

-- Açılışta yukarıdan aşağıya düşen "HOŞ GELDİN" yazısı
local welcomeFrame = Instance.new("Frame")
welcomeFrame.Name = "WelcomeBanner"
welcomeFrame.Size = UDim2.new(0, 320, 0, 62)
welcomeFrame.Position = UDim2.new(0.5, -160, -0.18, 0)
welcomeFrame.BackgroundColor3 = Color3.fromRGB(135, 24, 38)
welcomeFrame.BackgroundTransparency = 0.15
welcomeFrame.BorderSizePixel = 0
welcomeFrame.ZIndex = 20
welcomeFrame.Parent = screenGui
Instance.new("UICorner", welcomeFrame).CornerRadius = UDim.new(0, 14)

local welcomeStroke = Instance.new("UIStroke")
welcomeStroke.Color = Color3.fromRGB(255, 225, 130)
welcomeStroke.Thickness = 2
welcomeStroke.Parent = welcomeFrame

local welcomeLabel = Instance.new("TextLabel")
welcomeLabel.Size = UDim2.new(1, -16, 1, 0)
welcomeLabel.Position = UDim2.new(0, 8, 0, 0)
welcomeLabel.BackgroundTransparency = 1
welcomeLabel.Text = "HOŞ GELDİN!"
welcomeLabel.TextColor3 = Color3.fromRGB(255, 250, 240)
welcomeLabel.TextSize = 24
welcomeLabel.Font = Enum.Font.GothamBlack
welcomeLabel.ZIndex = 21
welcomeLabel.Parent = welcomeFrame

-- Şeffaf Yılbaşı Temalı Sürüklenebilir Ana Menü
local mainFrame = Instance.new("Frame")
mainFrame.Name = "HolidayMainPanel"
mainFrame.Size = UDim2.new(0, 294, 0, 492)
mainFrame.Position = UDim2.new(0, 22, 0.18, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(14, 26, 44)
mainFrame.BackgroundTransparency = Config.MenuTransparency
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Visible = false
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)

local bgImage = Instance.new("ImageLabel")
bgImage.Name = "ChristmasBg"
bgImage.Size = UDim2.new(1, 0, 1, 0)
bgImage.BackgroundTransparency = 1
bgImage.Image = Config.ChristmasBgId
bgImage.ImageTransparency = 0.44
bgImage.ScaleType = Enum.ScaleType.Crop
bgImage.ZIndex = 1
bgImage.Parent = mainFrame
Instance.new("UICorner", bgImage).CornerRadius = UDim.new(0, 12)

local glassOverlay = Instance.new("Frame")
glassOverlay.Size = UDim2.new(1, 0, 1, 0)
glassOverlay.BackgroundColor3 = Color3.fromRGB(10, 22, 38)
glassOverlay.BackgroundTransparency = 0.36
glassOverlay.BorderSizePixel = 0
glassOverlay.ZIndex = 2
glassOverlay.Parent = mainFrame
Instance.new("UICorner", glassOverlay).CornerRadius = UDim.new(0, 12)

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(255, 95, 115)
mainStroke.Thickness = 1.6
mainStroke.Transparency = 0.15
mainStroke.Parent = mainFrame

-- Sürükleme Başlığı
local dragHeader = Instance.new("Frame")
dragHeader.Name = "DragHeader"
dragHeader.Size = UDim2.new(1, 0, 0, 44)
dragHeader.BackgroundColor3 = Color3.fromRGB(145, 26, 42)
dragHeader.BackgroundTransparency = 0.22
dragHeader.BorderSizePixel = 0
dragHeader.ZIndex = 3
dragHeader.Parent = mainFrame
Instance.new("UICorner", dragHeader).CornerRadius = UDim.new(0, 12)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -16, 0, 22)
titleLbl.Position = UDim2.new(0, 8, 0, 3)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "YILBAŞI HUB V6"
titleLbl.TextColor3 = Color3.fromRGB(255, 245, 235)
titleLbl.TextSize = 14
titleLbl.Font = Enum.Font.GothamBlack
titleLbl.ZIndex = 4
titleLbl.Parent = dragHeader

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -16, 0, 16)
statusLbl.Position = UDim2.new(0, 8, 0, 24)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "[P] Menü | [Ğ] Tümü Kapalı"
statusLbl.TextColor3 = Color3.fromRGB(205, 238, 255)
statusLbl.TextSize = 11
statusLbl.Font = Enum.Font.GothamMedium
statusLbl.ZIndex = 4
statusLbl.Parent = dragHeader

-- Menü Sürükleme
do
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	dragHeader.InputBegan:Connect(function(input)
		if activeSliderDrag then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = mainFrame.Position
			dragInput = input
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHeader.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and not activeSliderDrag and input == dragInput and dragStart and startPos then
			local delta = input.Position - dragStart
			mainFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- Ses çubuğu tarzında yatay kaydırıcı oluşturucu
local function makeBarSlider(labelText, yPos, minVal, maxVal, initVal, unitSuffix, onChanged)
	local box = Instance.new("Frame")
	box.Size = UDim2.new(1, -24, 0, 34)
	box.Position = UDim2.new(0, 12, 0, yPos)
	box.BackgroundColor3 = Color3.fromRGB(24, 32, 46)
	box.BackgroundTransparency = 0.22
	box.BorderSizePixel = 0
	box.ZIndex = 4
	box.Parent = mainFrame
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0, 74, 1, 0)
	lbl.Position = UDim2.new(0, 8, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(225, 240, 255)
	lbl.TextSize = 11
	lbl.Font = Enum.Font.GothamBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 5
	lbl.Parent = box

	local trackBg = Instance.new("Frame")
	trackBg.Size = UDim2.new(1, -136, 0, 6)
	trackBg.Position = UDim2.new(0, 80, 0.5, -3)
	trackBg.BackgroundColor3 = Color3.fromRGB(95, 102, 115)
	trackBg.BackgroundTransparency = 0.1
	trackBg.BorderSizePixel = 0
	trackBg.ZIndex = 5
	trackBg.Parent = box
	Instance.new("UICorner", trackBg).CornerRadius = UDim.new(1, 0)

	local trackFill = Instance.new("Frame")
	trackFill.Size = UDim2.new(0, 0, 1, 0)
	trackFill.Position = UDim2.new(0, 0, 0, 0)
	trackFill.BackgroundColor3 = Color3.fromRGB(52, 178, 255)
	trackFill.BorderSizePixel = 0
	trackFill.ZIndex = 6
	trackFill.Parent = trackBg
	Instance.new("UICorner", trackFill).CornerRadius = UDim.new(1, 0)

	local knobOuter = Instance.new("Frame")
	knobOuter.Size = UDim2.new(0, 18, 0, 18)
	knobOuter.Position = UDim2.new(0, -9, 0.5, -9)
	knobOuter.BackgroundColor3 = Color3.fromRGB(36, 44, 58)
	knobOuter.BorderSizePixel = 0
	knobOuter.ZIndex = 7
	knobOuter.Parent = trackBg
	Instance.new("UICorner", knobOuter).CornerRadius = UDim.new(1, 0)

	local knobInner = Instance.new("Frame")
	knobInner.Size = UDim2.new(0, 10, 0, 10)
	knobInner.Position = UDim2.new(0.5, -5, 0.5, -5)
	knobInner.BackgroundColor3 = Color3.fromRGB(52, 178, 255)
	knobInner.BorderSizePixel = 0
	knobInner.ZIndex = 8
	knobInner.Parent = knobOuter
	Instance.new("UICorner", knobInner).CornerRadius = UDim.new(1, 0)

	local valLbl = Instance.new("TextLabel")
	valLbl.Size = UDim2.new(0, 50, 1, 0)
	valLbl.Position = UDim2.new(1, -54, 0, 0)
	valLbl.BackgroundTransparency = 1
	valLbl.TextColor3 = Color3.fromRGB(95, 215, 255)
	valLbl.TextSize = 11
	valLbl.Font = Enum.Font.GothamBlack
	valLbl.TextXAlignment = Enum.TextXAlignment.Right
	valLbl.ZIndex = 5
	valLbl.Parent = box

	local hitBtn = Instance.new("TextButton")
	hitBtn.Size = UDim2.new(1, -78, 1, 0)
	hitBtn.Position = UDim2.new(0, 78, 0, 0)
	hitBtn.BackgroundTransparency = 1
	hitBtn.Text = ""
	hitBtn.ZIndex = 9
	hitBtn.Parent = box

	local function applyAlpha(alpha)
		local c = math.clamp(alpha, 0, 1)
		local raw = minVal + (maxVal - minVal) * c
		local isInteger = (unitSuffix == "m" or unitSuffix == "px")
		local snapped = isInteger and math.floor(raw + 0.5) or (math.floor(raw * 100 + 0.5) / 100)
		trackFill.Size = UDim2.new(c, 0, 1, 0)
		knobOuter.Position = UDim2.new(c, -9, 0.5, -9)
		if isInteger then
			valLbl.Text = snapped .. unitSuffix
		else
			valLbl.Text = string.format("%.2f", snapped)
		end
		onChanged(snapped)
	end

	local startAlpha = (initVal - minVal) / math.max(0.0001, (maxVal - minVal))
	applyAlpha(startAlpha)

	local function updateFromX(x)
		local absX = trackBg.AbsolutePosition.X
		local absW = trackBg.AbsoluteSize.X
		if absW <= 0 then return end
		applyAlpha((x - absX) / absW)
	end

	hitBtn.MouseButton1Down:Connect(function()
		activeSliderDrag = updateFromX
		updateFromX(UserInputService:GetMouseLocation().X)
	end)

	return box
end

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		activeSliderDrag = nil
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if activeSliderDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		activeSliderDrag(input.Position.X)
	end
end)

local function makeToggle(text, yPos, initState, cb)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -24, 0, 30)
	btn.Position = UDim2.new(0, 12, 0, yPos)
	btn.BorderSizePixel = 0
	btn.TextSize = 12
	btn.Font = Enum.Font.GothamBold
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.ZIndex = 4
	btn.Parent = mainFrame
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

	local state = initState
	local function paint()
		btn.Text = text .. ": " .. (state and "AÇIK" or "KAPALI")
		btn.BackgroundColor3 = state and Color3.fromRGB(22, 134, 90) or Color3.fromRGB(34, 46, 66)
		btn.BackgroundTransparency = state and 0.16 or 0.28
	end
	paint()

	btn.MouseButton1Click:Connect(function()
		state = not state
		paint()
		cb(state)
	end)

	return btn, function(v)
		state = v
		paint()
	end
end

local _, setAimToggleUI = makeToggle("Aimbot (Duvar Arkası)", 49, Config.AimbotEnabled, function(v)
	Config.AimbotEnabled = v
	if not v then lockedTarget = nil end
end)

-- Aim FOV Kaydırıcısı (60px - 500px)
makeBarSlider("Aim FOV:", 83, Config.MinFOV, Config.MaxFOV, Config.AimFOV, "px", function(val)
	Config.AimFOV = val
end)

-- Smooth Ayar Kaydırıcısı (0.05 yavaş -> 1.00 hızlı)
makeBarSlider("Smooth:", 121, Config.MinSmooth, Config.MaxSmooth, Config.Smooth, "", function(val)
	Config.Smooth = val
end)

local _, setShiftUI = makeToggle("ShiftLock (" .. Config.ShiftLockKey.Name .. ")", 159, Config.ShiftLockEnabled, function(v)
	Config.ShiftLockEnabled = v
	if not v then
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.AutoRotate = true end
	end
end)

local _, setEspUI = makeToggle("Duvar Arkası (Kırmızı)", 193, Config.ESPEnabled, function(v)
	Config.ESPEnabled = v
end)

-- ESP Mesafe Kaydırıcısı + Metre Yazısı
makeBarSlider("ESP Alan:", 227, 25, 1500, Config.MaxDistance, "m", function(val)
	Config.MaxDistance = val
end)

makeToggle("İsim Göster", 265, Config.ShowNames, function(v)
	Config.ShowNames = v
end)

makeToggle("Can (HP) Göster", 299, Config.ShowHealth, function(v)
	Config.ShowHealth = v
end)

makeToggle("Takım Koruma", 333, Config.TeamProtection, function(v)
	Config.TeamProtection = v
end)

-- Tehlikeli Bölüm (Fly + NoClip)
local dangerHeader = Instance.new("TextLabel")
dangerHeader.Size = UDim2.new(1, -24, 0, 18)
dangerHeader.Position = UDim2.new(0, 12, 0, 367)
dangerHeader.BackgroundTransparency = 1
dangerHeader.Text = "TEHLİKELİ BÖLÜM"
dangerHeader.TextColor3 = Color3.fromRGB(255, 110, 120)
dangerHeader.TextSize = 11
dangerHeader.Font = Enum.Font.GothamBlack
dangerHeader.ZIndex = 4
dangerHeader.Parent = mainFrame

local _, setFlyUI = makeToggle("Uçma (Fly)", 387, Config.FlyEnabled, function(v)
	Config.FlyEnabled = v
end)

local _, setNoClipUI = makeToggle("NoClip (Duvar Geçme)", 421, Config.NoClipEnabled, function(v)
	Config.NoClipEnabled = v
end)

-- Açılışta "HOŞ GELDİN" yazısı aşağı düşer, ardından menü gelir
task.spawn(function()
	local dropTween = TweenService:Create(welcomeFrame, TweenInfo.new(0.55, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, -160, 0.08, 0)
	})
	dropTween:Play()
	dropTween.Completed:Wait()
	task.wait(1.1)

	local upTween = TweenService:Create(welcomeFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Position = UDim2.new(0.5, -160, -0.18, 0)
	})
	upTween:Play()
	upTween.Completed:Wait()
	welcomeFrame.Visible = false

	menuVisible = true
	mainFrame.Visible = true
end)

-- FOV Çemberi
local fovCircle
if hasDrawing then
	pcall(function()
		fovCircle = Drawing.new("Circle")
		fovCircle.Thickness = 1.6
		fovCircle.NumSides = 64
		fovCircle.Radius = Config.AimFOV
		fovCircle.Filled = false
		fovCircle.Color = Color3.fromRGB(255, 110, 130)
		fovCircle.Transparency = 0.78
		fovCircle.Visible = false
	end)
end

local function isProtected(player)
	if player == LocalPlayer then return true end
	if Config.TeamProtection and LocalPlayer.Team and player.Team and LocalPlayer.Team == player.Team then
		return true
	end
	if Config.FriendProtection then
		local ok, isFriend = pcall(function()
			return LocalPlayer:IsFriendsWith(player.UserId)
		end)
		if ok and isFriend then return true end
	end
	return false
end

local function isAlive(char)
	if not char then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	return hum and hum.Health > 0 and hrp ~= nil
end

-- Her Zaman Kırmızı ESP
local espCache = {}

local function clearESP(plr)
	local data = espCache[plr]
	if data then
		if data.Highlight and data.Highlight.Parent then
			pcall(function() data.Highlight:Destroy() end)
		end
		if data.TextObj then
			pcall(function() data.TextObj:Remove() end)
		end
		espCache[plr] = nil
	end
end

local function updateESP()
	local cam = Workspace.CurrentCamera
	local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not cam then return end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			if not espCache[plr] then
				local entry = { Highlight = nil, TextObj = nil }
				if hasDrawing then
					pcall(function()
						local t = Drawing.new("Text")
						t.Size = 14
						t.Center = true
						t.Outline = true
						t.Font = Drawing.Fonts.Plex
						t.Visible = false
						entry.TextObj = t
					end)
				end
				espCache[plr] = entry
			end

			local entry = espCache[plr]
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local head = char and char:FindFirstChild("Head") or hrp

			if Config.ESPEnabled and char and hum and hum.Health > 0 and hrp and head then
				local dist = myHrp and math.floor((hrp.Position - myHrp.Position).Magnitude) or 0
				if dist <= Config.MaxDistance then
					if not entry.Highlight or not entry.Highlight.Parent then
						local hl = Instance.new("Highlight")
						hl.Name = "AlwaysRedESP"
						hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
						hl.FillTransparency = 0.55
						hl.OutlineTransparency = 0
						hl.Adornee = char
						hl.Parent = char
						entry.Highlight = hl
					end
					entry.Highlight.FillColor = Config.AlwaysRedColor
					entry.Highlight.OutlineColor = Config.AlwaysRedColor

					if entry.TextObj then
						local sp, onScreen = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 1.5, 0))
						if onScreen and sp.Z > 0 and (Config.ShowNames or Config.ShowHealth) then
							local partsText = {}
							if Config.ShowNames then
								table.insert(partsText, plr.Name)
							end
							if Config.ShowHealth then
								table.insert(partsText, string.format("[%d/%d HP]", math.floor(hum.Health), math.floor(hum.MaxHealth)))
							end
							table.insert(partsText, dist .. "m")

							entry.TextObj.Text = table.concat(partsText, " ")
							entry.TextObj.Position = Vector2.new(sp.X, sp.Y)
							entry.TextObj.Color = Config.AlwaysRedColor
							entry.TextObj.Visible = true
						else
							entry.TextObj.Visible = false
						end
					end
				else
					if entry.Highlight then
						pcall(function() entry.Highlight:Destroy() end)
						entry.Highlight = nil
					end
					if entry.TextObj then entry.TextObj.Visible = false end
				end
			else
				if entry.Highlight then
					pcall(function() entry.Highlight:Destroy() end)
					entry.Highlight = nil
				end
				if entry.TextObj then entry.TextObj.Visible = false end
			end
		end
	end
end

local function getAimTarget()
	local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local cam = Workspace.CurrentCamera
	if not myHrp or not cam then return nil end

	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local bestPart = nil
	local bestScore = math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if not isProtected(plr) then
			local char = plr.Character
			if isAlive(char) then
				local part = char:FindFirstChild(Config.TargetPart) or char:FindFirstChild("HumanoidRootPart")
				local dist = (part.Position - myHrp.Position).Magnitude
				if dist <= Config.MaxDistance then
					local sp, onScreen = cam:WorldToViewportPoint(part.Position)
					if onScreen and sp.Z > 0 then
						local sDist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
						if sDist <= Config.AimFOV then
							local score = sDist + dist * 0.15
							if score < bestScore then
								bestScore = score
								bestPart = part
							end
						end
					end
				end
			end
		end
	end

	return bestPart
end

local function turnChar(char, pos)
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return end
	hum.AutoRotate = false
	local flat = Vector3.new(pos.X, hrp.Position.Y, pos.Z)
	if (flat - hrp.Position).Magnitude > 0.05 then
		hrp.CFrame = hrp.CFrame:Lerp(CFrame.lookAt(hrp.Position, flat), math.clamp(Config.Smooth * 1.35, 0.05, 1))
	end
end

local function disableAllFeatures()
	Config.AimbotEnabled = false
	Config.ShiftLockEnabled = false
	Config.ESPEnabled = false
	Config.FlyEnabled = false
	Config.NoClipEnabled = false
	lockedTarget = nil
	aimHolding = false

	setAimToggleUI(false)
	setShiftUI(false)
	setEspUI(false)
	setFlyUI(false)
	setNoClipUI(false)

	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.AutoRotate = true
		hum.PlatformStand = false
	end
	for plr in pairs(espCache) do
		clearESP(plr)
	end
	statusLbl.Text = "TÜM ÖZELLİKLER KAPATILDI [Ğ]"
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end

	if isPanicKey(input) then
		disableAllFeatures()
		return
	end

	if input.KeyCode == Config.MenuKey then
		menuVisible = not menuVisible
		mainFrame.Visible = menuVisible
	elseif input.KeyCode == Config.ShiftLockKey then
		Config.ShiftLockEnabled = not Config.ShiftLockEnabled
		setShiftUI(Config.ShiftLockEnabled)
		if not Config.ShiftLockEnabled then
			local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then hum.AutoRotate = true end
		end
	elseif input.UserInputType == Config.AimHoldKey then
		aimHolding = true
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Config.AimHoldKey then
		aimHolding = false
	end
end)

Players.PlayerRemoving:Connect(clearESP)

RunService.Stepped:Connect(function()
	local char = LocalPlayer.Character
	if not char then return end

	if Config.NoClipEnabled then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide then
				part.CanCollide = false
			end
		end
	end
end)

RunService.RenderStepped:Connect(function()
	Camera = Workspace.CurrentCamera
	if not Camera then return end

	updateESP()

	local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
	if fovCircle then
		pcall(function()
			fovCircle.Position = center
			fovCircle.Radius = Config.AimFOV
			fovCircle.Visible = Config.AimbotEnabled and Config.ShowFOV
		end)
	end

	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not hrp or not hum or hum.Health <= 0 then return end

	if Config.FlyEnabled then
		hum.PlatformStand = true
		local moveDir = Vector3.zero
		local cf = Camera.CFrame
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += cf.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= cf.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= cf.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += cf.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0, 1, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.new(0, 1, 0) end

		if moveDir.Magnitude > 0 then
			hrp.AssemblyLinearVelocity = moveDir.Unit * Config.FlySpeed
		else
			hrp.AssemblyLinearVelocity = Vector3.zero
		end
	else
		if hum.PlatformStand then
			hum.PlatformStand = false
		end
	end

	if Config.AimbotEnabled and aimHolding then
		local tPlr = lockedTarget and lockedTarget.Parent and Players:GetPlayerFromCharacter(lockedTarget.Parent)
		local okTarget = lockedTarget and lockedTarget.Parent and isAlive(lockedTarget.Parent) and tPlr and not isProtected(tPlr)
		if okTarget then
			local sp, onScreen = Camera:WorldToViewportPoint(lockedTarget.Position)
			local sDist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
			okTarget = onScreen and sp.Z > 0 and sDist <= Config.AimFOV
		end

		if not okTarget then
			lockedTarget = getAimTarget()
		end

		if lockedTarget then
			local aimCF = CFrame.lookAt(Camera.CFrame.Position, lockedTarget.Position)
			Camera.CFrame = Camera.CFrame:Lerp(aimCF, math.clamp(Config.Smooth, 0.05, 1))
			turnChar(char, lockedTarget.Position)
			statusLbl.Text = "Aimbot: " .. lockedTarget.Parent.Name .. " (FOV:" .. Config.AimFOV .. "px)"
			return
		end
	else
		lockedTarget = nil
	end

	if Config.ShiftLockEnabled then
		local lv = Camera.CFrame.LookVector
		turnChar(char, hrp.Position + Vector3.new(lv.X, 0, lv.Z) * 10)
	end
end)