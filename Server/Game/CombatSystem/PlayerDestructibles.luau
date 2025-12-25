--?module-ancestors {game.ServerScriptService.Server, game.ReplicatedStorage.Common, game.ReplicatedStorage.Packages}

local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerDestructibles = {}

local Startup = require(ReplicatedStorage.Common.Startup)
local StreamingLib = require(ReplicatedStorage.TLib.StreamingLib)
local LobbyHelper = require(ServerScriptService.Server.Game.LobbySystem.LobbyHelper)
local DamageHandler = require(ServerScriptService.Server.Game.DamageHandler)
local DestructibleFactory = require(ServerScriptService.Server.Game.DestructionSystem.DestructibleFactory)
local DestructionEvents = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructionEvents)

-- Store destructible to player mappings
local destructibleToPlayer = {}

local function onPlayerAdded(player)
	local function onCharacterAdded(character)
		local humanoid = character:WaitForChild("Humanoid")
		
		-- Check if player already has a destructible (respawning)
		local existingDestructibleID = destructibleToPlayer[player]
		local destructibleID
		
		if existingDestructibleID then
			-- Destroy old destructible and create new one for respawn
			DestructibleFactory.destroyDestructible(existingDestructibleID)
			
			-- Create new destructible for the player
			destructibleID = DestructibleFactory.createDestructible({
				InstanceStreamableID = StreamingLib.getID(character),
				CurrentHealth = humanoid.Health,
				MaximumHealth = humanoid.MaxHealth,
				CashReward = 0,
			})
		else
			-- Create new destructible for the player
			destructibleID = DestructibleFactory.createDestructible({
				InstanceStreamableID = StreamingLib.getID(character),
				CurrentHealth = humanoid.Health,
				MaximumHealth = humanoid.MaxHealth,
				CashReward = 0,
			})
		end
		
		-- Store the mapping from destructible to player
		destructibleToPlayer[player] = destructibleID
	end
	
	onCharacterAdded(player.Character or player.CharacterAdded:Wait())
	player.CharacterAdded:Connect(onCharacterAdded)
end

local function onPlayerRemoving(player)
	-- Clean up player destructible
	local destructibleID = destructibleToPlayer[player]
	if destructibleID then
		-- Remove destructible
		DestructibleFactory.destroyDestructible(destructibleID)
		destructibleToPlayer[player] = nil
	end
end

-- Global connection to handle destructible damage events
-- This listens to ALL destructible damage events and updates the corresponding character
-- Health sync is ONE-WAY: destructible -> character only
DestructionEvents.DestructibleDamaged:Connect(function(destructibleID, damage, metadata)
	-- Find which player owns this destructible
	for player, mappedDestructibleID in pairs(destructibleToPlayer) do
		if mappedDestructibleID == destructibleID then
			local character = player.Character
			if character then
				local humanoid = character:FindFirstChild("Humanoid")
				if humanoid then
					-- Apply damage to character (one-way sync: destructible -> character)
					humanoid.Health = math.max(0, humanoid.Health - damage)
				end
			end
		end
	end
end)

Startup.RegStart(function()
	for _, player : Player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
	
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
end)

return PlayerDestructibles
