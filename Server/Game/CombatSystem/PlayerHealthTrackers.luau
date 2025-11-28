--?module-ancestors {game.ServerScriptService.Server, game.ReplicatedStorage.Common, game.ReplicatedStorage.Packages}

local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")

local PlayerHealthTrackers = {}

local LobbyHelper = require(ServerScriptService.Server.Game.LobbySystem.LobbyHelper)
local DamageHandler = require(ServerScriptService.Server.Game.DamageHandler)

function PlayerHealthTrackers.get(player : Player)
	if player.Character then
		return
	end
	
	return DamageHandler.getHealthTracker(player.Character)
end

local function onPlayerAdded(player)
	local function onCharacterAdded(character)
		local humanoid = character:WaitForChild("Humanoid")
		local healthTracker = DamageHandler.addHealthTracker(character, humanoid.MaxHealth)
		
		humanoid.HealthChanged:Connect(function()
			healthTracker:_pushUpdate(humanoid.Health)
		end)
		
		function healthTracker:WhenDamaged(damage, attackingPlayer, metadata)
			LobbyHelper.stopTeleport(player)
			
			humanoid:TakeDamage(damage)
		end
		
		function healthTracker:WhenKilled(attackingPlayer)
			
		end
	end
	
	onCharacterAdded(player.Character or player.CharacterAdded:Wait())
	player.CharacterAdded:Connect(onCharacterAdded)
end

local function onPlayerRemoving(player)
	
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

return PlayerHealthTrackers
