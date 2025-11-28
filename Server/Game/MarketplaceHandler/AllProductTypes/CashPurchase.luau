local Server = game.ServerScriptService.Server

local UserProfileManager = require(Server.User.UserProfileManager)

local BaseProduct = require("./BaseProduct")
local CashPurchase = BaseProduct()

function CashPurchase:OnPurchase(player, productName, productConf)
	local profile, profileReplica = UserProfileManager.fetch(player):timeout(5):expect()
	
	if profileReplica then
		profileReplica:Write("IncrementMoney", productConf.Meta.Amount)

		return true
	else
		return false, `{player.Name}'s profile was not found!`
	end
end

return CashPurchase
