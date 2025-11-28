local Server = game.ServerScriptService.Server

local MarketplaceService = game:GetService("MarketplaceService")

local DonorDataHandler = require("../../DonorDataHandler")
local BaseProduct = require("./BaseProduct")
local Donation = BaseProduct()

function Donation:OnPurchase(player, productName, productConf)
	local productInfo = MarketplaceService:GetProductInfo(productConf.ProductId, Enum.InfoType.Product)
	
	return DonorDataHandler.incrementFor(player, productInfo.PriceInRobux)
end

return Donation
