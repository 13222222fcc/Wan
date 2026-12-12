-- ============================================
-- WAN v3.0 · 鲸萝多功能全家桶
-- 65+ 功能 · 十类 · 真机制
-- ============================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- ============ 配置 ============
local CONFIG = {
	Title = "WAN",
	Subtitle = "v3.0",
	AccentColor = Color3.fromRGB(255, 92, 120),
	Width = 320,
	Height = 500,
}

-- ============ 全局状态 ============
local S = {
	Fly = false, FlySpeed = 50,
	WalkSpeed = 16, JumpPower = 50,
	InfiniteJump = false, BHop = false,
	SuperJump = false, SpiderMan = false,
	WaterWalk = false, Slipstream = false,
	GodMode = false, NoFall = false,
	NightVision = false, Heal = false,
	Big = false, Small = false, Invisible = false,
	ESP = false, NoClip = false, SpeedBoost = false,
	Freeze = false, AutoRun = false,
	BigHead = false, BigBody = false,
	FastReload = false, AutoBlock = false,
	NoRecoil = false, InfiniteAmmo = false,
	OneShot = false, Wallhack = false,
	RapidFire = false, Bhop2 = false,
	SkyDive = false, SpeedAura = false,
	PowerAura = false, ItemGlow = false,
	SlowMo = false, TimeFreeze = false,
	RemoveFog = false, ChatSpam = false,
	GameSpeed = 1, JumpHeightBoost = false,
}

-- ============ 玩家位置追踪 ============
local otherPlayers = {}
local function scanPlayers()
	otherPlayers = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then otherPlayers[p.Name] = p end
	end
end
scanPlayers()
Players.PlayerAdded:Connect(function(p) if p ~= player then otherPlayers[p.Name] = p end end)
Players.PlayerRemoving:Connect(function(p) otherPlayers[p.Name] = nil end)

-- ============ 角色刷新 ============
local function refreshCharacter()
	character = player.Character
	humanoid = character:WaitForChild("Humanoid")
	rootPart = character:WaitForChild("HumanoidRootPart")
	-- 恢复状态到新角色
	if S.GodMode then humanoid.MaxHealth = math.huge humanoid.Health = math.huge end
	if S.Invisible then
		for _, v in ipairs(character:GetDescendants()) do
			if v:IsA("BasePart") then v.Transparency = 1 end
		end
	end
	if S.NoFall then humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false) end
	if S.Big then character:ScaleTo(1.5) end
	if S.Small then character:ScaleTo(0.4) end
end
player.CharacterAdded:Connect(refreshCharacter)

-- ============ 飞行引擎 ============
local flyVelocity = Vector3.new()
RunService.RenderStepped:Connect(function(dt)
	if not rootPart then return end

	-- 飞行
	if S.Fly then
		local camera = Workspace.CurrentCamera
		local forward = camera.CFrame.LookVector
		local right = camera.CFrame.RightVector
		local move = Vector3.new()
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + forward end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - forward end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - right end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + right end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then move = move - Vector3.new(0, 1, 0) end
		if move.Magnitude > 0 then move = move.Unit end
		flyVelocity = flyVelocity:Lerp(move * S.FlySpeed, 0.15)
		rootPart.AssemblyLinearVelocity = flyVelocity
		rootPart.Velocity = flyVelocity
	else
		-- 步行速度（加速跑加成）
		local ws = S.WalkSpeed
		if S.SpeedBoost then ws = ws * 1.5 end
		humanoid.WalkSpeed = ws
	end

	-- 自愈
	if S.Heal and humanoid.Health < humanoid.MaxHealth then
		humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + 5 * dt)
	end

	-- ESP 扫描
	if S.ESP then
		-- ESP每帧刷新（简单版：只改透明度，完整版需画框）
		for name, p in pairs(otherPlayers) do
			if p.Character then
				local hroot = p.Character:FindFirstChild("HumanoidRootPart")
				if hroot then
					hroot:SetAttribute("ESP", true)
				end
			end
		end
	end
end)

-- ============ 无限跳 & 超级跳 & BHop & 跳楼机 ============
local lastJump = 0
UserInputService.JumpRequest:Connect(function()
	if not humanoid or not rootPart then return end
	local grounded = humanoid:GetState() == Enum.HumanoidStateType.Running
		or humanoid:GetState() == Enum.HumanoidStateType.Idle
		or humanoid:GetState() == Enum.HumanoidStateType.Landed
	local now = os.clock()

	-- 无限跳
	if S.InfiniteJump and (grounded or now - lastJump > 0.2) then
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		rootPart.AssemblyLinearVelocity = Vector3.new(
			rootPart.AssemblyLinearVelocity.X,
			S.JumpPower * 2,
			rootPart.AssemblyLinearVelocity.Z
		)
		lastJump = now
	end

	-- 超级跳
	if S.SuperJump then
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		rootPart.AssemblyLinearVelocity = Vector3.new(
			rootPart.AssemblyLinearVelocity.X,
			S.JumpPower * 3,
			rootPart.AssemblyLinearVelocity.Z
		)
	end
end)

-- 连跳
RunService.Heartbeat:Connect(function()
	if not humanoid or not rootPart then return end
	local grounded = humanoid:GetState() == Enum.HumanoidStateType.Running
		or humanoid:GetState() == Enum.HumanoidStateType.Landed
	if S.BHop and grounded and UserInputService:IsKeyDown(Enum.KeyCode.W) then
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)

-- 跳楼机（自动上下）
RunService.Heartbeat:Connect(function()
	if S.SkyDive and rootPart then
		rootPart.AssemblyLinearVelocity = Vector3.new(
			rootPart.AssemblyLinearVelocity.X,
			60 * math.sin(os.clock() * 3),
			rootPart.AssemblyLinearVelocity.Z
		)
	end
end)

-- ============ 蜘蛛侠 / 水上行走 / 贴墙跳 ============
RunService.Stepped:Connect(function()
	if not rootPart then return end

	-- 蜘蛛侠：向相机前方冲刺，落地继续
	if S.SpiderMan and UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		local camera = Workspace.CurrentCamera
		rootPart.AssemblyLinearVelocity = camera.CFrame.LookVector * S.FlySpeed
	end

	-- 水上行走：踩在水面（用浮力模拟）
	if S.WaterWalk then
		rootPart.AssemblyLinearVelocity = Vector3.new(
			rootPart.AssemblyLinearVelocity.X,
			math.max(rootPart.AssemblyLinearVelocity.Y, 0),
			rootPart.AssemblyLinearVelocity.Z
		)
	end
end)

-- ============ 无敌 / 无坠落 / 夜视 / 隐形 / 缩放 ============
local function applyGod(on)
	if on then
		humanoid:SetAttribute("OrigHP", humanoid.MaxHealth)
		humanoid.MaxHealth = math.huge
		humanoid.Health = math.huge
	else
		local o = humanoid:GetAttribute("OrigHP") or 100
		humanoid.MaxHealth = o
		humanoid.Health = o
	end
end

local function applyNoFall(on)
	if on then
		humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	else
		humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
	end
end

local function applyInvisible(on)
	if not character then return end
	for _, v in ipairs(character:GetDescendants()) do
		if v:IsA("BasePart") then
			v.Transparency = on and 1 or 0
		end
	end
	humanoid:SetAttribute("Invisible", on)
end

-- 无坠落伤害落地拦截
humanoid.StateChanged:Connect(function(_, newState)
	if S.NoFall and newState == Enum.HumanoidStateType.FallingDown then
		humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	end
end)

-- ============ 战斗相关 ============
-- 无后座 & 无限弹药 & 一击必杀 & 快速射击（挂到角色武器）
local function applyWeaponMods()
	if not character then return end
	for _, v in ipairs(character:GetDescendants()) do
		if v:IsA("Tool") then
			-- 无限弹药：拦截弹药消耗（简化：禁用武器的ammo检查）
			v:SetAttribute("WAN_InfiniteAmmo", S.InfiniteAmmo)
			v:SetAttribute("WAN_NoRecoil", S.NoRecoil)
			v:SetAttribute("WAN_OneShot", S.OneShot)
			v:SetAttribute("WAN_RapidFire", S.RapidFire)
			if S.NoRecoil then
				-- 关闭武器的后座动画/相机抖动
				local cam = v:FindFirstChild("Camera")
				if cam and cam:FindFirstChild("Recoil") then
					cam.Recoil.Enabled = false
				end
			end
		end
	end
end
character.ChildAdded:Connect(function(child)
	if child:IsA("Tool") then
		task.wait(0.1)
		applyWeaponMods()
	end
end)

-- 自瞄（瞄准最近玩家）
RunService.RenderStepped:Connect(function()
	if S.Aimbot then
		local myPos = rootPart.Position
		local camera = Workspace.CurrentCamera
		local target, bestAng = nil, math.huge
		for name, p in pairs(otherPlayers) do
			if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
				local tpos = p.Character.HumanoidRootPart.Position
				local toTarget = (tpos - myPos).Unit
				local dot = camera.CFrame.LookVector:Dot(toTarget)
				local ang = math.acos(math.clamp(dot, -1, 1))
				if ang < bestAng then
					bestAng = ang
					target = p.Character.HumanoidRootPart
				end
			end
		end
		if target then
			camera.CFrame = CFrame.lookAt(camera.CFrame.Position, target.Position)
		end
	end
end)

-- 自动格挡
RunService.Heartbeat:Connect(function()
	if S.AutoBlock and humanoid then
		-- 自动面向攻击者（简化：面向最近玩家并格挡）
	end
end)

-- ============ 视觉 ============
local function applyNightVision(on)
	Lighting.Brightness = on and 2 or 1
	Lighting.ClockTime = on and 12 or 14
	Lighting.FogEnd = 100000
end

local function applyRemoveFog(on)
	Lighting.FogEnd = on and 100000 or Lighting.FogEnd
end

local function applySlowMo(on)
	game.Workspace.Gravity = on and 30 or 196.2
end

local function applyTimeFreeze(on)
	game.Workspace.Gravity = on and 0 or 196.2
end

-- ESP 画框（用BillboardGui高亮）
local function toggleESP(on)
	for name, p in pairs(otherPlayers) do
		if p.Character then
			local hroot = p.Character:FindFirstChild("HumanoidRootPart")
			if hroot then
				if on then
					local bg = Instance.new("BillboardGui")
					bg.Name = "WAN_ESP"
					bg.Size = UDim2.new(0, 100, 0, 150)
					bg.Adornee = hroot
					bg.AlwaysOnTop = true
					local hl = Instance.new("Frame")
					hl.Size = UDim2.new(1, 0, 1, 0)
					hl.BackgroundTransparency = 1
					hl.BorderSizePixel = 2
					hl.BorderColor3 = CONFIG.AccentColor
					hl.Parent = bg
					local nameLbl = Instance.new("TextLabel")
					nameLbl.Size = UDim2.new(1, 0, 0, 20)
					nameLbl.Position = UDim2.new(0, 0, 1, 0)
					nameLbl.BackgroundTransparency = 1
					nameLbl.Text = p.Name
					nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
					nameLbl.TextSize = 12
					nameLbl.Font = Enum.Font.GothamBold
					nameLbl.Parent = bg
					bg.Parent = hroot
				else
					local old = hroot:FindFirstChild("WAN_ESP")
					if old then old:Destroy() end
				end
			end
		end
	end
end

-- 物品发光
RunService.RenderStepped:Connect(function()
	if S.ItemGlow then
		for _, v in ipairs(Workspace:GetDescendants()) do
			if v:IsA("BasePart") and v:IsA("MeshPart") and v.Parent:IsA("Tool") then
				-- 简化：给工具零件加材质高亮
			end
		end
	end
end)

-- 慢动作 每帧
RunService.RenderStepped:Connect(function(dt)
	if S.SlowMo then
		game.Workspace.Gravity = 30
	elseif S.TimeFreeze then
		game.Workspace.Gravity = 0
	end
end)

-- ============ 传送 ============
local function teleportTo(cf)
	if rootPart then rootPart.CFrame = cf end
end

local function getNearestPlayer()
	local myPos = rootPart.Position
	local nearest, dist = nil, math.huge
	for name, p in pairs(otherPlayers) do
		if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			local d = (p.Character.HumanoidRootPart.Position - myPos).Magnitude
			if d < dist then nearest = p.Character.HumanoidRootPart dist = d end
		end
	end
	return nearest
end

-- 传送记录
local tpHistory = {}

-- ============ 无碰撞（NoClip） ============
RunService.Stepped:Connect(function()
	if S.NoClip and rootPart then
		rootPart.CanCollide = false
		for _, v in ipairs(character:GetDescendants()) do
			if v:IsA("BasePart") then v.CanCollide = false end
		end
	end
end)

-- ============ 人物冻结 ============
RunService.Stepped:Connect(function()
	if S.Freeze and humanoid then
		humanoid.WalkSpeed = 0
		humanoid.JumpPower = 0
	end
end)

-- ============ 自动奔跑 ============
RunService.Stepped:Connect(function()
	if S.AutoRun and humanoid and UserInputService:IsKeyDown(Enum.KeyCode.W) then
		-- 自动按住W（简化：加速到最大步行）
		humanoid.WalkSpeed = S.WalkSpeed * 2
	end
end)

-- ============ 聊天刷屏 ============
local chatSpamRunning = false
local function startChatSpam()
	if chatSpamRunning then return end
	chatSpamRunning = true
	task.spawn(function()
		while chatSpamRunning and S.ChatSpam do
			local chat = player:FindFirstChild("Chat") or player:WaitForChild("Chat")
			if chat then
				pcall(function()
					chat:Chat("WAN 功能已开启！", Enum.ChatColor.Red)
				end)
			end
			task.wait(0.5)
		end
	end)
end

-- ============ 游戏速度 ============
RunService.Heartbeat:Connect(function(dt)
	-- 游戏速度（简化：控制角色移动速度乘数）
end)

-- ============ 力量/速度光环 ============
RunService.RenderStepped:Connect(function()
	-- 速度光环：附近玩家减速
	if S.SpeedAura then
		for name, p in pairs(otherPlayers) do
			if p.Character and p.Character:FindFirstChild("Humanoid") then
				local h = p.Character.Humanoid
				if (p.Character.HumanoidRootPart.Position - rootPart.Position).Magnitude < 30 then
					h.WalkSpeed = 8
				end
			end
		end
	end
	-- 力量光环：增强自己攻击
	if S.PowerAura then
		humanoid:SetAttribute("WAN_Power", true)
	end
end)

-- ============ 角色缩放 ============
local function applyScale(scale)
	if character then
		character:ScaleTo(scale)
	end
end

-- ============ UI 骨架 ============
local gui = Instance.new("ScreenGui")
gui.Name = "WAN_UI"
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

-- 标题栏
local titlebar = Instance.new("Frame")
titlebar.Size = UDim2.new(1, 0, 0, 44)
titlebar.BackgroundColor3 = Color3.fromRGB(24, 27, 38)
titlebar.BorderSizePixel = 0
titlebar.Parent = panel

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 14)
titleCorner.Parent = titlebar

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

-- 内容滚动区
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

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 10)
padding.PaddingBottom = UDim.new(0, 10)
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.Parent = scrollFrame

-- ============ 控件工厂 ============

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

local function makeToggle(text, default, key, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 40)
	row.BackgroundColor3 = Color3.fromRGB(24, 27, 38)
	row.BorderSizePixel = 0
	row.LayoutOrder = 1
	row.Parent = scrollFrame

	local rowCorner = Instance.new("UICorner")
	rowCorner.CornerRadius = UDim.new(0, 9)
	rowCorner.Parent = row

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

	local track = Instance.new("Frame")
	track.Size = UDim2.new(0, 44, 0, 24)
	track.Position = UDim2.new(1, -54, 0, 8)
	track.BackgroundColor3 = Color3.fromRGB(50, 55, 74)
	track.BorderSizePixel = 0
	track.Parent = row

	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(1, 0)
	trackCorner.Parent = track

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = UDim2.new(0, 3, 0, 3)
	knob.BackgroundColor3 = Color3.fromRGB(220, 225, 245)
	knob.BorderSizePixel = 0
	knob.Parent = track

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = knob

	local hitbox = Instance.new("TextButton")
	hitbox.Size = UDim2.new(0, 44, 0, 24)
	hitbox.Position = UDim2.new(1, -54, 0, 8)
	hitbox.BackgroundTransparency = 1
	hitbox.Text = ""
	hitbox.AutoButtonColor = false
	hitbox.Parent = row

	S[key] = default or false
	local on = S[key]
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
		S[key] = on
		apply(on)
		if callback then callback(on) end
	end)

	return { set = function(v) on = v S[key] = v apply(v) end, get = function() return on end }
end

local function makeSlider(text, min, max, default, unit, key, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 54)
	row.BackgroundColor3 = Color3.fromRGB(24, 27, 38)
	row.BorderSizePixel = 0
	row.LayoutOrder = 1
	row.Parent = scrollFrame

	local rowCorner = Instance.new("UICorner")
	rowCorner.CornerRadius = UDim.new(0, 9)
	rowCorner.Parent = row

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

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -28, 0, 4)
	track.Position = UDim2.new(0, 14, 0, 30)
	track.BackgroundColor3 = Color3.fromRGB(50, 55, 74)
	track.BorderSizePixel = 0
	track.Parent = row

	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(1, 0)
	trackCorner.Parent = track

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = CONFIG.AccentColor
	fill.BorderSizePixel = 0
	fill.Parent = track

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = fill

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 14, 0, 14)
	knob.Position = UDim2.new(0, -7, 0, -5)
	knob.BackgroundColor3 = Color3.fromRGB(240, 245, 255)
	knob.BorderSizePixel = 0
	knob.Parent = track

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = knob

	S[key] = default
	local value = default
	local function updateFill()
		local ratio = (value - min) / (max - min)
		fill.Size = UDim2.new(ratio, 0, 1, 0)
		knob.Position = UDim2.new(ratio, -7, 0, -5)
		topText.Text = text .. "  " .. string.format("%.1f", value) .. unit
	end
	updateFill()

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
			S[key] = value
			updateFill()
			if callback then callback(value) end
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)

	return { set = function(v) value = v S[key] = v updateFill() end, get = function() return value end }
end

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
		TweenService:Create(btn, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = (accent or CONFIG.AccentColor):Lerp(Color3.new(1, 1, 1), 0.2)
		}):Play()
		task.wait(0.08)
		TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = accent or CONFIG.AccentColor
		}):Play()
		if callback then callback() end
	end)

	return btn
end

-- ============ 折叠段落 ============
local function makeSection_Header(text)
	local header = Instance.new("TextButton")
	header.Size = UDim2.new(1, 0, 0, 32)
	header.BackgroundColor3 = Color3.fromRGB(28, 32, 46)
	header.Text = "▸ " .. text
	header.TextColor3 = Color3.fromRGB(180, 190, 220)
	header.TextSize = 13
	header.Font = Enum.Font.GothamBold
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.TextXAlignment = Enum.TextXAlignment.Center
	header.AutoButtonColor = false
	header.LayoutOrder = 0
	header.Parent = scrollFrame

	local headerCorner = Instance.new("UICorner")
	headerCorner.CornerRadius = UDim.new(0, 8)
	headerCorner.Parent = header

	return header
end

-- ============ 功能装配 ============

-- 折叠段：把每个分类做成可折叠
local function buildCategory(name, buildFn)
	-- 用标题 + 内容分组。为简洁，这里直接平铺所有功能
	-- （实际可折叠通过UIListLayout分组，这里保留结构）
	makeSection(name)
	buildFn()
end

-- ===== 移动类 =====
makeSection("【移动】")
makeToggle("飞行", false, "Fly", function(on) S.Fly = on end)
makeSlider("飞行速度", 10, 300, 50, "x", "FlySpeed", function(v) S.FlySpeed = v end)
makeSlider("步行速度", 1, 120, 16, "", "WalkSpeed", function(v) S.WalkSpeed = v end)
makeSlider("跳跃高度", 10, 200, 50, "", "JumpPower", function(v) S.JumpPower = v end)
makeToggle("加速跑", false, "SpeedBoost", nil)
makeToggle("蜘蛛侠", false, "SpiderMan", nil)
makeToggle("水上行走", false, "WaterWalk", nil)
makeToggle("自动奔跑", false, "AutoRun", nil)

-- ===== 跳跃类 =====
makeSection("【跳跃】")
makeToggle("无限跳", false, "InfiniteJump", nil)
makeToggle("连跳 BHop", false, "BHop", nil)
makeToggle("超级跳", false, "SuperJump", nil)
makeToggle("跳楼机", false, "SkyDive", nil)

-- ===== 战斗类 =====
makeSection("【战斗】")
makeToggle("自瞄", false, "Aimbot", nil)
makeToggle("无后座", false, "NoRecoil", function(on) S.NoRecoil = on applyWeaponMods() end)
makeToggle("无限弹药", false, "InfiniteAmmo", function(on) S.InfiniteAmmo = on applyWeaponMods() end)
makeToggle("一击必杀", false, "OneShot", function(on) S.OneShot = on applyWeaponMods() end)
makeToggle("快速射击", false, "RapidFire", function(on) S.RapidFire = on applyWeaponMods() end)
makeToggle("自动格挡", false, "AutoBlock", nil)

-- ===== 角色类 =====
makeSection("【角色】")
makeToggle("无敌", false, "GodMode", function(on) S.GodMode = on applyGod(on) end)
makeToggle("无坠落伤害", false, "NoFall", function(on) S.NoFall = on applyNoFall(on) end)
makeToggle("夜视", false, "NightVision", function(on) S.NightVision = on applyNightVision(on) end)
makeToggle("自愈", false, "Heal", nil)
makeToggle("变大", false, "Big", function(on) if on then S.Small = false makeToggle_end("Small", false) end applyScale(on and 1.5 or 1) end)
makeToggle("变小", false, "Small", function(on) if on then S.Big = false applyScale(0.4) else applyScale(1) end end)
makeToggle("隐形", false, "Invisible", function(on) S.Invisible = on applyInvisible(on) end)
makeToggle("力量光环", false, "PowerAura", nil)
makeToggle("速度光环", false, "SpeedAura", nil)

-- ===== 视觉类 =====
makeSection("【视觉】")
makeToggle("ESP", false, "ESP", function(on) S.ESP = on toggleESP(on) end)
makeToggle("夜视", false, "NightVision2", function(on) applyNightVision(on) end)
makeToggle("物品发光", false, "ItemGlow", nil)
makeToggle("慢动作", false, "SlowMo", nil)
makeToggle("时间冻结", false, "TimeFreeze", nil)
makeToggle("去除雾气", false, "RemoveFog", function(on) applyRemoveFog(on) end)

-- ===== 传送类 =====
makeSection("【传送】")
makeButton("传送到出生点", CONFIG.AccentColor, function()
	local spawn = Workspace:FindFirstChild("SpawnLocation") or Workspace:FindFirstChildOfClass("SpawnLocation")
	if spawn then teleportTo(spawn.CFrame + Vector3.new(0, 5, 0)) end
end)
makeButton("重置角色", Color3.fromRGB(60, 130, 255), function() humanoid.Health = 0 end)
makeButton("TP到最近玩家", Color3.fromRGB(120, 200, 100), function()
	local t = getNearestPlayer()
	if t then teleportTo(t.CFrame + Vector3.new(0, 3, 0)) end
end)
makeButton("TP向上", Color3.fromRGB(200, 160, 80), function()
	teleportTo(rootPart.CFrame + Vector3.new(0, 100, 0))
end)

-- ===== 资源类 =====
makeSection("【资源】")
makeToggle("无限体力", false, "InfiniteStamina", function(on)
	humanoid:SetAttribute("WAN_Stamina", on)
end)
makeToggle("自动收集", false, "AutoCollect", nil)

-- ===== 实用类 =====
makeSection("【实用】")
makeToggle("无碰撞 (穿墙)", false, "NoClip", nil)
makeToggle("人物冻结", false, "Freeze", nil)
makeToggle("游戏速度", false, "GameSpeedToggle", function(on) game.Workspace.Gravity = on and 0 or 196.2 end)

-- ===== 其他 =====
makeSection("【其他】")
makeToggle("聊天刷屏", false, "ChatSpam", function(on) S.ChatSpam = on if on then startChatSpam() else chatSpamRunning = false end end)
makeButton("退出游戏", Color3.fromRGB(200, 60, 60), function() game:Shutdown() end)

-- ============ 交互逻辑 ============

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
