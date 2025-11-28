--?module-ancestors {game.ReplicatedStorage}

local SocialService = game:GetService("SocialService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local UserProfileManager = require(ReplicatedStorage.Client.User.UserProfileManager)
local UILib = require(ReplicatedStorage.TLib.UILib)
local PlaytimeRewardsHandler = require(ReplicatedStorage.Client.Game.PlaytimeRewardsHandler)
local HUDUIViewer = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIViewer)
local HUDUIHelper = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIHelper)
local HUDUIDataContainer = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIDataContainer)
local CodesHandler = require(ReplicatedStorage.Client.Game.CodesHandler)
local ButtonAnimated1 = require(ReplicatedStorage.Client.UI.UIComponents.ButtonAnimated1)
local AllRewards = require(ReplicatedStorage.Common.Configuration.PlaytimeRewardConfiguration.AllRewards)

local LocalPlayer = Players.LocalPlayer

local RewardMenuViewer = UILib.Viewer()
RewardMenuViewer:Hydrate(
	HUDUIViewer:FromRef("Center/RewardMenu")
)


local function FormatTime(seconds : number)
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor(seconds / 60) % 60
	local remainingSeconds = seconds % 60
	local remainingHundredths = math.floor((remainingSeconds % 1) * 10)

	if hours > 0 then
		return string.format("%02d:%02d:%02d", hours, minutes, remainingSeconds)
	else
		return string.format("%02d:%02d", minutes, remainingSeconds)
	end
end


local function UpdateRewardList(profile)
	local playtimeToday = profile.Data.playtime_today
	
	for _, rewardButtonInstance : GuiButton in RewardMenuViewer:ChildrenFromRef("RewardsList") do
		if not rewardButtonInstance:IsA("GuiButton") then
			continue
		end

		local rewardConf = AllRewards[rewardButtonInstance.Name]

		if not rewardConf then
			continue
		end

		local timeLeft = math.max(rewardConf.RequiredPlaytime - playtimeToday, 0)

		if timeLeft > 0 then
			rewardButtonInstance.Upper.TimeLeft.Text = FormatTime(timeLeft)
		else
			rewardButtonInstance.Upper.TimeLeft.Text = "CLAIM!"
		end

		if profile.Data.claimed_rewards_today[rewardButtonInstance.Name] then
			rewardButtonInstance.Upper.TimeLeft.Text = "CLAIMED"
		end
	end
end

local function InitRewardList(profile)
	for _, rewardButtonInstance : GuiButton in RewardMenuViewer:ChildrenFromRef("RewardsList") do
		if not rewardButtonInstance:IsA("GuiButton") then
			continue
		end
		
		local rewardButton = ButtonAnimated1(UILib.ButtonBasic(rewardButtonInstance))
		
		rewardButton:ListenLMB(function(isDown)
			if isDown then
				return
			end
			
			PlaytimeRewardsHandler:ClaimRewardAsync(rewardButtonInstance.Name):await()
		end)
	end
	
	UpdateRewardList(profile)
	profile:ListenToRaw(function()
		UpdateRewardList(profile)
	end)
end

local function InitCodesAndReferrals()
	local redeemButton = RewardMenuViewer.InteractionContext:GetButton("EnterCode")
	local inviteButton = RewardMenuViewer.InteractionContext:GetButton("Invite")
	
	ButtonAnimated1(inviteButton)
	
	redeemButton:ListenLMB(function(isDown)
		if isDown then
			return
		end
		
		local code = RewardMenuViewer:GetLabel("CodeInput")
		
		RewardMenuViewer:SetLabel("CodeInput", "")
		CodesHandler:RedeemAsync(code)
	end)
	
	inviteButton:ListenLMB(function(isDown)
		if isDown then
			return
		end
		
		SocialService:PromptGameInvite(LocalPlayer)
	end)
end

local function OnMenuInit()
	ButtonAnimated1(RewardMenuViewer.InteractionContext:GetButton("Close")):ListenLMB(function(isDown)
		if isDown then
			return
		end

		HUDUIDataContainer:DoAction("SetCurrentMenu", "None")
	end)
	
	UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
		InitRewardList(profile)
		InitCodesAndReferrals()
	end)
end

local function OnMenuOpen()
	RewardMenuViewer:SetVisible(true)
end

local function OnMenuClose()
	RewardMenuViewer:SetVisible(false)
end

task.defer(OnMenuInit)
return HUDUIHelper.defineMenu()
.setName("RewardMenu")
.setOpenHandler(OnMenuOpen)
.setCloseHandler(OnMenuClose)
