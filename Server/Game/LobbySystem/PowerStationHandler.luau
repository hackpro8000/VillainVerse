--?module-ancestors {game.ServerScriptService.Server, game.ReplicatedStorage.Common, game.ReplicatedStorage.Packages}

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UserProfileManager = require(ServerScriptService.Server.User.UserProfileManager)
local PhysicalUpgradeMap = require(ReplicatedStorage.Common.Configuration.PowerUpgradesConfiguration.PhysicalUpgradeMap)
local PlayerProfileDataTypes = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataTypes)
local PlayerProfileHelper = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileHelper)
local PlayerProfileAbilityLevels = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileStateContainers.PlayerProfileAbilityLevels)
local Comm = require(ReplicatedStorage.Packages.Comm)

local PowerStationHandlerComm = Comm.ServerComm.new(ReplicatedStorage.Common.Commspace, "PowerStationHandler")
local PowerStationHandler = {}

PowerStationHandlerComm:BindFunction("UpgradeAsync", function(player, statName)
	assert(PhysicalUpgradeMap[statName], `{statName} is invalid!`)
	
	local profile : PlayerProfileDataTypes.PlayerProfile = assert(PlayerProfileHelper.getPlayerProfile(player), `Profile {player.UserId} not found!`)
	local cost : number = PhysicalUpgradeMap:ComputeMoneyRequired(statName, profile.level, profile.rebirths)

	if profile.money >= cost then
		PlayerProfileAbilityLevels:GetServer().purchaseLevel(`{player.UserId}`, statName, cost)
	end
end)

return PowerStationHandler
