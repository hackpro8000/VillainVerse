--!nocheck
local CommonResources = game.ReplicatedStorage.CommonResources
local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils
local Common = game.ReplicatedStorage.Common
local Client = game.ReplicatedStorage.Client
local LocalPlayer = game.Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local MarketplaceService = game:GetService("MarketplaceService")

local MarketplaceProductConfiguration = require(Common.Configuration.MarketplaceConfiguration.MarketplaceProductConfiguration)
local CharacterManager = require(Client.Character.CharacterManager)
local ReplicaComponent = require(CommonUtils.ReplicaComponent)
local Signal = require(CommonPackages.Signal)
local Trove = require(CommonPackages.Trove)

local DonationBoard = ReplicaComponent {
	Tag = script.Name,
}

function DonationBoard:Construct()
	self.gui = CommonResources.UIPrefabs.SurfaceUIs.DonationBoard:Clone()
	self.gui.Parent = PlayerGui
	self.gui.Adornee = self.instance:WaitForChild("SurfaceAdornee")
	
	for _, button in self.gui.Root.Buttons:GetChildren() do
		if not button:IsA("GuiButton") then
			continue
		end
		
		button.MouseButton1Down:Connect(function()
			local product = MarketplaceProductConfiguration[button.Name]
			
			MarketplaceService:PromptProductPurchase(LocalPlayer, product.ProductId)
		end)
	end
end

return DonationBoard:Init()