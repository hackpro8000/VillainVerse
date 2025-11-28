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
local WeaponShopConfiguration = require(Common.Configuration.ShopConfiguration.WeaponShopConfiguration)
local UserProfileManager = require(Client.User.UserProfileManager)
local Trove = require(ReplicatedStorage.Packages.Trove)
local PlayerUI = require(Client.PlayerUI.PlayerUI)
local PlayerProgressionConfiguration = require(Common.Configuration.PlayerProgressionConfiguration)
local PhysicalUpgradeMap = require(Common.Configuration.PowerUpgradesConfiguration.PhysicalUpgradeMap)
local HUD = require(Client.PlayerUI.Viewers.HUD)
local CharacterManager = require(Client.Character.CharacterManager)
local CameraManager = require(ReplicatedStorage.Client.PlayerCamera.CameraManager)
local PlayerProfileDataContainer = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataContainer)
local PlayerProfileHelper = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileHelper)
local AllRanks = require(Common.Configuration.RankConfiguration.AllRanks)


local WeaponShop = PlayerUI()
WeaponShop.setName(script.Name)
WeaponShop.setScreenPrefabName("WeaponShop")
WeaponShop.visibleStats = {}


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
		local item = WeaponShopConfiguration[itemId]

		if item then
			return data.equipped_weapons[item.Name] or false
		end
	end	

	return false
end


local function isItemOwned(itemId)
	local profile = UserProfileManager.fetch(LocalPlayer):expect()
	local data = profile.Data

	if itemId then
		local item = WeaponShopConfiguration[itemId]

		if item then
			return data.owned_weapons[item.Name] or false
		end
	end	

	return false
end


local function getItemIdsInCategory(categoryName)
	local itemIds = {}
	
	for itemId, item in WeaponShopConfiguration do
		if item.Category == categoryName then
			table.insert(itemIds, itemId)
		end
	end
	
	return itemIds
end


function WeaponShopCamera(weaponShop)
	local mod = CameraManager.addModifier {
		id = "WeaponShopCamera",
		priority = 2,
	}
	
	local cameraVelX = 2
	local cameraVelY = 10
	local oldDifference = Vector2.zero
	
	function mod.OnUpdate(_, dt)
		CharacterManager.fetchCharacter(LocalPlayer):andThen(function(character)
			mod:PushChanges {
				CameraType = Enum.CameraType.Scriptable,
				CFrame = CFrame.new(weaponShop.CameraSpot.Position, weaponShop.ItemSpot.Position),
			}
		end)
	end
	
	return function()
		CameraManager.removeModifier("WeaponShopCamera")
	end
end

local function showcaseItem(weaponShop, weaponShopItemID)
	local profile = PlayerProfileHelper.getPlayerProfile(LocalPlayer)
	
	local item = WeaponShopConfiguration[weaponShopItemID]

	if item then
		--// Ensure proper cleanup
		if currentShowcaseCleanup then
			currentShowcaseCleanup:Destroy()
		end

		currentShowcaseCleanup = Trove.new()

		--// 2D Preview
		local currency = item.CostsRobux and "R$" or "$"

		WeaponShop.root.ItemName.Text = item.DisplayName
		WeaponShop.root.BuyButton.Background.Price.Text = `{currency}{addCommas(item.Cost)}`
		
		if isItemOwned(weaponShopItemID) then
			WeaponShop.root.BuyButton.Background.LockedGradient.Enabled = false
			WeaponShop.root.BuyButton.Background.UnlockedGradient.Enabled = true

			if isItemEquipped(weaponShopItemID) then
				WeaponShop.root.BuyButton.Background.Price.Text = "EQUIPPED"
			else
				WeaponShop.root.BuyButton.Background.Price.Text = "EQUIP"
			end
		else
			if profile.level < item.RebirthRequirement then
				WeaponShop.root.BuyButton.Locked.Visible = true
				WeaponShop.root.BuyButton.Unlocked.Visible = false
				WeaponShop.root.BuyButton.Background.LockedGradient.Enabled = true
				WeaponShop.root.BuyButton.Background.UnlockedGradient.Enabled = false
				WeaponShop.root.BuyButton.Background.Price.Text = `Locked`
			else
				WeaponShop.root.BuyButton.Locked.Visible = false
				WeaponShop.root.BuyButton.Unlocked.Visible = true
				WeaponShop.root.BuyButton.Background.LockedGradient.Enabled = false
				WeaponShop.root.BuyButton.Background.UnlockedGradient.Enabled = true
				WeaponShop.root.BuyButton.Background.Price.Text = `{currency}{addCommas(item.Cost)}`
			end
		end

		for order, detail in item.Details do
			local label = currentShowcaseCleanup:Add(WeaponShop.root.ItemStats.LabelTemplate:Clone())
			label.Text = detail
			label.LayoutOrder = order
			label.Visible = true
			label.Parent = WeaponShop.root.ItemStats
		end

		--// 3D Preview
		local item3D = currentShowcaseCleanup:Add(item.DisplayModel:Clone())

		for _, basePart : BasePart in item3D:GetDescendants() do
			if basePart:IsA("BasePart") then
				basePart.Anchored = true
				basePart.CanCollide = false
			end
		end

		item3D:PivotTo(weaponShop.ItemSpot:GetPivot())
		item3D.Parent = weaponShop
	end
end

local function showcaseFirstItemInCategory(weaponShop, categoryName)
	local itemIds = getItemIdsInCategory(categoryName)
	
	if itemIds[1] then
		showcaseItem(weaponShop, itemIds[1])
	end
end

local function setCategory(weaponShop, categoryName)
	currentItemIdsInCategory = getItemIdsInCategory(categoryName)
	currentItemIndex = 1
	showcaseItem(weaponShop, currentItemIdsInCategory[currentItemIndex])
end

function WeaponShop:SetVisible(visible)
	self.root.Visible = visible
end

function WeaponShop:IsVisible()
	return self.root.Visible
end

function WeaponShop:Hide()
	self:SetVisible(false)
end

function WeaponShop:ViewWeaponShop(weaponShop)
	self:Unview()	
	HUD:SetVisible(false)
	
	setCategory(weaponShop, "Melee")
	
	local cameraCleanupFunction = WeaponShopCamera(weaponShop)
	currentViewCleanup = Trove.new()
	currentViewCleanup:Add(cameraCleanupFunction)
	currentViewCleanup:Add(function()
		CharacterManager.showCharacter(LocalPlayer)
	end)
	
	UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
		profile:ListenToRaw(function()
			showcaseItem(weaponShop, currentItemIdsInCategory[currentItemIndex])
		end)
	end)
	
	PlayerProfileDataContainer:OnActionDone("PurchaseWeapon", function()
		showcaseItem(weaponShop, currentItemIdsInCategory[currentItemIndex])
	end)

	for _, button in self.root.Categories:GetChildren() do
		if not button:IsA("GuiButton") then
			continue
		end
		
		currentViewCleanup:Connect(button.MouseButton1Down, function()
			setCategory(weaponShop, button.Name)
		end)
	end
	
	currentViewCleanup:Connect(self.root.LeftArrow.MouseButton1Down, function()
		if currentItemIndex > 1 then
			currentItemIndex -= 1
		else
			currentItemIndex = #currentItemIdsInCategory
		end
		showcaseItem(weaponShop, currentItemIdsInCategory[currentItemIndex])
	end)
	
	currentViewCleanup:Connect(self.root.RightArrow.MouseButton1Down, function()
		if currentItemIndex < #currentItemIdsInCategory then
			currentItemIndex += 1
		else
			currentItemIndex = 1
		end
		showcaseItem(weaponShop, currentItemIdsInCategory[currentItemIndex])
	end)
	
	currentViewCleanup:Connect(self.root.BuyButton.MouseButton1Down, function()
		local WeaponShopHandler = require(Client.Game.WeaponShopHandler)
		
		local itemId = currentItemIdsInCategory[currentItemIndex]
		
		if isItemOwned(itemId) then
			WeaponShopHandler:Equip(itemId):andThen(print)
		else
			WeaponShopHandler:Purchase(itemId):andThen(print)
		end
	end)
	
	CharacterManager.hideCharacter(LocalPlayer)
	self:SetVisible(true)
end

function WeaponShop:Unview()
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

function WeaponShop:UIAwake()
	self.root = self.screenGui.Root
	self.root.Visible = false
	
	self.root.Back.MouseButton1Down:Connect(function()
		self:Unview()
	end)
end


return WeaponShop
