-- SERVER!
local Server = game.ServerScriptService.Server
local CommonPackages = game.ReplicatedStorage.Packages

local Loader = require(CommonPackages.Loader)
local ToolRegistry = require(Server.PlayerToolsLegacy.ToolRegistry)

local WeaponTypes = Loader.LoadChildren(script)
local Weapon = {
	ToolType = "Weapon",
	Client = {}
}

function Weapon:__callExtensionMethod(name, ...)
	local weaponTypeName = self.toolInstance:GetAttribute("WeaponType")
	local weaponTypeExtension = WeaponTypes[weaponTypeName]

	if not weaponTypeExtension then
		return
	end

	if weaponTypeExtension[name] then
		weaponTypeExtension[name](self, ...)
	end
end

function Weapon:__callExtensionClientMethod(name, ...)
	local weaponTypeName = self.toolInstance:GetAttribute("WeaponType")
	local weaponTypeExtension = WeaponTypes[weaponTypeName]

	if not weaponTypeExtension then
		return
	end
	
	if not weaponTypeExtension.Client then
		return
	end

	if weaponTypeExtension.Client[name] then
		weaponTypeExtension.Client[name](self, ...)
	end
end

function Weapon:GetAttribute(...)
	return self.toolInstance:GetAttribute(...)
end

function Weapon:Equipped()
	local weaponTypeName = self.toolInstance:GetAttribute("WeaponType")
	local weaponTypeExtension = WeaponTypes[weaponTypeName]

	if not weaponTypeExtension then
		return
	end

	if weaponTypeExtension.Equipped then
		weaponTypeExtension.Equipped(self)
	end
end

function Weapon:Unequipped()
	local weaponTypeName = self.toolInstance:GetAttribute("WeaponType")
	local weaponTypeExtension = WeaponTypes[weaponTypeName]
	
	if not weaponTypeExtension then
		return
	end
	
	if weaponTypeExtension.Unequipped then
		weaponTypeExtension.Unequipped(self)
	end
end

function Weapon.Client:CallServerMethod(methodName,...)
	self:__callExtensionClientMethod(methodName,...)
end

return ToolRegistry.registerToolClass(Weapon)