local CommonPackages = game.ReplicatedStorage.Packages
local Server = game.ServerScriptService.Server

local RunService = game:GetService("RunService")

local Signal = require(CommonPackages.Signal)
local ToolComponent = require("../ToolComponent")

local ChargeController = ToolComponent("ChargeController")

function ChargeController:Init(data)
	data.lifetime = self:GetAttribute("Lifetime")
	data.currentCharge = data.lifetime
	data.passiveRechargeRate = self:GetAttribute("PassiveRechargeRate") or 0
	data.activeRechargeRate = self:GetAttribute("ActiveRechargeRate") or 1
	data.isCharging = false
	data.isUsing = false
end

function ChargeController:Start()
	self.cleanup:Add(RunService.Heartbeat:Connect(function(dt)
		if self.data.isUsing then
			self:_setValue("currentCharge", math.clamp(self.data.currentCharge - dt, 0, self.data.lifetime))
			
			if self.data.currentCharge <= 0 then
				self:StopUsing()
				self:StartCharging()
			end
		elseif self.data.isCharging then
			self:_setValue("currentCharge", math.clamp(self.data.currentCharge + self.data.activeRechargeRate * dt, 0, self.data.lifetime))
		else
			self:_setValue("currentCharge", math.clamp(self.data.currentCharge + self.data.passiveRechargeRate * dt, 0, self.data.lifetime))
		end
	end))
end

function ChargeController:StartCharging()
	self:_setValue("isCharging", true)
end

function ChargeController:StartUsing()
	if self.data.isCharging then
		return
	end
	
	self:_setValue("isUsing", true)
end

function ChargeController:StopUsing()
	self:_setValue("isUsing", false)
end

return ChargeController
