local Common = game.ReplicatedStorage.Common
local CommonUtils = game.ReplicatedStorage.CommonUtils
local CommonResources = game.ReplicatedStorage.CommonResources
local Client = game.ReplicatedStorage.Client
local LocalPlayer = game.Players.LocalPlayer

local AllRanks = require(Common.Configuration.RankConfiguration.AllRanks)
local AllBackpacks = require(Common.Configuration.BackpackConfiguration.AllBackpacks)
local CharacterManager = require(Client.Character.CharacterManager)
local PlayerProgressionConfiguration = require(Common.Configuration.PlayerProgressionConfiguration)
local PlayerUI = require(Client.PlayerUI.PlayerUI)
local RespawnHandler = require(Client.Game.RespawnHandler)
local UserProfileManager = require(Client.User.UserProfileManager)
local WorldTick = require(Client.World.WorldTick)


local HUD = require("./HUD")
local Death = PlayerUI()
Death.setName(script.Name)
Death.setScreenPrefabName(script.Name)


function Death:SetVisible(visible)
	self.root.Visible = visible
end


function Death:IsVisible()
	return self.root.Visible
end


function Death:Show(deathToken)
	HUD:SetVisible(false)
	self:SetVisible(true)
	
	self.root.MoneyLost.Text = `Money Lost: ${deathToken.profileDataCopy.money_in_backpack}`
	
	task.spawn(function()
		local respawnTimeStamp = deathToken.expiry - 2
		
		while WorldTick.get() < respawnTimeStamp do
			self.root.TimeLeft.Text = `{math.clamp(respawnTimeStamp - WorldTick.get(), 0, math.huge) // 1}`
			
			task.wait(1)
		end
	end)
end


function Death:Hide()
	HUD:SetVisible(true)
	self:SetVisible(false)
end


function Death:UIAwake()
	self.root = self.screenGui.Root
	self.root.Visible = false
	
	self.root.RespawnOptions.Respawn.MouseButton1Down:Connect(function()
		RespawnHandler:RespawnAsync()
	end)
	
	self.root.RespawnOptions.Revive.MouseButton1Down:Connect(function()
		RespawnHandler:ReviveAsync()
	end)
	
	RespawnHandler.OnDeathTokenCreated:Connect(function(deathToken)
		self:Show(deathToken)
	end)
	
	RespawnHandler.OnDeathTokenExpired:Connect(function()
		self:Hide()
	end)
end


return Death
