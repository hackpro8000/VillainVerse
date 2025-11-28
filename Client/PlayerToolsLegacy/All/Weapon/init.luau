-- CLIENT!
local Client = game.ReplicatedStorage.Client
local CommonPackages = game.ReplicatedStorage.Packages

local Loader = require(CommonPackages.Loader)
local ToolInput = require("../ToolInput")
local ToolRegistry = require("../ToolRegistry")

local WeaponTypes = Loader.LoadChildren(script)
local Weapon = {
	ToolType = "Weapon"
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

function Weapon:GetAttribute(...)
	return self.toolInstance:GetAttribute(...)
end

function Weapon:Construct()
	self:__callExtensionMethod("Construct")
end

function Weapon:Equipped()
	self:__callExtensionMethod("Equipped")
end

function Weapon:Unequipped()
	self:__callExtensionMethod("Unequipped")
end

return ToolRegistry.registerToolClass(Weapon)