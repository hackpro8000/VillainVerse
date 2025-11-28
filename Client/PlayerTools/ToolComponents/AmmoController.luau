local Client = game.ReplicatedStorage.Client

local HUD = require(Client.PlayerUI.Viewers.HUD)
local UserActionManager = require(Client.User.UserActionManager)
local ToolComponent = require("../ToolComponent")

local AmmoController = ToolComponent("AmmoController")

local ReloadAction = UserActionManager.createAction{
	Name = "AmmoControllerReload",
	ActivateWhenTextboxFocused = false,
	Triggers = {
		Enum.KeyCode.R
	}
}

function AmmoController:Init(data)
end

function AmmoController:CanUseAmmo()
	return self.data.ammoCount > 0 and not self.data.isReloading
end

function AmmoController:Equip()
	HUD:ShowAmmoCounter(self.data.ammoCount, self.data.maxAmmo)
	
	self:AddTemp(self:_listenToChange("ammoCount", function(ammoCount)
		if not self.data.isReloadiing then
			HUD:ShowAmmoCounter(ammoCount, self.data.maxAmmo)
		end
	end))
	
	if self:GetAttribute("UseDefaultReload") then
		self:AddTemp(UserActionManager.bindTo("AmmoControllerReload", function(input : InputObject)
			if input.UserInputState ~= Enum.UserInputState.Begin then
				return
			end
			
			self.sendToServerAsync(self.id, "Reload")
		end))
	end
	
	self:AddTemp(self:_listenToChange("isReloading", function(isReloading)
		if isReloading then
			HUD:ShowAmmoCounter("...", self.data.maxAmmo)
		else
			HUD:ShowAmmoCounter(self.data.ammoCount, self.data.maxAmmo)
		end
	end))
end

function AmmoController:Unequip()
	HUD:HideAmmoCounter()
end

return AmmoController
