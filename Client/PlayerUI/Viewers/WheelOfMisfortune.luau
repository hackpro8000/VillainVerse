local Common = game.ReplicatedStorage.Common
local CommonUtils = game.ReplicatedStorage.CommonUtils
local CommonResources = game.ReplicatedStorage.CommonResources
local Client = game.ReplicatedStorage.Client
local LocalPlayer = game.Players.LocalPlayer

local MarketplaceService = game:GetService("MarketplaceService")
local TweenService = game:GetService("TweenService")

local AllRanks = require(Common.Configuration.RankConfiguration.AllRanks)
local AllBackpacks = require(Common.Configuration.BackpackConfiguration.AllBackpacks)
local Button = require(Client.PlayerUI.Reusables.Button)
local CharacterManager = require(Client.Character.CharacterManager)
local LuckySpinRewards = require(Common.Configuration.LuckySpinConfiguration.LuckySpinRewards)
local MarketplaceProductConfiguration = require(Common.Configuration.MarketplaceConfiguration.MarketplaceProductConfiguration)
local PlayerProgressionConfiguration = require(Common.Configuration.PlayerProgressionConfiguration)
local PlayerUI = require(Client.PlayerUI.PlayerUI)
local UserProfileManager = require(Client.User.UserProfileManager)
local WorldTick = require(Client.World.WorldTick)


local WheelOfMisfortune = PlayerUI()
WheelOfMisfortune.setName(script.Name)
WheelOfMisfortune.setScreenPrefabName(script.Name)


function SpinningAnimation(rig)
	local spinTween = TweenService:Create(
		rig,
		TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false),
		{
			Rotation = 360
		}
	)
	
	spinTween:Play()
end


function PopInAnimation(rig, delayTime, duration)
	local uiScale = rig:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", rig)
	uiScale.Scale = 0
	
	local popTween = TweenService:Create(
		uiScale, 
		TweenInfo.new(duration or 0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{
			Scale = 1
		}
	)
	
	task.delay(delayTime, function()
		popTween:Play()
	end)
end


function PopOutAnimation(rig, delayTime, duration)
	local uiScale = rig:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", rig)
	uiScale.Scale = 1

	local popTween = TweenService:Create(
		uiScale, 
		TweenInfo.new(duration or 0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In),
		{
			Scale = 0
		}
	)

	task.delay(delayTime, function()
		popTween:Play()
	end)
end


function WheelOfMisfortune:SetVisible(visible)
	self.root.Visible = visible
end


function WheelOfMisfortune:IsVisible()
	return self.root.Visible
end


function WheelOfMisfortune:Show(rewardIndex)
	local HUD = require("./HUD")
	local reward = LuckySpinRewards[rewardIndex]	
	
	self.root.RewardIcon.Image = reward.DisplayData.Icon
	self.root.RewardTitle.Text = reward.DisplayData.Title
	
	PopInAnimation(self.root.Background.RedBlur, 0.25, 3)
	PopInAnimation(self.root.RewardIcon, 0.25, 0.5)
	PopInAnimation(self.root.RewardTitle, 0.6, 0.5)
	PopInAnimation(self.root.RewardShadow, 0.25, 1)
	PopInAnimation(self.root.Background.Shine, 0.5, 0.9)
	PopInAnimation(self.root.SpinOptions.Claim, 0.5)
	PopInAnimation(self.root.SpinOptions.SpinAgain, 1)

	task.wait() -- this is the flextape of programming!!

	HUD:SetVisible(false)
	self:SetVisible(true)
end


function WheelOfMisfortune:Hide()
	local HUD = require("./HUD")
	
	HUD:SetVisible(true)
	self:SetVisible(false)
end


function WheelOfMisfortune:UIAwake()
	self.root = self.screenGui.Root
	self.root.Visible = false
	
	self.claimButton = Button.new(self.root.SpinOptions.Claim)
	self.spinAgainButton = Button.new(self.root.SpinOptions.SpinAgain)
	
	local function hasDailySpin(timeStamp)
		local currentTime = DateTime.now().UnixTimestamp

		return currentTime - timeStamp > 86400
	end
	
	UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
		local data = profile.Data
		
		function self.claimButton.LeftDown()
			self:Hide()
		end

		function self.spinAgainButton.LeftDown()
			local SpinningWheel = require(Client.Components.SpinningWheel)

			self:Hide()

			local wheel = SpinningWheel.getActive()

			if wheel then						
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
				
				wheel:TrySpin(true)
			end
		end
	end)
	
	SpinningAnimation(self.root.Background.Shine)
end


return WheelOfMisfortune
