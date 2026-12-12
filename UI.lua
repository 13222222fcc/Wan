-- ============================================
-- UI.lua · 鲸萝独立UI · 可拖动 + 可最小化 + 动画
-- 专注UI本身，不掺脚本功能
-- ============================================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

-- ===== 主Gui =====
local gui = Instance.new("ScreenGui")
gui.Name = "WAN_UI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

-- ===== 主面板 =====
local panel = Instance.new("Frame")
panel.Name = "MainPanel"
panel.Size = UDim2.new(0, 360, 0, 520)
panel.Position = UDim2.new(0.5, -180, 0.5, -260)
panel.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
panel.BorderSizePixel = 0
panel.Parent = gui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 16)
panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(50, 56, 80)
panelStroke.Thickness = 1
panelStroke.Parent = panel

-- ===== 标题栏（整条可拖动） =====
local titlebar = Instance.new("Frame")
titlebar.Name = "TitleBar"
titlebar.Size = UDim2.new(1, 0, 0, 46)
titlebar.BackgroundColor3 = Color3.fromRGB(22, 25, 36)
titlebar.BorderSizePixel = 0
titlebar.Parent = panel

local tbCorner = Instance.new("UICorner")
tbCorner.CornerRadius = UDim.new(0, 16)
tbCorner.Parent = titlebar

-- 装饰光条
local accent = Instance.new("Frame")
accent.Size = UDim2.new(0, 4, 1, 0)
accent.Position = UDim2.new(0, 0, 0, 0)
accent.BackgroundColor3 = Color3.fromRGB(255, 92, 120)
accent.BorderSizePixel = 0
accent.Parent = titlebar

-- 标题文字
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -90, 1, 0)
title.Position = UDim2.new(0, 16, 0, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "WAN"
title.TextColor3 = Color3.fromRGB(235, 240, 255)
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = titlebar

local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, -90, 0, 14)
sub.Position = UDim2.new(0, 52, 0, 27)
sub.BackgroundTransparency = 1
sub.Font = Enum.Font.Gotham
sub.Text = "鲸萝脚本UI"
sub.TextColor3 = Color3.fromRGB(140, 148, 180)
sub.TextSize = 10
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.Parent = titlebar

-- ===== 最小化/还原按钮 =====
local minimized = false
local minBtn = Instance.new("TextButton")
minBtn.Name = "MinBtn"
minBtn.Size = UDim2.new(0, 30, 0, 30)
minBtn.Position = UDim2.new(1, -70, 0, 8)
minBtn.BackgroundColor3 = Color3.fromRGB(40, 44, 62)
minBtn.Text = "—"
minBtn.TextColor3 = Color3.fromRGB(200, 205, 230)
minBtn.TextSize = 14
minBtn.Font = Enum.Font.Gotham
minBtn.AutoButtonColor = false
minBtn.Parent = titlebar

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(1, 0)
minCorner.Parent = minBtn

-- ===== 关闭按钮 =====
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -34, 0, 8)
closeBtn.BackgroundColor3 = Color3.fromRGB(40, 44, 62)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(200, 205, 230)
closeBtn.TextSize = 13
closeBtn.Font = Enum.Font.Gotham
closeBtn.AutoButtonColor = false
closeBtn.Parent = titlebar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(1, 0)
closeCorner.Parent = closeBtn

-- ===== 左侧导航栏 =====
local nav = Instance.new("Frame")
nav.Name = "Nav"
nav.Size = UDim2.new(0, 130, 1, -46)
nav.Position = UDim2.new(0, 0, 0, 46)
nav.BackgroundColor3 = Color3.fromRGB(20, 23, 34)
nav.BorderSizePixel = 0
nav.Parent = panel

-- 高亮滑块
local highlight = Instance.new("Frame")
highlight.Name = "Highlight"
highlight.Size = UDim2.new(0, 3, 0, 34)
highlight.Position = UDim2.new(0, 0, 0, 14)
highlight.BackgroundColor3 = Color3.fromRGB(255, 92, 120)
highlight.BorderSizePixel = 0
highlight.Parent = nav

-- 导航项
local navData = {
	{ name = "主控台", icon = "◉" },
	{ name = "功能",   icon = "✦" },
	{ name = "设置",   icon = "⚙" },
	{ name = "关于",   icon = "ⓘ" },
}

local navBtns = {}
local activeNav = nil
local pages = {}

-- 创建导航按钮
local yPos = 12
for i, item in ipairs(navData) do
	local btn = Instance.new("TextButton")
	btn.Name = "Nav_" .. item.name
	btn.Size = UDim2.new(1, 0, 0, 38)
	btn.Position = UDim2.new(0, 0, 0, yPos)
	btn.BackgroundTransparency = 1
	btn.Text = item.icon .. "  " .. item.name
	btn.TextColor3 = Color3.fromRGB(150, 158, 190)
	btn.TextSize = 14
	btn.Font = Enum.Font.Gotham
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.Parent = nav
	yPos = yPos + 42

	local function select()
		-- 移动高亮条
		local target = btn.AbsolutePosition.Y - nav.AbsolutePosition.Y + 2
		TweenService:Create(highlight, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.new(0, 0, 0, target)
		}):Play()

		-- 文字变色
		for _, b in pairs(navBtns) do
			TweenService:Create(b, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				TextColor3 = Color3.fromRGB(150, 158, 190)
			}):Play()
		end
		TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			TextColor3 = Color3.fromRGB(240, 245, 255)
		}):Play()

		-- 切页
		if activeNav and pages[activeNav] then
			pages[activeNav].GroupTransparency = 1
			pages[activeNav].Visible = false
		end
		activeNav = item.name
		if pages[activeNav] then
			pages[activeNav].Visible = true
			TweenService:Create(pages[activeNav], TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				GroupTransparency = 0
			}):Play()
		end
	end

	btn.MouseEnter:Connect(function()
		if activeNav ~= item.name then
			TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				TextColor3 = Color3.fromRGB(200, 208, 235)
			}):Play()
		end
	end)
	btn.MouseLeave:Connect(function()
		if activeNav ~= item.name then
			TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				TextColor3 = Color3.fromRGB(150, 158, 190)
			}):Play()
		end
	end)
	btn.Activated:Connect(select)

	navBtns[item.name] = btn
end

-- ===== 内容区 =====
local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1, -130, 1, -46)
content.Position = UDim2.new(0, 130, 0, 46)
content.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
content.BorderSizePixel = 0
content.Parent = panel

-- ===== 页面容器 =====
local function makePage(name)
	local pg = Instance.new("Frame")
	pg.Name = name .. "Page"
	pg.Size = UDim2.new(1, 0, 1, 0)
	pg.BackgroundTransparency = 1
	pg.Visible = false
	pg.GroupTransparency = 1
	pg.Parent = content
	pages[name] = pg
	return pg
end

-- ===== 主控台页 =====
local mainPage = makePage("主控台")
local welcome = Instance.new("TextLabel")
welcome.Size = UDim2.new(1, -20, 0, 30)
welcome.Position = UDim2.new(0, 10, 0, 16)
welcome.BackgroundTransparency = 1
welcome.Font = Enum.Font.GothamBold
welcome.Text = "欢迎使用 WAN"
welcome.TextColor3 = Color3.fromRGB(235, 240, 255)
welcome.TextSize = 18
welcome.TextXAlignment = Enum.TextXAlignment.Left
welcome.Parent = mainPage

local desc = Instance.new("TextLabel")
desc.Size = UDim2.new(1, -20, 0, 40)
desc.Position = UDim2.new(0, 10, 0, 48)
desc.BackgroundTransparency = 1
desc.Font = Enum.Font.Gotham
desc.Text = "点击左侧「功能」页签\n查看全部脚本功能开关"
desc.TextColor3 = Color3.fromRGB(140, 148, 180)
desc.TextSize = 12
desc.TextXAlignment = Enum.TextXAlignment.Left
desc.TextYAlignment = Enum.TextYAlignment.Top
desc.Parent = mainPage

-- 状态卡片
local statusCard = Instance.new("Frame")
statusCard.Size = UDim2.new(1, -20, 0, 70)
statusCard.Position = UDim2.new(0, 10, 0, 100)
statusCard.BackgroundColor3 = Color3.fromRGB(24, 27, 38)
statusCard.BorderSizePixel = 0
statusCard.Parent = mainPage
local sc = Instance.new("UICorner")
sc.CornerRadius = UDim.new(0, 10)
sc.Parent = statusCard

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.new(0, 10, 0, 10)
statusDot.Position = UDim2.new(0, 14, 0, 14)
statusDot.BackgroundColor3 = Color3.fromRGB(120, 255, 150)
statusDot.BorderSizePixel = 0
statusDot.Parent = statusCard
local dc = Instance.new("UICorner")
dc.CornerRadius = UDim.new(1, 0)
dc.Parent = statusDot

local statusText = Instance.new("TextLabel")
statusText.Size = UDim2.new(1, -40, 1, 0)
statusText.Position = UDim2.new(0, 30, 0, 0)
statusText.BackgroundTransparency = 1
statusText.Font = Enum.Font.Gotham
statusText.Text = "系统状态：正常\nUI 已加载"
statusText.TextColor3 = Color3.fromRGB(200, 208, 235)
statusText.TextSize = 12
statusText.TextXAlignment = Enum.TextXAlignment.Left
statusText.TextYAlignment = Enum.TextYAlignment.Center
statusText.Parent = statusCard

-- ===== 功能页（占位，功能开关挂这里） =====
local featPage = makePage("功能")
local featScroll = Instance.new("ScrollingFrame")
featScroll.Size = UDim2.new(1, 0, 1, 0)
featScroll.BackgroundTransparency = 1
featScroll.BorderSizePixel = 0
featScroll.ScrollBarThickness = 4
featScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
featScroll.Parent = featPage

local featLayout = Instance.new("UIListLayout")
featLayout.Padding = UDim.new(0, 6)
featLayout.SortOrder = Enum.SortOrder.LayoutOrder
featLayout.Parent = featScroll

local featPad = Instance.new("UIPadding")
featPad.PaddingTop = UDim.new(0, 10)
featPad.PaddingLeft = UDim.new(0, 10)
featPad.PaddingRight = UDim.new(0, 10)
featPad.PaddingBottom = UDim.new(0, 10)
featPad.Parent = featScroll

-- 示例：飞行开关（功能逻辑由脚本端处理，这里只发信号）
local function addToggle(text, cb)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 42)
	row.BackgroundColor3 = Color3.fromRGB(24, 27, 38)
	row.BorderSizePixel = 0
	row.Parent = featScroll
	local rc = Instance.new("UICorner")
	rc.CornerRadius = UDim.new(0, 9)
	rc.Parent = row

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -60, 1, 0)
	lbl.Position = UDim2.new(0, 14, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.Gotham
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(215, 222, 245)
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local track = Instance.new("Frame")
	track.Size = UDim2.new(0, 44, 0, 24)
	track.Position = UDim2.new(1, -54, 0, 9)
	track.BackgroundColor3 = Color3.fromRGB(50, 55, 74)
	track.BorderSizePixel = 0
	track.Parent = row
	local tkc = Instance.new("UICorner")
	tkc.CornerRadius = UDim.new(1, 0)
	tkc.Parent = track

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = UDim2.new(0, 3, 0, 3)
	knob.BackgroundColor3 = Color3.fromRGB(220, 225, 245)
	knob.BorderSizePixel = 0
	knob.Parent = track
	local kc = Instance.new("UICorner")
	kc.CornerRadius = UDim.new(1, 0)
	kc.Parent = knob

	local hit = Instance.new("TextButton")
	hit.Size = UDim2.new(0, 44, 0, 24)
	hit.Position = UDim2.new(1, -54, 0, 9)
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.Parent = row

	local on = false
	hit.MouseButton1Click:Connect(function()
		on = not on
		TweenService:Create(track, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = on and Color3.fromRGB(255,92,120) or Color3.fromRGB(50,55,74)
		}):Play()
		TweenService:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = on and UDim2.new(1,-21,0,3) or UDim2.new(0,3,0,3)
		}):Play()
		if cb then pcall(cb, on) end
	end)
end

-- ===== 设置页（占位） =====
local setPage = makePage("设置")
local setLabel = Instance.new("TextLabel")
setLabel.Size = UDim2.new(1, -20, 0, 60)
setLabel.Position = UDim2.new(0, 10, 0, 120)
setLabel.BackgroundTransparency = 1
setLabel.Font = Enum.Font.Gotham
setLabel.Text = "设置页\n主题 / 快捷键 / 更新\n（功能开发中）"
setLabel.TextColor3 = Color3.fromRGB(140, 148, 180)
setLabel.TextSize = 13
setLabel.TextXAlignment = Enum.TextXAlignment.Center
setLabel.TextYAlignment = Enum.TextYAlignment.Center
setLabel.Parent = setPage

-- ===== 关于页 =====
local aboutPage = makePage("关于")
local aboutLabel = Instance.new("TextLabel")
aboutLabel.Size = UDim2.new(1, -20, 0, 100)
aboutLabel.Position = UDim2.new(0, 10, 0, 100)
aboutLabel.BackgroundTransparency = 1
aboutLabel.Font = Enum.Font.Gotham
aboutLabel.Text = "WAN 脚本UI\n鲸萝手作 · v1.0\n\n可拖动 · 可最小化\n流畅动画 · 纯净无依赖"
aboutLabel.TextColor3 = Color3.fromRGB(140, 148, 180)
aboutLabel.TextSize = 13
aboutLabel.TextXAlignment = Enum.TextXAlignment.Center
aboutLabel.TextYAlignment = Enum.TextYAlignment.Center
aboutLabel.Parent = aboutPage

-- ===== 交互逻辑 =====

-- 关闭
closeBtn.MouseButton1Click:Connect(function()
	TweenService:Create(panel, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		BackgroundTransparency = 1,
		GroupTransparency = 1
	}):Play()
	task.wait(0.26)
	gui:Destroy()
end)

-- 最小化/还原
minBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	if minimized then
		TweenService:Create(panel, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, 360, 0, 46),
			Position = UDim2.new(0, panel.AbsolutePosition.X - gui.AbsolutePosition.X, 1, -60)
		}):Play()
		TweenService:Create(content, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			GroupTransparency = 1
		}):Play()
		minBtn.Text = "▢"
	else
		TweenService:Create(panel, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, 360, 0, 520)
		}):Play()
		TweenService:Create(content, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			GroupTransparency = 0
		}):Play()
		minBtn.Text = "—"
	end
end)

-- 拖动（稳）
local dragging, dragStart, panelStart
titlebar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		panelStart = panel.AbsolutePosition
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - dragStart
		panel.Position = UDim2.new(0, panelStart.X + delta.X, 0, panelStart.Y + delta.Y)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)

-- 弹性弹出
panel.BackgroundTransparency = 1
panel.GroupTransparency = 1
TweenService:Create(panel, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
	BackgroundTransparency = 0,
	GroupTransparency = 0
}):Play()

-- 默认选中主控台
task.defer(function()
	navBtns["主控台"]:Activated:Fire()
end)

-- 示例功能（UI端测试用，脚本端可删）
addToggle("飞行")
addToggle("无敌")
addToggle("夜视")
