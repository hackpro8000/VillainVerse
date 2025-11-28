--?module-ancestors {game.ServerScriptService.Server, game.ReplicatedStorage.Common, game.ReplicatedStorage.Packages}

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WeaponShopConfiguration = require(ReplicatedStorage.Common.Configuration.ShopConfiguration.WeaponShopConfiguration)
local UserProfileManager = require(ServerScriptService.Server.User.UserProfileManager)
local PlayerToolDistributionHandler = require(ServerScriptService.Server.Game.PlayerToolDistributionHandler)
local PlayerProfile = require(ServerScriptService.Server.PlayerProfileSystem.PlayerProfile)
local PhysicalUpgradeMap = require(ReplicatedStorage.Common.Configuration.PowerUpgradesConfiguration.PhysicalUpgradeMap)
local PlayerProfileHelper = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileHelper)
local Comm = require(ReplicatedStorage.Packages.Comm)

local WeaponShopHandlerComm = Comm.ServerComm.new(ReplicatedStorage.Common.Commspace, "WeaponShopHandler")
local WeaponShopHandler = {}

WeaponShopHandlerComm:BindFunction("Equip", function(player, itemId)
	local profile, profileReplica = UserProfileManager.fetch(player):expect()

	if itemId then
		local item = WeaponShopConfiguration[itemId]

		if not item then
			return false
		end

		if not profile.Data.owned_weapons[item.Name] then
			return false, "NotOwned"
		end

		profileReplica:SetValue({"equipped_weapons", item.Name}, not profile.Data.equipped_weapons[item.Name])
		PlayerToolDistributionHandler.distributeTools(player)

		return true
	end

	return false
end)

WeaponShopHandlerComm:BindFunction("Purchase", function(player, itemId)
	local profile = PlayerProfileHelper.getPlayerProfile(player)
	
	if profile == nil then
		return false, "NilProfile"
	end

	if itemId then
		local item = WeaponShopConfiguration[itemId]
		
		if item == nil then
			return
		end
		
		if profile.money < item.Cost then
			return
		end
		
		if profile.rebirths < item.RebirthRequirement then
			return
		end
		
		if profile.level < item.LevelRequirement then
			return
		end
		
		if profile.owned_weapons[item.Name] then
			return
		end

		PlayerProfile:Dispatch("PurchaseWeapon", tostring(player.UserId), item.Name, item.Cost)

		return true, "SuccessfulPurchase"
	end

	return false, "Unknown"
end)

return WeaponShopHandler
