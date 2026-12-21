--!strict
-- Server-side session validation and player setup for the 2D Roblox port.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local root = ReplicatedStorage:FindFirstChild("GalaxyDefender") or Instance.new("Folder")
root.Name = "GalaxyDefender"
root.Parent = ReplicatedStorage

local remotes = root:FindFirstChild("Remotes") or Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = root

local sessionEvent = remotes:FindFirstChild("SessionEvent") or Instance.new("RemoteEvent")
sessionEvent.Name = "SessionEvent"
sessionEvent.Parent = remotes

local function hideCharacter(character: Model)
	for _, item in character:GetDescendants() do
		if item:IsA("BasePart") then
			item.Transparency = 1
			item.CanCollide = false
		elseif item:IsA("Decal") then
			item.Transparency = 1
		end
	end
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(hideCharacter)
	if player.Character then
		hideCharacter(player.Character)
	end
end)

sessionEvent.OnServerEvent:Connect(function(player, action, payload)
	if action == "RunFinished" and typeof(payload) == "table" then
		local level = math.clamp(math.floor(tonumber(payload.level) or 1), 1, 10000)
		local kills = math.clamp(math.floor(tonumber(payload.kills) or 0), 0, 10000000)
		player:SetAttribute("GalaxyDefenderBestLevel", math.max(player:GetAttribute("GalaxyDefenderBestLevel") or 1, level))
		player:SetAttribute("GalaxyDefenderTotalKills", (player:GetAttribute("GalaxyDefenderTotalKills") or 0) + kills)
	end
end)
