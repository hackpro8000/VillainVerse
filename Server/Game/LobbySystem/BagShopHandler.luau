--?module-ancestors {game.ServerScriptService.Server, game.ReplicatedStorage.Common, game.ReplicatedStorage.Packages}

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UserProfileManager = require(ServerScriptService.Server.User.UserProfileManager)
local PlayerToolDistributionHandler = require(ServerScriptService.Server.Game.PlayerToolDistributionHandler)
local PhysicalUpgradeMap = require(ReplicatedStorage.Common.Configuration.PowerUpgradesConfiguration.PhysicalUpgradeMap)
local Comm = require(ReplicatedStorage.Packages.Comm)
local BagShopConfiguration = require(ReplicatedStorage.Common.Configuration.ShopConfiguration.BagShopConfiguration)

local BagShopHandlerComm = Comm.ServerComm.new(ReplicatedStorage.Common.Commspace, "BagShopHandler")
local BagShopHandler = {}

BagShopHandlerComm:BindFunction("Equip", function(player, itemId)
	local profile, profileReplica = UserProfileManager.fetch(player):expect()

	if itemId then
		local item = BagShopConfiguration[itemId]

		if not item then
			return false
		end

		if not profile.Data.owned_backpacks[item.Name] then
			return false, "NotOwned"
		end

		profileReplica:Write("EquipBackpack", item.Name)
		PlayerToolDistributionHandler.distributeTools(player)

		return true
	end

	return false
end)

BagShopHandlerComm:BindFunction("Purchase", function(player, itemId)
	local profile, profileReplica = UserProfileManager.fetch(player):expect()

	if itemId then
		local item = BagShopConfiguration[itemId]

		if not item then
			return false
		end

		if profile.Data.money < item.Cost then
			return false, "LowMoney"
		end

		if profile.Data.rebirths < item.RebirthRequirement then
			return false, "LowRebirths"
		end

		if profile.Data.level < item.LevelRequirement then
			return false, "LowLevel"
		end

		if profile.Data.owned_gadgets[item.Name] then
			return false, "Owned"
		end

		profileReplica:Write("IncrementMoney", -item.Cost)
		profileReplica:SetValue({"owned_backpacks", item.Name or ""}, true)

		return true
	end

	return false
end)

return BagShopHandler
