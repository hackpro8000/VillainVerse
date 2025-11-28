local ToolComponent = require("../ToolComponent")

local AmmoController = ToolComponent("AmmoController")

function AmmoController:Init(data)
	data.maxAmmo = self:GetAttribute("MaxAmmo") or 100
	data.ammoCount = self:GetAttribute("StartingAmmo") or data.maxAmmo
	data.reloadSize = self:GetAttribute("ReloadSize") or data.maxAmmo
	data.reloadTime = self:GetAttribute("ReloadTime") or 0
	data.isReloading = false
end

function AmmoController:CanUseAmmo()
	return self.data.ammoCount > 0 and not self.data.isReloading
end

function AmmoController:SetAmmo(amount)
	self:_setValue("ammoCount", amount or self.data.maxAmmo)
end

function AmmoController:UseAmmo(amount)
	if self.data.ammoCount > 0 then
		self:_setValue("ammoCount", self.data.ammoCount - amount or 1)
	end
end

function AmmoController.fromClient:Reload()
	if self.isReloading then
		return false
	end
	
	self:_setValue("isReloading", true)
	
	task.wait(self.data.reloadTime)
	
	self:_setValue("ammoCount", self.data.reloadSize)
	self:_setValue("isReloading", false)
end

return AmmoController
