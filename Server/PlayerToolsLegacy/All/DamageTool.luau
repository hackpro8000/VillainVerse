local Server = game.ServerScriptService.Server

-- SERVER!
local DestructibleObject = require(game.ServerScriptService.Server.Components.DestructibleObject)
local ToolRegistry = require(Server.PlayerToolsLegacy.ToolRegistry)

local DamageTool = {
	ToolType = "DamageTool",
	Client = {}
}

function DamageTool.Client:DamageDestructibleObject(instance)
	local destructibleObject = instance and DestructibleObject.getFromInstance(instance)
	
	if destructibleObject then
		destructibleObject:TakeDamage(instance:GetAttribute("MaxHealth") * 0.25)
	end
end

return ToolRegistry.registerToolClass(DamageTool)