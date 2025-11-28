--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")

local UILib = require(ReplicatedStorage.TLib.UILib)
local MarketplaceProductConfiguration = require(ReplicatedStorage.Common.Configuration.MarketplaceConfiguration.MarketplaceProductConfiguration)
local MarketplacePackageConfiguration = require(ReplicatedStorage.Common.Configuration.MarketplaceConfiguration.MarketplacePackageConfiguration)
local MarketplaceGamepassConfiguration = require(ReplicatedStorage.Common.Configuration.MarketplaceConfiguration.MarketplaceGamepassConfiguration)
local HUDUIViewer = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIViewer)
local HUDUIHelper = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIHelper)
local HUDUIDataContainer = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIDataContainer)
local ButtonAnimated1 = require(ReplicatedStorage.Client.UI.UIComponents.ButtonAnimated1)

local LocalPlayer = Players.LocalPlayer

local ShopMenuViewer = UILib.Viewer()
ShopMenuViewer:Hydrate(
	HUDUIViewer:FromRef("Center/ShopMenu")
)

local function InitMenu()
	ButtonAnimated1(ShopMenuViewer.InteractionContext:GetButton("Close")):ListenLMB(function(isDown)
		if isDown then
			return
		end

		HUDUIDataContainer:DoAction("SetCurrentMenu", "None")
	end)

	for _, imageButton in ShopMenuViewer:FromRef("CashProductContainer"):GetChildren() do
		if not imageButton:IsA("ImageButton") then
			continue
		end

		local productConf = MarketplaceProductConfiguration[imageButton.Name]
		local button = ButtonAnimated1(UILib.ButtonBasic(imageButton))

		button:ListenLMB(function(isDown)
			if isDown then
				return
			end

			MarketplaceService:PromptProductPurchase(LocalPlayer, productConf.ProductId)
		end)
	end

	for _, imageButton in ShopMenuViewer:FromRef("PackageContainer"):GetChildren() do
		if not imageButton:IsA("ImageButton") then
			continue
		end

		local packConf = MarketplacePackageConfiguration[imageButton.Name]
		local gamepassConf = MarketplaceGamepassConfiguration[packConf.Gamepass]
		local isOwned = MarketplaceService:UserOwnsGamePassAsync(LocalPlayer.UserId, gamepassConf.GamepassId)
		local button = ButtonAnimated1(UILib.ButtonBasic(imageButton))

		if isOwned then
			imageButton.Upper.Price.Text = "Owned"
		end

		button:ListenLMB(function(isDown)
			if isDown then
				return
			end

			MarketplaceService:PromptGamePassPurchase(LocalPlayer, gamepassConf.GamepassId)
		end)
	end
end

local function OnMenuOpen()
	ShopMenuViewer:SetVisible(true)	
end

local function OnMenuClose()
	ShopMenuViewer:SetVisible(false)
end

task.defer(InitMenu)
return HUDUIHelper.defineMenu()
.setName("ShopMenu")
.setOpenHandler(OnMenuOpen)
.setCloseHandler(OnMenuClose)
