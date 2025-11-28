local CommonResources = game.ReplicatedStorage.CommonResources
local Server = game.ServerScriptService.Server

local XrayGogglesAccessory = CommonResources.Prefabs.Accessories.XrayGoggles

-- SERVER!
local ToolRegistry = require(Server.PlayerToolsLegacy.ToolRegistry)

local XrayGoggles = {
	ToolType = "XrayGoggles",
	Client = {}
}

function XrayGoggles:Construct()
	self.accessory = self.trove:Add((function()
		local accessory = XrayGogglesAccessory:Clone()
		accessory.Parent = self.player.Character
		
		return accessory
	end)())
end

return ToolRegistry.registerToolClass(XrayGoggles)