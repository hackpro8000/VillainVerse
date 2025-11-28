local CommonPackages = game.ReplicatedStorage.Packages
local Client = game.ReplicatedStorage.Client

local RunService = game:GetService("RunService")

local HUD = require(Client.PlayerUI.Viewers.HUD)
local UserActionManager = require(Client.User.UserActionManager)
local Signal = require(CommonPackages.Signal)
local ToolComponent = require("../ToolComponent")

local ChargeController = ToolComponent("ChargeController")

function ChargeController:Start()
	self.cleanup:Add(RunService.Heartbeat:Connect(function(dt)
		if self.toolEntity.equipped then
			HUD:ShowCooldownBar(self.data.currentCharge/self.data.lifetime)
		end
	end))
end

function ChargeController:Unequip()
	HUD:HideCooldownBar()
end

return ChargeController
