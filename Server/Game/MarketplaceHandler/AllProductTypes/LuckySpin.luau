local Server = game.ServerScriptService.Server

local MarketplaceService = game:GetService("MarketplaceService")

local UserProfileManager = require(Server.User.UserProfileManager)
local BaseProduct = require("./BaseProduct")
local LuckySpin = BaseProduct()

function LuckySpin:OnPurchase(player, productName, productConf)
	local profile, profileReplica = UserProfileManager.fetch(player):timeout(5):expect()

	if profileReplica then
		profileReplica:Write("IncrementLuckySpins",  productConf.Meta.Amount)

		return true
	else
		return false, `{player.Name}'s profile was not found!`
	end
end

return LuckySpin
