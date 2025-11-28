--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Common = game.ReplicatedStorage.Common
local CommonUtils = game.ReplicatedStorage.CommonUtils
local CommonResources = game.ReplicatedStorage.CommonResources
local CommonPackages = game.ReplicatedStorage.Packages
local Client = game.ReplicatedStorage.Client
local LocalPlayer = game.Players.LocalPlayer


local WorldTick = require(Client.World.WorldTick)
local BagShopConfiguration = require(Common.Configuration.ShopConfiguration.BagShopConfiguration)
local UserProfileManager = require(Client.User.UserProfileManager)
local Trove = require(ReplicatedStorage.Packages.Trove)
local PlayerUI = require(Client.PlayerUI.PlayerUI)
local PlayerProgressionConfiguration = require(Common.Configuration.PlayerProgressionConfiguration)
local PhysicalUpgradeMap = require(Common.Configuration.PowerUpgradesConfiguration.PhysicalUpgradeMap)
local HUD = require(Client.PlayerUI.Viewers.HUD)
local CharacterManager = require(Client.Character.CharacterManager)
local CameraManager = require(ReplicatedStorage.Client.PlayerCamera.CameraManager)


local BagShop = PlayerUI()
BagShop.setName(script.Name)
BagShop.setScreenPrefabName("BagShop")
BagShop.visibleStats = {}


local currentItemIdsInCategory = {}
local currentItemIndex = 1
local currentItemShowcase3D = nil
local currentShowcaseCleanup = nil
local currentViewCleanup = nil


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
		local item = BagShopConfiguration[itemId]

		if item then
			return data.equipped_backpack == item.Name
		end
	end	

	return false
end


local function isItemOwned(itemId)
	local profile = UserProfileManager.fetch(LocalPlayer):expect()
	local data = profile.Data

	if itemId then
		local item = BagShopConfiguration[itemId]

		if item then
			return data.owned_backpacks[item.Name] or false
		end
	end	

	return false
end


local function getItemIdsInCategory(categoryName)
	local itemIds = {}
	
	for itemId, item in BagShopConfiguration do
		if item.Category == categoryName then
			table.insert(itemIds, itemId)
		end
	end
	
	return itemIds
end


function BagShopCamera(bagShop)
	local mod = CameraManager.addModifier {
		id = "BagShopCamera",
		priority = 2,
	}
	
	local cameraVelX = 2
	local cameraVelY = 10
	local oldDifference = Vector2.zero
	
	function mod.OnUpdate(_, dt)
		CharacterManager.fetchCharacter(LocalPlayer):andThen(function(character)
			mod:PushChanges {
				CameraType = Enum.CameraType.Scriptable,
				CFrame = CFrame.new(bagShop.CameraSpot.Position, bagShop.ItemSpot.Position),
			}
		end)
	end
	
	return function()
		CameraManager.removeModifier("BagShopCamera")
	end
end

local function showcaseItem(bagShop, bagShopItemID)
	local item = BagShopConfiguration[bagShopItemID]
	
	UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
		local data = profile.Data

		if item then
			--// Ensure proper cleanup
			if currentShowcaseCleanup then
				currentShowcaseCleanup:Destroy()
			end

			currentShowcaseCleanup = Trove.new()

			--// 2D Preview
			local currency = item.CostsRobux and "R$" or "$"

			BagShop.root.ItemInfo.ItemName.Text = `{item.DisplayName}: \n {item.Conf.Capacity}`
			BagShop.root.ItemInfo.ItemDescription.Text = item.Description
			
			if isItemOwned(bagShopItemID) then
				BagShop.root.ItemRequirements.Visible = false
				BagShop.root.BuyButton.Background.LockedGradient.Enabled = false
				BagShop.root.BuyButton.Background.UnlockedGradient.Enabled = true

				if isItemEquipped(bagShopItemID) then
					BagShop.root.BuyButton.Background.Price.Text = "EQUIPPED"
				else
					BagShop.root.BuyButton.Background.Price.Text = "EQUIP"
				end
			else
				if data.level < item.LevelRequirement then
					BagShop.root.ItemRequirements.Text = `Lvl. {item.LevelRequirement} Required`
					BagShop.root.ItemRequirements.Visible = true

					BagShop.root.BuyButton.Background.LockedGradient.Enabled = true
					BagShop.root.BuyButton.Background.UnlockedGradient.Enabled = false
					BagShop.root.BuyButton.Background.Price.Text = `Locked`
				else
					BagShop.root.ItemRequirements.Visible = false

					BagShop.root.BuyButton.Background.LockedGradient.Enabled = false
					BagShop.root.BuyButton.Background.UnlockedGradient.Enabled = true
					BagShop.root.BuyButton.Background.Price.Text = `{currency}{addCommas(item.Cost)}`
				end
			end

			--// 3D Preview
			local item3D = currentShowcaseCleanup:Add(item.DisplayModel:Clone())

			for _, basePart : BasePart in item3D:GetDescendants() do
				if basePart:IsA("BasePart") then
					basePart.Anchored = true
					basePart.CanCollide = false
				end
			end

			item3D:PivotTo(bagShop.ItemSpot:GetPivot())
			item3D.Parent = bagShop
		end
	end)
end

local function showcaseFirstItemInCategory(bagShop, categoryName)
	local itemIds = getItemIdsInCategory(categoryName)
	
	if itemIds[1] then
		showcaseItem(bagShop, itemIds[1])
	end
end

local function setCategory(bagShop, categoryName)
	currentItemIdsInCategory = getItemIdsInCategory(categoryName)
	currentItemIndex = 1
	showcaseItem(bagShop, currentItemIdsInCategory[currentItemIndex])
end

function BagShop:SetVisible(visible)
	self.root.Visible = visible
end

function BagShop:IsVisible()
	return self.root.Visible
end

function BagShop:Hide()
	self:SetVisible(false)
end

function BagShop:ViewBagShop(bagShop)
	self:Unview()	
	HUD:SetVisible(false)
	
	setCategory(bagShop, "None")
	
	local cameraCleanupFunction = BagShopCamera(bagShop)
	currentViewCleanup = Trove.new()
	currentViewCleanup:Add(cameraCleanupFunction)
	currentViewCleanup:Add(function()
		CharacterManager.showCharacter(LocalPlayer)
	end)
	
	UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
		profile:ListenToRaw(function()
			showcaseItem(bagShop, currentItemIdsInCategory[currentItemIndex])
		end)
	end)

	currentViewCleanup:Connect(self.root.LeftArrow.MouseButton1Down, function()
		if currentItemIndex > 1 then
			currentItemIndex -= 1
		else
			currentItemIndex = #currentItemIdsInCategory
		end
		showcaseItem(bagShop, currentItemIdsInCategory[currentItemIndex])
	end)

	currentViewCleanup:Connect(self.root.RightArrow.MouseButton1Down, function()
		if currentItemIndex < #currentItemIdsInCategory then
			currentItemIndex += 1
		else
			currentItemIndex = 1
		end
		showcaseItem(bagShop, currentItemIdsInCategory[currentItemIndex])
	end)
	
	currentViewCleanup:Connect(self.root.BuyButton.MouseButton1Down, function()
		local BagShopHandler = require(Client.Game.BagShopHandler)

		local itemId = currentItemIdsInCategory[currentItemIndex]

		if isItemOwned(itemId) then
			BagShopHandler:Equip(itemId):andThen(print)
		else
			BagShopHandler:Purchase(itemId):andThen(print)
		end
	end)
	
	CharacterManager.hideCharacter(LocalPlayer)
	self:SetVisible(true)
end

function BagShop:Unview()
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

function BagShop:UIAwake()
	self.root = self.screenGui.Root
	self.root.Visible = false
	
	self.root.Back.MouseButton1Down:Connect(function()
		self:Unview()
	end)
end


return BagShop
