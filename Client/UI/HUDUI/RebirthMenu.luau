--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local UserProfileManager = require(ReplicatedStorage.Client.User.UserProfileManager)
local UILib = require(ReplicatedStorage.TLib.UILib)
local RebirthHandler = require(ReplicatedStorage.Client.Game.RebirthHandler)
local PlayerProgressionConfiguration = require(ReplicatedStorage.Common.Configuration.PlayerProgressionConfiguration)
local HUDUIViewer = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIViewer)
local HUDUIHelper = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIHelper)
local HUDUIDataContainer = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIDataContainer)
local ChangeButtonColor = require(ReplicatedStorage.Client.UI.UIComponents.ChangeButtonColor)
local ButtonAnimated1 = require(ReplicatedStorage.Client.UI.UIComponents.ButtonAnimated1)
local AllRanks = require(ReplicatedStorage.Common.Configuration.RankConfiguration.AllRanks)

local LocalPlayer = Players.LocalPlayer

local RebirthMenuViewer = UILib.Viewer()
RebirthMenuViewer:Hydrate(
	HUDUIViewer:FromRef("Center/RebirthMenu")
)

local RebirthButton = ButtonAnimated1(RebirthMenuViewer.InteractionContext:GetButton("Rebirth"))

local function getRank(rebirths)
	return AllRanks[tostring(rebirths)]
end

local function getRequiredExp(currentLevel, rebirths)
	return (rebirths+1) * PlayerProgressionConfiguration.expMultPerRebirth * (currentLevel >= 2 and currentLevel < 1000
		and math.round(PlayerProgressionConfiguration.expHeight / (1 + math.exp(1) ^ (-PlayerProgressionConfiguration.expSteepness * (currentLevel - PlayerProgressionConfiguration.expMidpointX))) + 100)
		or currentLevel < 2 and 100
		or math.huge)
end

local function RenderLabels(currentXP, currentLevel, currentRebirths, requiredXP)
	RebirthMenuViewer:SetLabel("CurrentXP", `{math.floor(currentXP)}/{math.ceil(requiredXP)} XP`)
	RebirthMenuViewer:SetLabel("CurrentLevel", `Lvl. {currentLevel}`)
	RebirthMenuViewer:SetLabel("CurrentRank", `Rank: {getRank(currentRebirths).DisplayName}`)

	RebirthMenuViewer:FromRef("NextLevelLabel").Visible = currentLevel < 100
	RebirthMenuViewer:SetLabel("NextLevel", `Lvl. {currentLevel+1}`)
end

local function RenderXPBar(alpha)
	RebirthMenuViewer:FromRef("XPBarFill").Position = UDim2.fromScale(math.clamp(alpha, 0, 1),0.5)
end

local function RenderRebirthButton(currentLevel, currentXP, requiredXP)
	if currentLevel >= 100 then
		RebirthButton.buttonInstance.Visible = true
		RebirthMenuViewer:FromRef("NextLevelLabel").Visible = false

		if currentXP < requiredXP then
			ChangeButtonColor(RebirthButton.buttonInstance)
				.setUpperColor(Color3.fromRGB(255,255,255))
				.setLowerColor(Color3.fromRGB(50, 50, 50))
		else
			ChangeButtonColor(RebirthButton.buttonInstance)
				.setUpperColor(Color3.fromRGB(250, 93, 255))
				.setLowerColor(Color3.fromRGB(100, 0, 150))
		end
	else
		RebirthButton.buttonInstance.Visible = false
		RebirthMenuViewer:FromRef("NextLevelLabel").Visible = true
	end
end

local function Render(profile)
	local currentLevel : number = profile.Data.level
	local currentXP : number = profile.Data.exp
	local currentRebirths = profile.Data.rebirths
	local requiredXP : number = getRequiredExp(profile.Data.level, profile.Data.rebirths)
	
	RenderLabels(currentXP, currentLevel, currentRebirths, requiredXP)
	RenderXPBar(currentXP/requiredXP)
	RenderRebirthButton(currentLevel, currentXP, requiredXP)
end

local function OnMenuInit()
	ButtonAnimated1(RebirthMenuViewer.InteractionContext:GetButton("Close")):ListenLMB(function(isDown)
		if isDown then
			return
		end

		HUDUIDataContainer:DoAction("SetCurrentMenu", "None")
	end)
	
	RebirthButton:ListenLMB(function(isDown)
		if isDown then
			return
		end
		
		RebirthHandler:RebirthAsync()
	end)
	
	UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
		Render(profile)
		
		profile:ListenToRaw(function()
			Render(profile)
		end)
	end)
end

task.defer(OnMenuInit)

return HUDUIHelper.defineMenu().setName("RebirthMenu")

.setOpenHandler(function()
	RebirthMenuViewer:SetVisible(true)
end)

.setCloseHandler(function()
	RebirthMenuViewer:SetVisible(false)
end)
