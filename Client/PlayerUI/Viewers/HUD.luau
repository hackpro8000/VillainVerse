--?module-ancestors {game.ReplicatedStorage}
--!nocheck

local Common = game.ReplicatedStorage.Common
local CommonUtils = game.ReplicatedStorage.CommonUtils
local CommonResources = game.ReplicatedStorage.CommonResources
local Client = game.ReplicatedStorage.Client
local LocalPlayer = game.Players.LocalPlayer
local MarketplaceConfiguration = Common.Configuration.MarketplaceConfiguration

local SocialService = game:GetService("SocialService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")

local AllRewards = require(Common.Configuration.PlaytimeRewardConfiguration.AllRewards)
local AllRanks = require(Common.Configuration.RankConfiguration.AllRanks)
local AllBackpacks = require(Common.Configuration.BackpackConfiguration.AllBackpacks)
local Button = require(Client.PlayerUI.Reusables.Button)
local CodesHandler = require(Client.Game.CodesHandler)
local PlayerProgressionConfiguration = require(Common.Configuration.PlayerProgressionConfiguration)
local PlayerUI = require(Client.PlayerUI.PlayerUI)
local PlaytimeRewardsHandler = require(Client.Game.PlaytimeRewardsHandler)
local RebirthHandler = require(Client.Game.RebirthHandler)
local MarketplaceProductConfiguration = require(MarketplaceConfiguration.MarketplaceProductConfiguration)
local MarketplacePackageConfiguration = require(MarketplaceConfiguration.MarketplacePackageConfiguration)
local MarketplaceGamepassConfiguration = require(MarketplaceConfiguration.MarketplaceGamepassConfiguration)
local UserProfileManager = require(Client.User.UserProfileManager)
local Promise = require(ReplicatedStorage.Packages.Promise)


local HUD = PlayerUI()
HUD.setName(script.Name)
HUD.setScreenPrefabName(script.Name)


local function getRank(rebirths)
	return AllRanks[tostring(rebirths)]
end


local function getRequiredExp(currentLevel, rebirths)
	return (rebirths+1) * PlayerProgressionConfiguration.expMultPerRebirth * (currentLevel >= 2 and currentLevel < 1000
		and math.round(PlayerProgressionConfiguration.expHeight / (1 + math.exp(1) ^ (-PlayerProgressionConfiguration.expSteepness * (currentLevel - PlayerProgressionConfiguration.expMidpointX))) + 100)
		or currentLevel < 2 and 100
		or math.huge)
end


local function formatTime(seconds)
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor(seconds / 60)
	local remainingSeconds = seconds % 60
	local remainingHundredths = math.floor((remainingSeconds % 1) * 10)

	if hours > 0 then
		return string.format("%02d:%02d:%02d", hours, minutes, remainingSeconds)
	else
		return string.format("%02d:%02d", minutes, remainingSeconds)
	end
end


local function handleInfinity(number)
	if number == math.huge then
		return `∞`
	end
	
	return tostring(number)
end


local function addCommas(number)
	local result = tostring(number)
		:reverse()
		:gsub("(%d%d%d)", "%1,")
		:reverse()
		:gsub("^,", "")
	
	return result
end


function HUD:SetVisible(visible)
	--self.root.Visible = visible
	self.root.Visible = false
end


function HUD:IsVisible()
	return self.root.Visible
end


function HUD:SetMenuID(menuID)
	local oldMenuID = self._menuID
	
	if oldMenuID then
		local oldMenu = self._menus[oldMenuID]
		
		if oldMenu then
			oldMenu.close()
		end
	end
	
	local newMenu = self._menus[menuID]
	
	if newMenu then
		newMenu.open()
		
		self._menuID = menuID
	else
		self._menuID = nil
	end	
end


function HUD:ShowStationButton(name)
	for i, button in self.root.StationButtons:GetChildren() do
		if button:IsA("GuiButton") then
			button.Visible = button.Name == name
		end
	end
end


function HUD:OnStationButtonClicked(name, callback)
	local button = self.root:WaitForChild("StationButtons"):WaitForChild(name)
	
	return button.MouseButton1Down:Connect(callback)
end


function HUD:ShowCooldownBar(progress)
	local cooldownBar = self.root.BottomFrame.CooldownBar
	
	cooldownBar.Fill.Position = UDim2.fromScale(progress, 0)
	cooldownBar.Visible = true
end


function HUD:HideCooldownBar()
	local cooldownBar = self.root.BottomFrame.CooldownBar

	cooldownBar.Fill.Position = UDim2.fromScale(0, 0)
	cooldownBar.Visible = false
end


function HUD:ShowAmmoCounter(currentAmmo, maxAmmo)
	self.ammoCounter.Text = `{handleInfinity(currentAmmo)}/{handleInfinity(maxAmmo)}`
	self.ammoCounter.Visible = true
end


function HUD:HideAmmoCounter()
	self.ammoCounter.Visible = false
end


function HUD:ShowSpinButton()
	self.root.StationButtons.WheelSpin.Visible = true
end


function HUD:HideSpinButton()
	self.root.StationButtons.WheelSpin.Visible = false
end


function HUD:_addMenu(menuID, frame)
	local menu = {}
	menu.menuID = menuID
	menu.frame = frame

	menu.open = function()
		if menu.whenOpened then
			menu.whenOpened()
		end
		
		menu.frame.Visible = true
	end
	
	menu.close = function()
		if menu.whenClosed then
			menu.whenClosed()
		end
		
		menu.frame.Visible = false
	end
	
	local closeButton = frame:FindFirstChild("CloseButton")
	
	if closeButton then
		closeButton.MouseButton1Down:Connect(function()
			HUD:SetMenuID(nil)
		end)
	end

	self._menus[menuID] = menu

	return menu
end


function HUD:_initAmmoCounter()
	self.ammoCounter = self.root.AmmoCounter
	self:HideAmmoCounter()
end


function HUD:_initBackpack()
	self.backpack = self.root.TopFrame.Backpack
	
	UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
		local function updateMoneyInBackpack(moneyInBackpack)
			self.backpack.Amount.Text = `${addCommas(moneyInBackpack)}`
		end
		
		local function updateBackpackCapacity(equippedBackpackSlot)
			local backpackConf = AllBackpacks[equippedBackpackSlot]
			
			self.root.TopFrame.BackpackCapacity.Text = `/${addCommas(backpackConf.Capacity)}`
		end
		
		updateMoneyInBackpack(profile.Data.money_in_backpack)
		profile:ListenToChange("money_in_backpack", updateMoneyInBackpack)
		
		updateBackpackCapacity(profile.Data.equipped_backpack)
		profile:ListenToChange("equipped_backpack", updateBackpackCapacity)
	end)
end


function HUD:_initRebirthMenu()
	local menuID = "rebirth"
	local menu = self:_addMenu(menuID, self.root.Rebirth)
	
	function menu.whenOpened() end
	
	function menu.whenClosed() end
	
	UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
		local function rebirthButtonUnlocked()
			menu.frame.Rebirth.Background.Locked.Enabled = false
			menu.frame.Rebirth.Background.Unlocked.Enabled = true
		end
		
		local function rebirthButtonLocked()
			menu.frame.Rebirth.Background.Locked.Enabled = true
			menu.frame.Rebirth.Background.Unlocked.Enabled = false
		end
		
		local function updateLevelLabels(currentLevel)
			menu.frame.CurrentLevel.Text = `Lvl. {currentLevel}`
			
			if currentLevel < 100 then
				menu.frame.NextLevel.Text = `Lvl. {currentLevel+1}`
				menu.frame.NextLevel.Visible = true
				menu.frame.Rebirth.Visible = false
			elseif currentLevel >= 100 then
				menu.frame.NextLevel.Visible = false
				menu.frame.Rebirth.Visible = true
			end
		end
		
		local function updateCurrentXP(currentXP)
			local requiredXP = getRequiredExp(profile.Data.level, profile.Data.rebirths)
			
			menu.frame.CurrentXP.Text = `{math.round(currentXP)}/{requiredXP}`
			menu.frame.XPBar.Fill.Position = UDim2.fromScale(math.clamp(currentXP/requiredXP, 0, 1),0.5)
			
			if profile.Data.level >= 100 then
				if currentXP < requiredXP then
					--rebirthButtonLocked()
				else
					--rebirthButtonUnlocked()
				end
			end
		end
		
		local function updateCurrentRank()
			menu.frame.CurrentRank.Text = `Rank: {getRank(profile.Data.rebirths).DisplayName}`
		end
		
		menu.frame.Rebirth.MouseButton1Down:Connect(function()
			RebirthHandler:RebirthAsync()
		end)
		
		updateLevelLabels(profile.Data.level)
		updateCurrentXP(profile.Data.exp)
		updateCurrentRank()
		
		profile:ListenToRaw(function()
			updateLevelLabels(profile.Data.level)
			updateCurrentXP(profile.Data.exp)
			updateCurrentRank()
		end)
	end)	
end


function HUD:_initGamepassesMenu()
	local menuID = "gamepasses"
	local menu = self:_addMenu(menuID, self.root.Gamepasses)

	for _, button in menu.frame.Content.Cash:GetChildren() do
		if button:IsA("ImageButton") then
			local productConf = MarketplaceProductConfiguration[button.Name]
			
			button.MouseButton1Down:Connect(function()
				MarketplaceService:PromptProductPurchase(LocalPlayer, productConf.ProductId)
			end)
		end
	end
	
	for _, button in menu.frame.Content.Packs:GetChildren() do
		if button:IsA("ImageButton") then
			local packConf = MarketplacePackageConfiguration[button.Name]
			local gamepassConf = MarketplaceGamepassConfiguration[packConf.Gamepass]
			local isOwned = MarketplaceService:UserOwnsGamePassAsync(LocalPlayer.UserId, gamepassConf.GamepassId)

			if isOwned then
				button.Upper.Price.Text = "Owned"
			end

			button.MouseButton1Down:Connect(function()
				MarketplaceService:PromptGamePassPurchase(LocalPlayer, gamepassConf.GamepassId)
			end)
		end
	end

	function menu.whenOpened() end

	function menu.whenClosed() end
end


function HUD:_initRewardsMenu()
	local menuID = "rewards"
	local menu = self:_addMenu(menuID, self.root.Rewards)

	UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
		local function updateRewardButtons()
			local playtimeToday = profile.Data.playtime_today
			
			for _, rewardButton in menu.frame.RewardsList:GetChildren() do
				if rewardButton:IsA("GuiButton") then
					local rewardConf = AllRewards[rewardButton.Name]

					if not rewardConf then
						continue
					end

					local timeLeft = math.max(rewardConf.RequiredPlaytime - playtimeToday, 0)

					if timeLeft > 0 then
						rewardButton.Upper.TimeLeft.Text = formatTime(timeLeft)
					else
						rewardButton.Upper.TimeLeft.Text = "CLAIM!"
					end
					
					if profile.Data.claimed_rewards_today[rewardButton.Name] then
						rewardButton.Upper.TimeLeft.Text = "CLAIMED"
					end
				end
			end
		end
		
		profile:ListenToRaw(updateRewardButtons)
		
		for _, rewardButton in menu.frame.RewardsList:GetChildren() do
			if rewardButton:IsA("GuiButton") then
				local rewardConf = AllRewards[rewardButton.Name]

				if not rewardConf then
					continue
				end
				
				rewardButton.MouseButton1Down:Connect(function()
					PlaytimeRewardsHandler:ClaimRewardAsync(rewardButton.Name)
				end)
			end
		end
		
		menu.frame.EnterCode.MouseButton1Down:Connect(function()
			local code = menu.frame.CodeTextBox.Text
			
			menu.frame.CodeTextBox.Text = ""
			CodesHandler:RedeemAsync(code)
		end)
		
		menu.frame.Invite.MouseButton1Down:Connect(function()
			SocialService:PromptGameInvite(LocalPlayer)
		end)
	end)

	function menu.whenOpened() end

	function menu.whenClosed() end
end


function HUD:_initSideButtons()
	local buttons = self.root.SideFrame.Buttons
	
	for i, button in buttons:GetChildren() do
		if button:IsA("GuiButton") then
			button.MouseButton1Down:Connect(function()
				local menuID = button:GetAttribute("MenuID")				

				if self._menuID == menuID then
					self:SetMenuID(nil)
				else
					self:SetMenuID(menuID)
				end
			end)
		end
	end
end


function HUD:_initSpinButton()
	local SpinningWheel = require(Client.Components.SpinningWheel)
	local spinButton = Button.new(self.root.StationButtons.WheelSpin)
	
	local function hasDailySpin(timeStamp)
		local currentTime = DateTime.now().UnixTimestamp

		return currentTime - timeStamp > 86400
	end
	
	UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
		local data = profile.Data
		
		local function updateInfo()
			spinButton.instance.Upper.RedTag.Visible = data.lucky_spins > 0
			spinButton.instance.YouHaveAvailableSpins.Visible = data.lucky_spins > 0
		end
		
		updateInfo()
		profile:ListenToRaw(updateInfo)
		
		function spinButton.LeftDown()
			local activeSpinningWheel = SpinningWheel.getActive()

			if data.lucky_spins < 1 and not hasDailySpin(data.free_lucky_spin_claimed_on) then
				MarketplaceService:PromptProductPurchase(
					LocalPlayer,
					MarketplaceProductConfiguration.LuckySpinX1.ProductId
				)

				local t = 0

				while t < 15 and data.lucky_spins < 1 do
					t += task.wait()
				end
			end

			activeSpinningWheel:TrySpin()
		end
	end)	
end


function HUD:UIAwake()
	self.root = self.screenGui.Root
	self._menus = {}
	self._menuID = nil
	
	self:_initAmmoCounter()
	self:_initBackpack()
	self:_initRebirthMenu()
	self:_initRewardsMenu()
	self:_initGamepassesMenu()
	self:_initSideButtons()
	self:_initSpinButton()
	
	self:SetVisible(false)
end

return HUD
