local Server = game.ServerScriptService.Server

-- SERVER!
local DestructibleObject = require(game.ServerScriptService.Server.Components.DestructibleObject)
local ToolRegistry = require(Server.PlayerToolsLegacy.ToolRegistry)

local TeleportationGun = {
	ToolType = "TeleportationGun",
	Client = {}
}

return ToolRegistry.registerToolClass(TeleportationGun)