--!strict
-- Galaxy Defender configuration translated from the ac265ee source bundle.
local Config = {}

Config.Title = "GALAXY DEFENDER"
Config.StartingLives = 3
Config.StartingLevel = 1
Config.StartingXP = 0
Config.XPToNextLevel = 100
Config.PlayerSpeed = 330
Config.PlayerRadius = 16
Config.PlayerDamage = 10
Config.FireInterval = 0.34
Config.EnemySpawnInterval = 1.35
Config.EnemyBaseHP = 25
Config.EnemySpeed = 75
Config.OrbRadius = 7
Config.BackgroundImage = "rbxassetid://128158698219842"

Config.Difficulties = {
	easy = { label = "EASY", enemyHP = 0.5, xp = 1.5, extraLives = 2, color = Color3.fromRGB(0, 255, 136) },
	normal = { label = "NORMAL", enemyHP = 1, xp = 1, extraLives = 0, color = Color3.fromRGB(76, 201, 240) },
	hard = { label = "HARD", enemyHP = 1.5, xp = 0.75, extraLives = 0, color = Color3.fromRGB(255, 152, 0) },
	super = { label = "SUPER", enemyHP = 2, xp = 0.5, extraLives = -1, color = Color3.fromRGB(255, 23, 68) },
	impossible = { label = "IMPOSSIBLE", enemyHP = 3, xp = 0.25, extraLives = -2, color = Color3.fromRGB(156, 39, 176) },
}

Config.Weapons = {
	Pistol = { damage = 10, cooldown = 0.34, speed = 760, radius = 5, color = Color3.fromRGB(76, 201, 240) },
	RPG = { damage = 90, cooldown = 3, speed = 430, radius = 10, color = Color3.fromRGB(255, 120, 40), splash = 100 },
	Shotgun = { damage = 8, cooldown = 1, speed = 650, radius = 4, pellets = 6, spread = 0.22, color = Color3.fromRGB(255, 220, 120) },
	Flamethrower = { damage = 4, cooldown = 0.08, speed = 260, radius = 8, color = Color3.fromRGB(255, 90, 30) },
	Laser = { damage = 18, cooldown = 0.16, speed = 1000, radius = 3, color = Color3.fromRGB(0, 255, 255) },
}

Config.Upgrades = {
	{ id = "damage", name = "DAMAGE BOOST", description = "Increase weapon damage by 25%.", icon = "✦", rarity = "common" },
	{ id = "fireRate", name = "RAPID FIRE", description = "Shoot 15% faster.", icon = "⚡", rarity = "rare" },
	{ id = "speed", name = "ENGINE BOOST", description = "Move 12% faster.", icon = "➤", rarity = "common" },
	{ id = "maxHealth", name = "HULL REINFORCEMENT", description = "Gain 1 maximum life and heal 1.", icon = "♥", rarity = "epic" },
	{ id = "xp", name = "XP MAGNET", description = "Gain 20% more XP.", icon = "✧", rarity = "rare" },
	{ id = "multishot", name = "DOUBLE SHOT", description = "Fire one additional projectile.", icon = "✹", rarity = "epic" },
	{ id = "luck", name = "LUCK", description = "Improve the quality of future upgrade cards.", icon = "♣", rarity = "legendary" },
	{ id = "shield", name = "ENERGY SHIELD", description = "Block the next hit.", icon = "⬡", rarity = "legendary" },
}

return Config
