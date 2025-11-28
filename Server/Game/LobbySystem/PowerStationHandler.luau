--?module-ancestors {game.ServerScriptService.Server, game.ReplicatedStorage.Common, game.ReplicatedStorage.Packages}

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UserProfileManager = require(ServerScriptService.Server.User.UserProfileManager)
local PhysicalUpgradeMap = require(ReplicatedStorage.Common.Configuration.PowerUpgradesConfiguration.PhysicalUpgradeMap)
local Comm = require(ReplicatedStorage.Packages.Comm)

local PowerStationHandlerComm = Comm.ServerComm.new(ReplicatedStorage.Common.Commspace, "PowerStationHandler")
local PowerStationHandler = {}

PowerStationHandlerComm:BindFunction("UpgradeAsync", function(player, statName)
	local profile, profileReplica = UserProfileManager.fetch(player):expect()
	
	local upgradeMap = PhysicalUpgradeMap
	
	if profileReplica then
		local requirement = upgradeMap:ComputeMoneyRequired(statName, profile.Data.ability_levels[statName], profile.Data.rebirths)
		
		if profile.Data.money >= requirement and profile.Data.ability_levels[statName] < upgradeMap[statName].ceiling then
			profileReplica:Write("IncrementMoney", -requirement)
			profileReplica:Write("AddAbilityLevel", statName, 1)
		end
	end
end)

return PowerStationHandler
