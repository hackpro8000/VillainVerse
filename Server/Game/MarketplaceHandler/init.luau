type ReceiptInfo = {
	PurchaseId : number,
	PlayerId : number,
	ProductId : number,
	PlaceIdWherePurchased : number,
	CurrencySpent : number,
	CurrencyType : Enum.CurrencyType,
	ProductPurchaseChannel : Enum.ProductPurchaseChannel
}

local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages
local MarketplaceConfiguration = Common.Configuration.MarketplaceConfiguration
local Server = game.ServerScriptService.Server

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local Loader = require(CommonPackages.Loader)
local MarketplaceProductConfiguration = require(MarketplaceConfiguration.MarketplaceProductConfiguration)
local MarketplacePackageConfiguration = require(MarketplaceConfiguration.MarketplacePackageConfiguration)
local MarketplaceGamepassConfiguration = require(MarketplaceConfiguration.MarketplaceGamepassConfiguration)
local UserProfileManager = require(Server.User.UserProfileManager)

local AllProductTypes = Loader.LoadChildren(script.AllProductTypes, function(module)
	return module.Name ~= "BaseProduct"
end)

local MarketplaceHandler = {}

function MarketplaceService.ProcessReceipt(receiptInfo : ReceiptInfo)
	local productName, productConf = MarketplaceProductConfiguration:GetProductFromId(receiptInfo.ProductId)
	local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
	
	if player and productName and productConf then
		local productType = productConf.ProductType
		
		local approved, err = pcall(function()
			return AllProductTypes[productType]:OnPurchase(player, productName, productConf)
		end)
		
		if approved then
			return Enum.ProductPurchaseDecision.PurchaseGranted
		else
			local err = err or "Unknown error."
			
			warn(debug.traceback(`Purchase of {productName}({productType}) was not approved! \n error message: {err}`, 4))
		end
	end
	
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

local function onPlayerAdded(player)
	
end

local function onPlayerRemoving(player)
	
end

for _, player in Players:GetPlayers() do task.defer(onPlayerAdded, player) end
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

return MarketplaceHandler
