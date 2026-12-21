--!strict
-- GALAXY DEFENDER | Roblox 2D client
-- Port baseline based exclusively on source commit ac265ee.
-- Screen-space game: no 3D character or world camera gameplay.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Config = require(ReplicatedStorage:WaitForChild("GalaxyDefender"):WaitForChild("GameConfig"))
local sessionEvent = ReplicatedStorage:WaitForChild("GalaxyDefender"):WaitForChild("Remotes"):WaitForChild("SessionEvent")

local old = playerGui:FindFirstChild("GalaxyDefenderGui")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "GalaxyDefenderGui"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = playerGui

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function stroke(parent: Instance, color: Color3, thickness: number)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Parent = parent
	return s
end

local function label(parent: Instance, text: string, size: number, color: Color3, font: Enum.Font?)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = color
	l.TextSize = size
	l.Font = font or Enum.Font.GothamBold
	l.TextWrapped = true
	l.Parent = parent
	return l
end

local function button(parent: Instance, text: string, size: UDim2, position: UDim2, color: Color3)
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = position
	b.BackgroundColor3 = color
	b.Text = text
	b.TextColor3 = Color3.fromRGB(3, 8, 20)
	b.TextSize = 18
	b.Font = Enum.Font.GothamBlack
	b.AutoButtonColor = true
	b.Parent = parent
	corner(b, 10)
	return b
end

local function panel(parent: Instance, size: UDim2, position: UDim2)
	local f = Instance.new("Frame")
	f.Size = size
	f.Position = position
	f.BackgroundColor3 = Color3.fromRGB(7, 13, 32)
	f.BackgroundTransparency = 0.08
	f.Parent = parent
	corner(f, 18)
	stroke(f, Color3.fromRGB(76, 201, 240), 2)
	return f
end

local cyan = Color3.fromRGB(76, 201, 240)
local pale = Color3.fromRGB(144, 224, 239)
local white = Color3.fromRGB(245, 250, 255)
local dark = Color3.fromRGB(2, 3, 10)

local backdrop = Instance.new("Frame")
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.BackgroundColor3 = dark
backdrop.Parent = gui

local background = Instance.new("ImageLabel")
background.Name = "SpaceBackground"
background.Size = UDim2.fromScale(1, 1)
background.BackgroundTransparency = 1
background.Image = Config.BackgroundImage
background.ImageTransparency = 0.12
background.ScaleType = Enum.ScaleType.Crop
background.Parent = backdrop

local tint = Instance.new("Frame")
tint.Size = UDim2.fromScale(1, 1)
tint.BackgroundColor3 = Color3.fromRGB(2, 5, 18)
tint.BackgroundTransparency = 0.28
tint.Parent = backdrop

local menu = Instance.new("Frame")
menu.Name = "MainMenu"
menu.Size = UDim2.fromScale(1, 1)
menu.BackgroundTransparency = 1
menu.Parent = gui

local title = label(menu, "🚀  GALAXY DEFENDER  🚀", 42, cyan, Enum.Font.GothamBlack)
title.Size = UDim2.new(0.8, 0, 0, 62)
title.Position = UDim2.new(0.1, 0, 0.10, 0)
title.TextXAlignment = Enum.TextXAlignment.Center

local subtitle = label(menu, "SURVIVE THE GALAXY. DESTROY THE ENEMY FLEET.", 15, pale)
subtitle.Size = UDim2.new(0.8, 0, 0, 28)
subtitle.Position = UDim2.new(0.1, 0, 0.19, 0)

local menuPanel = panel(menu, UDim2.new(0, 390, 0, 340), UDim2.new(0.5, -195, 0.29, 0))
menuPanel.AnchorPoint = Vector2.new(0, 0)

local difficultyTitle = label(menuPanel, "SELECT DIFFICULTY", 17, pale)
difficultyTitle.Size = UDim2.new(1, -30, 0, 30)
difficultyTitle.Position = UDim2.fromOffset(15, 18)

local selectedDifficulty = "normal"
local difficultyButtons: {[string]: TextButton} = {}
local difficultyOrder = {"easy", "normal", "hard", "super", "impossible"}
for index, key in difficultyOrder do
	local cfg = Config.Difficulties[key]
	local b = button(menuPanel, cfg.label, UDim2.new(0, 112, 0, 38), UDim2.fromOffset(16 + ((index - 1) % 3) * 120, 60 + math.floor((index - 1) / 3) * 48), Color3.fromRGB(24, 37, 64))
	b.TextColor3 = white
	b.TextSize = 12
	difficultyButtons[key] = b
	b.MouseButton1Click:Connect(function()
		selectedDifficulty = key
		for name, item in difficultyButtons do
			item.BackgroundColor3 = if name == key then Config.Difficulties[name].color else Color3.fromRGB(24, 37, 64)
			item.TextColor3 = if name == key then dark else white
		end
	end)
end
difficultyButtons.normal.BackgroundColor3 = cyan
difficultyButtons.normal.TextColor3 = dark

local missionPanel = Instance.new("Frame")
missionPanel.Size = UDim2.new(1, -32, 0, 112)
missionPanel.Position = UDim2.fromOffset(16, 166)
missionPanel.BackgroundColor3 = Color3.fromRGB(12, 24, 48)
missionPanel.Parent = menuPanel
corner(missionPanel, 12)
stroke(missionPanel, Color3.fromRGB(54, 112, 145), 1)
local missionTitle = label(missionPanel, "📅  DAILY MISSIONS", 15, pale)
missionTitle.Size = UDim2.new(1, -20, 0, 28)
missionTitle.Position = UDim2.fromOffset(10, 7)
local missionText = label(missionPanel, "Destroy enemies  •  Collect XP  •  Survive", 12, white, Enum.Font.Gotham)
missionText.Size = UDim2.new(1, -20, 0, 28)
missionText.Position = UDim2.fromOffset(10, 38)
local missionReward = label(missionPanel, "DAILY BONUS  +100 XP", 12, Color3.fromRGB(255, 210, 26))
missionReward.Size = UDim2.new(1, -20, 0, 25)
missionReward.Position = UDim2.fromOffset(10, 70)

local startButton = button(menuPanel, "▶   START GAME", UDim2.new(1, -32, 0, 48), UDim2.fromOffset(16, 288), cyan)
startButton.TextSize = 19

local bottom = Instance.new("Frame")
bottom.BackgroundTransparency = 1
bottom.Size = UDim2.new(0, 430, 0, 72)
bottom.Position = UDim2.new(0.5, -215, 1, -86)
bottom.Parent = menu
local bottomLayout = Instance.new("UIListLayout")
bottomLayout.FillDirection = Enum.FillDirection.Horizontal
bottomLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
bottomLayout.VerticalAlignment = Enum.VerticalAlignment.Center
bottomLayout.Padding = UDim.new(0, 12)
bottomLayout.Parent = bottom

local function menuIcon(text: string, imageId: string?)
	local b = Instance.new("ImageButton")
	b.Size = UDim2.fromOffset(58, 58)
	b.BackgroundColor3 = Color3.fromRGB(7, 13, 32)
	b.Image = imageId and ("rbxassetid://" .. imageId) or ""
	b.Parent = bottom
	corner(b, 12)
	stroke(b, cyan, 2)
	if not imageId then
		local t = label(b, text, 27, white)
		t.Size = UDim2.fromScale(1, 1)
	end
	return b
end

local leaderboardButton = menuIcon("🏆", "134823929126861")
local collectionButton = menuIcon("📕", "82722478640267")
local homeButton = menuIcon("⌂", "120298344339487")
local helpButton = menuIcon("?", "78556538824531")
local profileButton = button(menu, "👤", UDim2.fromOffset(48, 48), UDim2.new(1, -60, 0, 12), Color3.fromRGB(8, 16, 35))
profileButton.TextColor3 = white
profileButton.TextSize = 24

local overlay = Instance.new("Frame")
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundColor3 = Color3.fromRGB(1, 4, 14)
overlay.BackgroundTransparency = 0.08
overlay.Visible = false
overlay.Parent = gui

local gameLayer = Instance.new("Frame")
gameLayer.Name = "GameLayer"
gameLayer.Size = UDim2.fromScale(1, 1)
gameLayer.BackgroundTransparency = 1
gameLayer.Visible = false
gameLayer.Parent = gui

local hud = Instance.new("Frame")
hud.Size = UDim2.new(1, -24, 0, 44)
hud.Position = UDim2.fromOffset(12, 8)
hud.BackgroundTransparency = 1
hud.Parent = gameLayer

local hudLayout = Instance.new("UIListLayout")
hudLayout.FillDirection = Enum.FillDirection.Horizontal
hudLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
hudLayout.VerticalAlignment = Enum.VerticalAlignment.Center
hudLayout.Padding = UDim.new(0, 7)
hudLayout.Parent = hud

local function statBox(text: string)
	local f = Instance.new("Frame")
	f.Size = UDim2.fromOffset(116, 36)
	f.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	f.BackgroundTransparency = 0.18
	f.Parent = hud
	corner(f, 8)
	stroke(f, cyan, 1)
	local t = label(f, text, 13, white)
	t.Size = UDim2.fromScale(1, 1)
	return t
end

local levelLabel = statBox("LEVEL 1")
local livesLabel = statBox("LIVES 3")
local killsLabel = statBox("KILLS 0")
local weaponLabel = statBox("WEAPON PISTOL")

local xpBack = Instance.new("Frame")
xpBack.Size = UDim2.new(0.42, 0, 0, 14)
xpBack.Position = UDim2.new(0.29, 0, 0, 58)
xpBack.BackgroundColor3 = Color3.fromRGB(35, 40, 55)
xpBack.Parent = gameLayer
corner(xpBack, 8)
stroke(xpBack, white, 1)
local xpFill = Instance.new("Frame")
xpFill.Size = UDim2.fromScale(0, 1)
xpFill.BackgroundColor3 = Color3.fromRGB(0, 255, 150)
xpFill.Parent = xpBack
corner(xpFill, 8)
local xpText = label(gameLayer, "0 / 100 XP", 12, white)
xpText.Size = UDim2.new(0.42, 0, 0, 20)
xpText.Position = UDim2.new(0.29, 0, 0, 74)

local playerShip = Instance.new("TextLabel")
playerShip.Name = "PlayerShip"
playerShip.Size = UDim2.fromOffset(42, 42)
playerShip.AnchorPoint = Vector2.new(0.5, 0.5)
playerShip.BackgroundTransparency = 1
playerShip.Text = "▲"
playerShip.TextColor3 = cyan
playerShip.TextSize = 38
playerShip.Font = Enum.Font.GothamBlack
playerShip.Parent = gameLayer

local state = {
	running = false, paused = false, level = 1, xp = 0, xpNeeded = Config.XPToNextLevel,
	lives = Config.StartingLives, kills = 0, damage = Config.PlayerDamage,
	speed = Config.PlayerSpeed, fireInterval = Config.FireInterval, xpBonus = 1,
	multishot = 1, shield = 0, luck = 0, weapon = "Pistol",
	playerPos = Vector2.new(0, 0), lastShot = 0, lastSpawn = 0,
	enemies = {} :: {any}, bullets = {} :: {any}, orbs = {} :: {any},
	keys = {} :: {[Enum.KeyCode]: boolean}, difficulty = "normal",
}

local function makeCircle(parent: Instance, size: number, color: Color3, text: string?)
	local f = Instance.new("TextLabel")
	f.Size = UDim2.fromOffset(size, size)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.BackgroundColor3 = color
	f.Text = text or ""
	f.TextColor3 = white
	f.TextSize = math.max(10, size * 0.55)
	f.Font = Enum.Font.GothamBlack
	f.Parent = parent
	corner(f, size)
	return f
end

local function updateHud()
	levelLabel.Text = "LEVEL " .. state.level
	livesLabel.Text = "LIVES " .. state.lives
	killsLabel.Text = "KILLS " .. state.kills
	weaponLabel.Text = "WEAPON " .. string.upper(state.weapon)
	xpText.Text = tostring(state.xp) .. " / " .. tostring(state.xpNeeded) .. " XP"
	xpFill.Size = UDim2.fromScale(math.clamp(state.xp / state.xpNeeded, 0, 1), 1)
end

local function clearEntities()
	for _, group in {state.enemies, state.bullets, state.orbs} do
		for _, item in group do
			if item.gui then item.gui:Destroy() end
		end
		table.clear(group)
	end
end

local function showMenu()
	state.running = false
	state.paused = false
	gameLayer.Visible = false
	menu.Visible = true
	overlay.Visible = false
end

local function endRun()
	state.running = false
	overlay.Visible = true
	overlay:ClearAllChildren()
	local panelFrame = panel(overlay, UDim2.fromOffset(380, 250), UDim2.new(0.5, -190, 0.5, -125))
	local heading = label(panelFrame, "💥  GAME OVER", 30, cyan)
	heading.Size = UDim2.new(1, -24, 0, 60)
	heading.Position = UDim2.fromOffset(12, 22)
	local details = label(panelFrame, "LEVEL  " .. state.level .. "     •     KILLS  " .. state.kills, 18, white)
	details.Size = UDim2.new(1, -24, 0, 36)
	details.Position = UDim2.fromOffset(12, 94)
	local again = button(panelFrame, "PLAY AGAIN", UDim2.new(1, -36, 0, 44), UDim2.fromOffset(18, 150), cyan)
	again.MouseButton1Click:Connect(function()
		overlay.Visible = false
		showMenu()
	end)
	sessionEvent:FireServer("RunFinished", {level = state.level, kills = state.kills})
end

local function makePause()
	state.paused = true
	overlay.Visible = true
	overlay:ClearAllChildren()
	local panelFrame = panel(overlay, UDim2.fromOffset(390, 250), UDim2.new(0.5, -195, 0.5, -125))
	local heading = label(panelFrame, "⏸  PAUSED", 30, cyan)
	heading.Size = UDim2.new(1, -20, 0, 54)
	heading.Position = UDim2.fromOffset(10, 20)
	local resume = button(panelFrame, "RESUME", UDim2.new(1, -40, 0, 46), UDim2.fromOffset(20, 100), cyan)
	local exit = button(panelFrame, "END RUN", UDim2.new(1, -40, 0, 42), UDim2.fromOffset(20, 160), Color3.fromRGB(255, 110, 110))
	resume.MouseButton1Click:Connect(function() state.paused = false; overlay.Visible = false end)
	exit.MouseButton1Click:Connect(function() endRun() end)
end

local upgradePanel: Frame? = nil
local function openLevelUp()
	state.paused = true
	overlay.Visible = true
	overlay:ClearAllChildren()
	upgradePanel = panel(overlay, UDim2.new(0.9, 0, 0, 330), UDim2.new(0.05, 0, 0.5, -165))
	local heading = label(upgradePanel, "🆙  LEVEL UP!", 30, cyan)
	heading.Size = UDim2.new(1, -20, 0, 50)
	heading.Position = UDim2.fromOffset(10, 12)
	local sub = label(upgradePanel, "CHOOSE ONE UPGRADE", 14, pale)
	sub.Size = UDim2.new(1, -20, 0, 26)
	sub.Position = UDim2.fromOffset(10, 62)
	local choices = {}
	local pool = table.clone(Config.Upgrades)
	for _ = 1, math.min(3, #pool) do
		local index = math.random(1, #pool)
		table.insert(choices, table.remove(pool, index))
	end
	for index, upgrade in choices do
		local card = button(upgradePanel, upgrade.icon .. "\n" .. upgrade.name .. "\n\n" .. upgrade.description, UDim2.new(0.29, 0, 0, 190), UDim2.new(0.04 + (index - 1) * 0.335, 0, 0, 112), Color3.fromRGB(17, 26, 56))
		card.TextColor3 = white
		card.TextSize = 15
		card.TextWrapped = true
		stroke(card, if upgrade.rarity == "legendary" then Color3.fromRGB(255, 210, 26) elseif upgrade.rarity == "epic" then Color3.fromRGB(180, 76, 255) else cyan, 2)
		card.MouseButton1Click:Connect(function()
			if upgrade.id == "damage" then state.damage *= 1.25
			elseif upgrade.id == "fireRate" then state.fireInterval *= 0.85
			elseif upgrade.id == "speed" then state.speed *= 1.12
			elseif upgrade.id == "maxHealth" then state.lives += 1
			elseif upgrade.id == "xp" then state.xpBonus += 0.2
			elseif upgrade.id == "multishot" then state.multishot = math.min(5, state.multishot + 1)
			elseif upgrade.id == "luck" then state.luck += 1
			elseif upgrade.id == "shield" then state.shield += 1 end
			overlay.Visible = false
			state.paused = false
			updateHud()
		end)
	end
end

local function addXP(amount: number)
	state.xp += math.max(1, math.floor(amount * state.xpBonus * Config.Difficulties[state.difficulty].xp))
	while state.xp >= state.xpNeeded do
		state.xp -= state.xpNeeded
		state.level += 1
		state.xpNeeded = math.floor(state.xpNeeded * 1.22 + 20)
		updateHud()
		openLevelUp()
		break
	end
	updateHud()
end

local function spawnEnemy()
	local camera = workspace.CurrentCamera
	local size = camera.ViewportSize
	local side = math.random(1, 4)
	local pos = if side == 1 then Vector2.new(math.random(0, size.X), -30)
		elseif side == 2 then Vector2.new(size.X + 30, math.random(0, size.Y))
		elseif side == 3 then Vector2.new(math.random(0, size.X), size.Y + 30)
		else Vector2.new(-30, math.random(0, size.Y))
	local hp = Config.EnemyBaseHP * Config.Difficulties[state.difficulty].enemyHP * (1 + (state.level - 1) * 0.12)
	local guiObject = makeCircle(gameLayer, 30, Color3.fromRGB(255, 70, 90), "◆")
	guiObject.TextSize = 19
	guiObject.Position = UDim2.fromOffset(pos.X, pos.Y)
	table.insert(state.enemies, {pos = pos, hp = hp, maxHp = hp, gui = guiObject, speed = Config.EnemySpeed + state.level * 2})
end

local function nearestEnemy()
	local nearest = nil
	local best = math.huge
	for _, enemy in state.enemies do
		local d = (enemy.pos - state.playerPos).Magnitude
		if d < best then best = d; nearest = enemy end
	end
	return nearest
end

local function fireWeapon(now: number)
	if now - state.lastShot < state.fireInterval then return end
	local target = nearestEnemy()
	if not target then return end
	state.lastShot = now
	local weapon = Config.Weapons[state.weapon]
	local baseDirection = (target.pos - state.playerPos).Unit
	local pellets = if state.weapon == "Shotgun" then weapon.pellets else state.multishot
	for index = 1, pellets do
		local angle = if pellets > 1 then (index - (pellets + 1) / 2) * (if state.weapon == "Shotgun" then weapon.spread else 0.08) else 0
		local direction = Vector2.new(baseDirection.X * math.cos(angle) - baseDirection.Y * math.sin(angle), baseDirection.X * math.sin(angle) + baseDirection.Y * math.cos(angle))
		local bullet = makeCircle(gameLayer, weapon.radius * 2, weapon.color, "")
		bullet.BackgroundTransparency = 0
		bullet.Position = UDim2.fromOffset(state.playerPos.X, state.playerPos.Y)
		table.insert(state.bullets, {pos = state.playerPos, velocity = direction * weapon.speed, damage = state.damage * weapon.damage / Config.PlayerDamage, gui = bullet, life = 1.5, splash = weapon.splash or 0})
	end
end

local function startGame()
	clearEntities()
	state.level = 1; state.xp = 0; state.xpNeeded = Config.XPToNextLevel
	state.lives = math.max(1, Config.StartingLives + Config.Difficulties[selectedDifficulty].extraLives)
	state.kills = 0; state.damage = Config.PlayerDamage; state.speed = Config.PlayerSpeed
	state.fireInterval = Config.FireInterval; state.xpBonus = 1; state.multishot = 1
	state.shield = 0; state.luck = 0; state.weapon = "Pistol"
	state.difficulty = selectedDifficulty; state.paused = false; state.running = true
	local viewport = workspace.CurrentCamera.ViewportSize
	state.playerPos = Vector2.new(viewport.X / 2, viewport.Y / 2)
	playerShip.Position = UDim2.fromOffset(state.playerPos.X, state.playerPos.Y)
	menu.Visible = false; gameLayer.Visible = true; overlay.Visible = false
	updateHud()
end

startButton.MouseButton1Click:Connect(startGame)
leaderboardButton.MouseButton1Click:Connect(function()
	overlay.Visible = true; overlay:ClearAllChildren()
	local p = panel(overlay, UDim2.fromOffset(380, 210), UDim2.new(0.5, -190, 0.5, -105))
	local t = label(p, "🏆  LEADERBOARD", 25, cyan); t.Size = UDim2.new(1, -20, 0, 60); t.Position = UDim2.fromOffset(10, 25)
	local info = label(p, "Global leaderboards will be connected in a later server-data pass.", 14, white); info.Size = UDim2.new(1, -30, 0, 60); info.Position = UDim2.fromOffset(15, 85)
	local close = button(p, "CLOSE", UDim2.new(1, -40, 0, 38), UDim2.fromOffset(20, 155), cyan)
	close.MouseButton1Click:Connect(function() overlay.Visible = false end)
end)
collectionButton.MouseButton1Click:Connect(function()
	overlay.Visible = true; overlay:ClearAllChildren()
	local p = panel(overlay, UDim2.fromOffset(380, 210), UDim2.new(0.5, -190, 0.5, -105))
	local t = label(p, "📕  ENEMY COLLECTION", 23, cyan); t.Size = UDim2.new(1, -20, 0, 60); t.Position = UDim2.fromOffset(10, 25)
	local info = label(p, "Enemy and boss collection entries are being ported from the original source.", 14, white); info.Size = UDim2.new(1, -30, 0, 60); info.Position = UDim2.fromOffset(15, 85)
	local close = button(p, "CLOSE", UDim2.new(1, -40, 0, 38), UDim2.fromOffset(20, 155), cyan)
	close.MouseButton1Click:Connect(function() overlay.Visible = false end)
end)
helpButton.MouseButton1Click:Connect(function()
	overlay.Visible = true; overlay:ClearAllChildren()
	local p = panel(overlay, UDim2.fromOffset(440, 280), UDim2.new(0.5, -220, 0.5, -140))
	local t = label(p, "📖  HOW TO PLAY", 26, cyan); t.Size = UDim2.new(1, -20, 0, 54); t.Position = UDim2.fromOffset(10, 15)
	local info = label(p, "MOVE:  WASD / ARROW KEYS\nPAUSE:  P / ESC\nWEAPONS:  1 Pistol  •  3 RPG  •  4 Flamethrower  •  5 Shotgun  •  L Laser\nDestroy enemies, collect XP and choose upgrades when you level up.", 15, white, Enum.Font.Gotham)
	info.Size = UDim2.new(1, -36, 0, 130); info.Position = UDim2.fromOffset(18, 78)
	local close = button(p, "CLOSE", UDim2.new(1, -40, 0, 40), UDim2.fromOffset(20, 220), cyan)
	close.MouseButton1Click:Connect(function() overlay.Visible = false end)
end)
homeButton.MouseButton1Click:Connect(showMenu)
profileButton.MouseButton1Click:Connect(function()
	overlay.Visible = true; overlay:ClearAllChildren()
	local p = panel(overlay, UDim2.fromOffset(340, 180), UDim2.new(0.5, -170, 0.5, -90))
	local t = label(p, "👤  PLAYER PROFILE", 23, cyan); t.Size = UDim2.new(1, -20, 0, 60); t.Position = UDim2.fromOffset(10, 18)
	local name = label(p, player.DisplayName, 18, white); name.Size = UDim2.new(1, -20, 0, 40); name.Position = UDim2.fromOffset(10, 80)
	local close = button(p, "CLOSE", UDim2.new(1, -40, 0, 38), UDim2.fromOffset(20, 130), cyan)
	close.MouseButton1Click:Connect(function() overlay.Visible = false end)
end)

local function switchWeapon(key: Enum.KeyCode)
	if key == Enum.KeyCode.One then state.weapon = "Pistol"
	elseif key == Enum.KeyCode.Three then state.weapon = "RPG"
	elseif key == Enum.KeyCode.Four then state.weapon = "Flamethrower"
	elseif key == Enum.KeyCode.Five then state.weapon = "Shotgun"
	elseif key == Enum.KeyCode.L then state.weapon = "Laser" end
	weaponLabel.Text = "WEAPON " .. string.upper(state.weapon)
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.P or input.KeyCode == Enum.KeyCode.Escape then
		if state.running and not state.paused then makePause() end
		return
	end
	if input.KeyCode == Enum.KeyCode.One or input.KeyCode == Enum.KeyCode.Three or input.KeyCode == Enum.KeyCode.Four or input.KeyCode == Enum.KeyCode.Five or input.KeyCode == Enum.KeyCode.L then
		switchWeapon(input.KeyCode)
	end
	state.keys[input.KeyCode] = true
end)
UserInputService.InputEnded:Connect(function(input)
	state.keys[input.KeyCode] = false
end)

RunService.RenderStepped:Connect(function(dt)
	if not state.running or state.paused then return end
	local camera = workspace.CurrentCamera
	local viewport = camera.ViewportSize
	local move = Vector2.zero
	if state.keys[Enum.KeyCode.W] or state.keys[Enum.KeyCode.Up] then move += Vector2.new(0, -1) end
	if state.keys[Enum.KeyCode.S] or state.keys[Enum.KeyCode.Down] then move += Vector2.new(0, 1) end
	if state.keys[Enum.KeyCode.A] or state.keys[Enum.KeyCode.Left] then move += Vector2.new(-1, 0) end
	if state.keys[Enum.KeyCode.D] or state.keys[Enum.KeyCode.Right] then move += Vector2.new(1, 0) end
	if move.Magnitude > 0 then state.playerPos += move.Unit * state.speed * dt end
	state.playerPos = Vector2.new(math.clamp(state.playerPos.X, 24, viewport.X - 24), math.clamp(state.playerPos.Y, 24, viewport.Y - 24))
	playerShip.Position = UDim2.fromOffset(state.playerPos.X, state.playerPos.Y)

	local now = os.clock()
	if now - state.lastSpawn >= math.max(0.35, Config.EnemySpawnInterval - state.level * 0.025) then
		state.lastSpawn = now
		spawnEnemy()
	end
	fireWeapon(now)

	for i = #state.enemies, 1, -1 do
		local enemy = state.enemies[i]
		local direction = state.playerPos - enemy.pos
		if direction.Magnitude > 0 then enemy.pos += direction.Unit * enemy.speed * dt end
		enemy.gui.Position = UDim2.fromOffset(enemy.pos.X, enemy.pos.Y)
		if (enemy.pos - state.playerPos).Magnitude < 28 then
			enemy.gui:Destroy(); table.remove(state.enemies, i)
			if state.shield > 0 then state.shield -= 1 else state.lives -= 1 end
			updateHud()
			if state.lives <= 0 then endRun(); return end
		end
	end

	for i = #state.bullets, 1, -1 do
		local bullet = state.bullets[i]
		bullet.pos += bullet.velocity * dt
		bullet.life -= dt
		bullet.gui.Position = UDim2.fromOffset(bullet.pos.X, bullet.pos.Y)
		local hitIndex = nil
		for j, enemy in state.enemies do
			if (enemy.pos - bullet.pos).Magnitude < 22 then
				enemy.hp -= bullet.damage
				hitIndex = j
				break
			end
		end
		if hitIndex then
			local enemy = state.enemies[hitIndex]
			bullet.gui:Destroy(); table.remove(state.bullets, i)
			if enemy.hp <= 0 then
				enemy.gui:Destroy(); table.remove(state.enemies, hitIndex)
				state.kills += 1
				local orb = makeCircle(gameLayer, 14, Color3.fromRGB(0, 255, 140), "✦")
				orb.TextSize = 12
				orb.Position = UDim2.fromOffset(enemy.pos.X, enemy.pos.Y)
				table.insert(state.orbs, {pos = enemy.pos, gui = orb, value = 12})
			end
		elseif bullet.life <= 0 or bullet.pos.X < -40 or bullet.pos.X > viewport.X + 40 or bullet.pos.Y < -40 or bullet.pos.Y > viewport.Y + 40 then
			bullet.gui:Destroy(); table.remove(state.bullets, i)
		end
	end

	for i = #state.orbs, 1, -1 do
		local orb = state.orbs[i]
		if (orb.pos - state.playerPos).Magnitude < 32 then
			orb.gui:Destroy(); table.remove(state.orbs, i); addXP(orb.value)
		end
	end
	updateHud()
end)

-- Keep the Roblox avatar and 3D camera out of the 2D game presentation.
local camera = workspace.CurrentCamera
camera.CameraType = Enum.CameraType.Scriptable
camera.CFrame = CFrame.new(0, 10000, 0)
player.CharacterAdded:Connect(function(character)
	for _, item in character:GetDescendants() do
		if item:IsA("BasePart") then item.LocalTransparencyModifier = 1 end
	end
end)
if player.Character then
	for _, item in player.Character:GetDescendants() do
		if item:IsA("BasePart") then item.LocalTransparencyModifier = 1 end
	end
end
