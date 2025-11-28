--!nocheck
--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Common = game.ReplicatedStorage.Common
local CommonUtils = game.ReplicatedStorage.CommonUtils
local CommonResources = game.ReplicatedStorage.CommonResources
local CommonPackages = game.ReplicatedStorage.Packages
local Client = game.ReplicatedStorage.Client
local LocalPlayer = game.Players.LocalPlayer


local WorldTick = require(Client.World.WorldTick)
local UserProfileManager = require(Client.User.UserProfileManager)
local Trove = require(ReplicatedStorage.Packages.Trove)
local PlayerUI = require(Client.PlayerUI.PlayerUI)
local PlayerProgressionConfiguration = require(Common.Configuration.PlayerProgressionConfiguration)
local PhysicalUpgradeMap = require(Common.Configuration.PowerUpgradesConfiguration.PhysicalUpgradeMap)
local HUD = require(Client.PlayerUI.Viewers.HUD)
local GadgetShopConfiguration = require(Common.Configuration.ShopConfiguration.GadgetShopConfiguration)
local CharacterManager = require(Client.Character.CharacterManager)
local CameraManager = require(ReplicatedStorage.Client.PlayerCamera.CameraManager)
local AllRanks = require(Common.Configuration.RankConfiguration.AllRanks)


local GadgetShop = PlayerUI()
GadgetShop.setName(script.Name)
GadgetShop.setScreenPrefabName("GadgetShop")
GadgetShop.visibleStats = {}


local currentItemIdsInCategory = {}
local currentItemIndex = 1
local currentItemShowcase3D = nil
local currentShowcaseCleanup = nil
local currentViewCleanup = nil


local function getRankDisplayName(rebirth)
	local rank = AllRanks[tostring(rebirth)]
	
	return rank and rank.DisplayName or `Rebirth {rebirth}`
end


local function addCommas(number)
	local result = tostring(number)
		:reverse()
		:gsub("(%d%d%d)", "%1,")
		:reverse()
		:gsub("^,", "")

	return result
end


local function isItemEquipped(itemId)
	local profile = UserProfileManager.fetch(LocalPlayer):expect()
	local data = profile.Data

	if itemId then
		local item = GadgetShopConfiguration[itemId]

		if item then
			return data.equipped_gadgets[item.Name] or false
		end
	end	

	return false
end


local function isItemOwned(itemId)
	local profile = UserProfileManager.fetch(LocalPlayer):expect()
	local data = profile.Data
	
	if itemId then
		local item = GadgetShopConfiguration[itemId]
		
		if item then
			return data.owned_gadgets[item.Name] or false
		end
	end	
	
	return false
end


local function getItemIdsInCategory(categoryName)
	local itemIds = {}
	
	for itemId, item in GadgetShopConfiguration do
		if item.Category == categoryName then
			table.insert(itemIds, itemId)
		end
	end
	
	return itemIds
end


function GadgetShopCamera(gadgetShop)
	local mod = CameraManager.addModifier {
		id = "GadgetShopCamera",
		priority = 2,
	}
	
	local cameraVelX = 2
	local cameraVelY = 10
	local oldDifference = Vector2.zero
	
	function mod.OnUpdate(_, dt)
		CharacterManager.fetchCharacter(LocalPlayer):andThen(function(character)
			mod:PushChanges {
				CameraType = Enum.CameraType.Scriptable,
				CFrame = CFrame.new(gadgetShop.CameraSpot.Position, gadgetShop.ItemSpot.Position),
			}
		end)
	end
	
	return function()
		CameraManager.removeModifier("GadgetShopCamera")
	end
end

local function showcaseItem(gadgetShop, gadgetShopItemID)
	UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
		local item = GadgetShopConfiguration[gadgetShopItemID]
		local data = profile.Data

		if item then
			--// Ensure proper cleanup
			if currentShowcaseCleanup then
				currentShowcaseCleanup:Destroy()
			end

			currentShowcaseCleanup = Trove.new()

			--// 2D Preview
			local currency = item.CostsRobux and "R$" or "$"

			GadgetShop.root.ItemName.Text = item.DisplayName

			if isItemOwned(gadgetShopItemID) then
				GadgetShop.root.ItemRequirements.Visible = false
				GadgetShop.root.BuyButton.Background.LockedGradient.Enabled = false
				GadgetShop.root.BuyButton.Background.UnlockedGradient.Enabled = true
				
				if isItemEquipped(gadgetShopItemID) then
					GadgetShop.root.BuyButton.Background.Price.Text = "EQUIPPED"
				else
					GadgetShop.root.BuyButton.Background.Price.Text = "EQUIP"
				end
			else
				if data.rebirths < item.RebirthRequirement then
					GadgetShop.root.ItemRequirements.Text = `{getRankDisplayName(item.RebirthRequirement)} rank required.`
					GadgetShop.root.ItemRequirements.Visible = true

					GadgetShop.root.BuyButton.Locked.Visible = true
					GadgetShop.root.BuyButton.Unlocked.Visible = false
					GadgetShop.root.BuyButton.Background.LockedGradient.Enabled = true
					GadgetShop.root.BuyButton.Background.UnlockedGradient.Enabled = false
					GadgetShop.root.BuyButton.Background.Price.Text = `Locked`
				else
					GadgetShop.root.ItemRequirements.Visible = false

					GadgetShop.root.BuyButton.Locked.Visible = false
					GadgetShop.root.BuyButton.Unlocked.Visible = true
					GadgetShop.root.BuyButton.Background.LockedGradient.Enabled = false
					GadgetShop.root.BuyButton.Background.UnlockedGradient.Enabled = true
					GadgetShop.root.BuyButton.Background.Price.Text = `{currency}{addCommas(item.Cost)}`
				end
			end

			for order, detail in item.Details do
				local label = currentShowcaseCleanup:Add(GadgetShop.root.ItemStats.LabelTemplate:Clone())
				label.Text = detail
				label.LayoutOrder = order
				label.Visible = true
				label.Parent = GadgetShop.root.ItemStats
			end

			--// 3D Preview
			local item3D = currentShowcaseCleanup:Add(item.DisplayModel:Clone())

			for _, basePart : BasePart in item3D:GetDescendants() do
				if basePart:IsA("BasePart") then
					basePart.Anchored = true
					basePart.CanCollide = false
				end
			end

			item3D:PivotTo(gadgetShop.ItemSpot:GetPivot())
			item3D.Parent = gadgetShop
		end
	end)
end

local function showcaseFirstItemInCategory(gadgetShop, categoryName)
	local itemIds = getItemIdsInCategory(categoryName)
	
	if itemIds[1] then
		showcaseItem(gadgetShop, itemIds[1])
	end
end

local function setCategory(gadgetShop, categoryName)
	currentItemIdsInCategory = getItemIdsInCategory(categoryName)
	currentItemIndex = 1
	showcaseItem(gadgetShop, currentItemIdsInCategory[currentItemIndex])
end

function GadgetShop:SetVisible(visible)
	self.root.Visible = visible
end

function GadgetShop:IsVisible()
	return self.root.Visible
end

function GadgetShop:Hide()
	self:SetVisible(false)
end

function GadgetShop:ViewGadgetShop(gadgetShop)
	self:Unview()	
	HUD:SetVisible(false)
	
	setCategory(gadgetShop, "None")
	
	local cameraCleanupFunction = GadgetShopCamera(gadgetShop)
	currentViewCleanup = Trove.new()
	currentViewCleanup:Add(cameraCleanupFunction)
	currentViewCleanup:Add(function()
		CharacterManager.showCharacter(LocalPlayer)
	end)
	
	UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
		profile:ListenToRaw(function()
			showcaseItem(gadgetShop, currentItemIdsInCategory[currentItemIndex])
		end)
	end)
	
	currentViewCleanup:Connect(self.root.LeftArrow.MouseButton1Down, function()
		if currentItemIndex > 1 then
			currentItemIndex -= 1
		else
			currentItemIndex = #currentItemIdsInCategory
		end
		showcaseItem(gadgetShop, currentItemIdsInCategory[currentItemIndex])
	end)
	
	currentViewCleanup:Connect(self.root.RightArrow.MouseButton1Down, function()
		if currentItemIndex < #currentItemIdsInCategory then
			currentItemIndex += 1
		else
			currentItemIndex = 1
		end
		showcaseItem(gadgetShop, currentItemIdsInCategory[currentItemIndex])
	end)
	
	currentViewCleanup:Connect(self.root.BuyButton.MouseButton1Down, function()
		local GadgetShopHandler = require(Client.Game.GadgetShopHandler)

		local itemId = currentItemIdsInCategory[currentItemIndex]

		if isItemOwned(itemId) then
			GadgetShopHandler:Equip(itemId):andThen(print)
		else
			GadgetShopHandler:Purchase(itemId):andThen(print)
		end
	end)
	
	CharacterManager.hideCharacter(LocalPlayer)
	self:SetVisible(true)
end

function GadgetShop:Unview()
	if currentViewCleanup then
		currentViewCleanup:Clean()
		currentViewCleanup = nil
	end
	
	if currentShowcaseCleanup then
		currentShowcaseCleanup:Destroy()
	end

	HUD:SetVisible(true)
	self:SetVisible(false)
end

function GadgetShop:UIAwake()
	self.root = self.screenGui.Root
	self.root.Visible = false
	
	self.root.Back.MouseButton1Down:Connect(function()
		self:Unview()
	end)
end


return GadgetShop
