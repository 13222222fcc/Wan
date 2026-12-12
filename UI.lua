-- ============================================
-- 脚本UI · 鲸萝通用功能控制面板
-- 用法：把这段放进你的脚本里，功能逻辑填在
--       对应的回调函数里即可
-- ============================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

-- ============ 配置区：改这里 ============
local CONFIG = {
	Title = "鲸萝脚本",
	Subtitle = "v1.0",
	AccentColor = Color3.fromRGB(255, 92, 120),  -- 主色调
	Width = 300,
	Height = 420,
}

-- ============ UI 骨架 ============
local gui = Instance.new("ScreenGui")
gui.Name = "ScriptUI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, CONFIG.Width, 0, CONFIG.Height)
panel.Position = UDim2.new(0.5, -CONFIG.Width / 2, 0.5, -CONFIG.Height / 2)
panel.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
panel.BorderSizePixel = 0
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = panel

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(50, 55, 78)
stroke.Thickness = 1
stroke.Parent = panel

-- ============ 标题栏 ============
local titlebar = Instance.new("Frame")
titlebar.Size = UDim2.new(1, 0, 0, 44)
titlebar.BackgroundColor3 = Color3.fromRGB(24, 27, 38)
titlebar.BorderSizePixel = 0
titlebar.Parent = panel

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 14)
titleCorner.Parent = titlebar

-- 标题文字
local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(1, -60, 1, 0)
titleText.Position = UDim2.new(0, 16, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Font = Enum.Font.GothamBold
titleText.Text = CONFIG.Title .. "  " .. CONFIG.Subtitle
titleText.TextColor3 = Color3.fromRGB(235, 240, 255)
titleText.TextSize = 16
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = titlebar

-- 关闭按钮
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -36, 0, 8)
closeBtn.BackgroundColor3 = Color3.fromRGB(38, 42, 58)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(200, 205, 230)
closeBtn.TextSize = 13
closeBtn.Font = Enum.Font.Gotham
closeBtn.AutoButtonColor = false
closeBtn.Parent = titlebar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(1, 0)
closeCorner.Parent = closeBtn

-- ============ 内容滚动区 ============
local contentBg = Instance.new("Frame")
contentBg.Size = UDim2.new(1, 0, 1, -44)
contentBg.Position = UDim2.new(0, 0, 0, 44)
contentBg.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
contentBg.BorderSizePixel = 0
contentBg.ClipsDescendants = true
contentBg.Parent = panel

local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, 0, 1, 0)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 4
scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(60, 66, 92)
scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollFrame.Parent = contentBg

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 6)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scrollFrame

-- 分隔线
local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 10)
padding.PaddingBottom = UDim.new(0, 10)
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.Parent = scrollFrame

-- ============ 控件工厂 ============

-- 小标题
local function makeSection(text)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 20)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextColor3 = Color3.fromRGB(120, 130, 165)
	label.TextSize = 12
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.LayoutOrder = 0
	label.Parent = scrollFrame
	return label
end

-- 开关（Toggle）
local function makeToggle(text, default, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 40)
	row.BackgroundColor3 = Color3.fromRGB(24, 27, 38)
	row.BorderSizePixel = 0
	row.LayoutOrder = 1
	row.Parent = scrollFrame

	local rowCorner = Instance.new("UICorner")
	rowCorner.CornerRadius = UDim.new(0, 9)
	rowCorner.Parent = row

	-- 名称
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -60, 1, 0)
	label.Position = UDim2.new(0, 14, 0, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Gotham
	label.Text = text
	label.TextColor3 = Color3.fromRGB(215, 222, 245)
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	-- 开关轨道
	local track = Instance.new("Frame")
	track.Size = UDim2.new(0, 44, 0, 24)
	track.Position = UDim2.new(1, -54, 0, 8)
	track.BackgroundColor3 = Color3.fromRGB(50, 55, 74)
	track.BorderSizePixel = 0
	track.Parent = row

	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(1, 0)
	trackCorner.Parent = track

	-- 开关圆钮
	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = UDim2.new(0, 3, 0, 3)
	knob.BackgroundColor3 = Color3.fromRGB(220, 225, 245)
	knob.BorderSizePixel = 0
	knob.Parent = track

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = knob

	-- 点击区域
	local hitbox = Instance.new("TextButton")
	hitbox.Size = UDim2.new(0, 44, 0, 24)
	hitbox.Position = UDim2.new(1, -54, 0, 8)
	hitbox.BackgroundTransparency = 1
	hitbox.Text = ""
	hitbox.AutoButtonColor = false
	hitbox.Parent = row

	local on = default or false
	local function apply(enable)
		TweenService:Create(track, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = enable and CONFIG.AccentColor or Color3.fromRGB(50, 55, 74)
		}):Play()
		TweenService:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = enable and UDim2.new(1, -21, 0, 3) or UDim2.new(0, 3, 0, 3)
		}):Play()
	end

	apply(on)

	hitbox.Activated:Connect(function()
		on = not on
		apply(on)
		if callback then callback(on) end
	end)

	return { set = function(v) on = v apply(v) end, get = function() return on end }
end

-- 滑块（Slider）
local function makeSlider(text, min, max, default, unit, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 54)
	row.BackgroundColor3 = Color3.fromRGB(24, 27, 38)
	row.BorderSizePixel = 0
	row.LayoutOrder = 1
	row.Parent = scrollFrame

	local rowCorner = Instance.new("UICorner")
	rowCorner.CornerRadius = UDim.new(0, 9)
	rowCorner.Parent = row

	-- 名称 + 数值
	local topText = Instance.new("TextLabel")
	topText.Size = UDim2.new(1, -20, 0, 18)
	topText.Position = UDim2.new(0, 14, 0, 6)
	topText.BackgroundTransparency = 1
	topText.Font = Enum.Font.Gotham
	topText.Text = text .. "  " .. default .. unit
	topText.TextColor3 = Color3.fromRGB(215, 222, 245)
	topText.TextSize = 14
	topText.TextXAlignment = Enum.TextXAlignment.Left
	topText.Parent = row

	-- 滑轨
	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -28, 0, 4)
	track.Position = UDim2.new(0, 14, 0, 30)
	track.BackgroundColor3 = Color3.fromRGB(50, 55, 74)
	track.BorderSizePixel = 0
	track.Parent = row

	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(1, 0)
	trackCorner.Parent = track

	-- 填充条
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = CONFIG.AccentColor
	fill.BorderSizePixel = 0
	fill.Parent = track

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = fill

	-- 圆钮
	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 14, 0, 14)
	knob.Position = UDim2.new(0, -7, 0, -5)
	knob.BackgroundColor3 = Color3.fromRGB(240, 245, 255)
	knob.BorderSizePixel = 0
	knob.Parent = track

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = knob

	local value = default
	local function updateFill()
		local ratio = (value - min) / (max - min)
		fill.Size = UDim2.new(ratio, 0, 1, 0)
		knob.Position = UDim2.new(ratio, -7, 0, -5)
		topText.Text = text .. "  " .. string.format("%.1f", value) .. unit
	end
	updateFill()

	-- 拖动
	local dragging = false
	knob.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
			value = min + rel * (max - min)
			updateFill()
			if callback then callback(value) end
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)

	return { set = function(v) value = v updateFill() end, get = function() return value end }
end

-- 按钮
local function makeButton(text, accent, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 40)
	btn.BackgroundColor3 = accent or CONFIG.AccentColor
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextSize = 14
	btn.Font = Enum.Font.GothamBold
	btn.AutoButtonColor = false
	btn.LayoutOrder = 1
	btn.Parent = scrollFrame

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 9)
	btnCorner.Parent = btn

	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(1, 0, 0, 43)
		}):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(1, 0, 0, 40)
		}):Play()
	end)

	btn.Activated:Connect(function()
		-- 点击闪一下
		TweenService:Create(btn, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = accent and accent:Lerp(Color3.new(1, 1, 1), 0.2) or CONFIG.AccentColor:Lerp(Color3.new(1, 1, 1), 0.2)
		}):Play()
		task.wait(0.08)
		TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = accent or CONFIG.AccentColor
		}):Play()
		if callback then callback() end
	end)

	return btn
end

-- ============ 在这里添加你的功能控件 ============

-- 例子：飞行功能
makeSection("移动")
local flyToggle = makeToggle("飞行", false, function(on)
	-- 在这里写飞行的开关逻辑
	print("飞行：", on)
end)

-- 例子：速度滑块
local speedSlider = makeSlider("速度", 1, 50, 16, "x", function(v)
	-- 在这里写速度设置逻辑
	print("速度：", v)
end)

-- 例子：功能按钮
makeSection("功能")
makeButton("传送到出生点", CONFIG.AccentColor, function()
	-- 在这里写传送逻辑
	print("传送！")
end)

makeButton("重置角色", Color3.fromRGB(60, 130, 255), function()
	-- 在这里写重置逻辑
	print("重置！")
end)

-- ============ 交互逻辑 ============

-- 关闭
closeBtn.Activated:Connect(function()
	TweenService:Create(panel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		BackgroundTransparency = 1,
		GroupTransparency = 1
	}):Play()
	task.wait(0.21)
	gui:Destroy()
end)

-- 拖动窗口
local dragging, dragOffset
titlebar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragOffset = input.Position - panel.AbsolutePosition
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local newPos = input.Position - dragOffset
		panel.Position = UDim2.new(0, newPos.X, 0, newPos.Y)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)

-- 弹性弹出动画
panel.BackgroundTransparency = 1
panel.GroupTransparency = 1
TweenService:Create(panel, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
	BackgroundTransparency = 0,
	GroupTransparency = 0
}):Play()
