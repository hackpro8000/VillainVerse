local CommonPackages = game.ReplicatedStorage.Packages
local Server = game.ServerScriptService.Server

local RunService = game:GetService("RunService")

local PlayerStatusEffectsHandler = require(Server.Game.PlayerStatusEffectsHandler)
local ShockedDebuff = require(PlayerStatusEffectsHandler.StatusEffectTypes.ShockedDebuff)
local Signal = require(CommonPackages.Signal)
local ToolComponent = require("../ToolComponent")

local TheHumblerController = ToolComponent("TheHumblerController")

function TheHumblerController:Init(data)
	data.cursorFOV = self:GetAttribute("CursorFOV")
	data.euclideanRange = self:GetAttribute("EuclideanRange")
	data.shockDebuffDuration = self:GetAttribute("ShockDebuffDuration")
	data.targetPlayer = nil
end

function TheHumblerController:Start()
	self.chargeController = self:GetSibling(self:GetAttribute("ChargeControllerId"))
	self.cleanup:Add(RunService.Heartbeat:Connect(function(dt)
		if self.chargeController.data.isUsing then
			local targetPlayer = self.data.targetPlayer
			
			if targetPlayer then
				local character1 = targetPlayer.Character
				
				if character1 == nil then
					self:SetState(false)
					return self:_setValue("targetPlayer")
				end
				
				local distance = (character1:GetPivot().Position - self.toolEntity.player.Character:GetPivot().Position).Magnitude
				
				if distance > self.data.euclideanRange then
					self:SetState(false)
					return self:_setValue("targetPlayer")
				end
				
				PlayerStatusEffectsHandler.addStatusEffect(targetPlayer, ShockedDebuff, self.data.shockedDebuffDuration)
			end
		else
			if self.data.targetPlayer then
				self:_setValue("targetPlayer")
			end
		end
	end))
end

function TheHumblerController:Equip()
	
end

function TheHumblerController:SetState(state)
	if state == true then
		self.chargeController:StartUsing()
	else
		self.chargeController:StopUsing()
		self:_setValue("targetPlayer")
	end
end

function TheHumblerController.fromClient:SetState(state)
	local state = state or (not self.chargeController.data.isUsing)
	
	self:SetState(state)
end

function TheHumblerController.fromClient:TargetPlayer(player)
	if player == self.toolEntity.player then
		return self.toolEntity.player:Kick("LOLz WhAT?")
	end
	
	self:_setValue("targetPlayer", player)
end

return TheHumblerController
