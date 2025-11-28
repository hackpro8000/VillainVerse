local Client = game.ReplicatedStorage.Client
local CommonResources = game.ReplicatedStorage.CommonResources
local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils
local LocalPlayer = game.Players.LocalPlayer

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local XrayHighlight = CommonResources.Prefabs.Highlights.Xray

-- CLIENT!
local HUD = require(Client.PlayerUI.Viewers.HUD)
local Iris = require(CommonUtils.Iris)
local ToolRegistry = require(Client.PlayerToolsLegacy.ToolRegistry)
local ToolInput = require(Client.PlayerToolsLegacy.ToolInput)
local Trove = require(CommonPackages.Trove)
local WorldTick = require(Client.World.WorldTick)

local InvisibilityCloak = {
	ToolType = "InvisibilityCloak",
}

function InvisibilityCloak:GetAttribute(...)
	return self.toolInstance:GetAttribute(...)
end

function InvisibilityCloak:_update(dt)
	if self.equipped then
		local startedRechargingOn = self.data.startedRechargingOn
		local timeElapsed = WorldTick.get() - startedRechargingOn
		
		if timeElapsed < self:GetAttribute("ChargeTime") then
			HUD:ShowCooldownBar(timeElapsed/self:GetAttribute("ChargeTime"))
		else
			HUD:ShowCooldownBar(self.data.currentCharge/self:GetAttribute("ChargeLifeTime"))
		end
	end
end

function InvisibilityCloak:Construct()
	self.equipped = false
	self.enabled = false
	
	self.trove:Connect(RunService.Heartbeat, function(dt)
		self:_update(dt)
	end)
end

function InvisibilityCloak:Equipped()
	self.equipped = true
	self.enabled = false
	
	self.tempCleanup:Add(ToolInput.bindToPrimary(function(input : InputObject)
		if input.UserInputState ~= Enum.UserInputState.Begin then
			return
		end
		
		self.enabled = not self.enabled
		self:SetState(self.enabled)
	end))
end

function InvisibilityCloak:Unequipped()
	self.equipped = false
	self.enabled = false
	
	HUD:HideCooldownBar()
end

return ToolRegistry.registerToolClass(InvisibilityCloak)