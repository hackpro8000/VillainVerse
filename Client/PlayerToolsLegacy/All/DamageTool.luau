-- CLIENT!
local Client = game.ReplicatedStorage.Client

local DestructibleObject = require(Client.Components.DestructibleObject)
local ToolInput = require(Client.PlayerToolsLegacy.ToolInput)
local ToolRegistry = require(Client.PlayerToolsLegacy.ToolRegistry)
local UserMouse = require(Client.User.UserMouse)

local DamageTool = {
	ToolType = "DamageTool"
}

function DamageTool:Equipped()
	self.tempCleanup:Add(ToolInput.bindToPrimary(function(input : InputObject)
		if input.UserInputState.Name ~= "Begin" then
			return
		end
		
		local destructibleObject = DestructibleObject.fromMouseTarget()

		if destructibleObject then
			self:DamageDestructibleObject(destructibleObject.instance)
		end
	end))
end

return ToolRegistry.registerToolClass(DamageTool)