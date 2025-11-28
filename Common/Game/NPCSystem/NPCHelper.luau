local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DestructibleHelper = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructibleHelper)
local NPCDataContainer = require(ReplicatedStorage.Common.Game.NPCSystem.NPCDataContainer)

local NPCHelper = {}

function NPCHelper.getFromDescendant(descendant : Instance) : string?
	local destructibleID : string? = DestructibleHelper.getFromDescendant(descendant)
	
	if destructibleID and NPCDataContainer.Data.NPCs[destructibleID] then
		return destructibleID
	end
end

function NPCHelper.getFromInstance(instance : Instance) : string?
	local destructibleID : string? = DestructibleHelper.getFromInstance(instance)
	
	if destructibleID and NPCDataContainer.Data.NPCs[destructibleID] then
		return destructibleID
	end
end

return NPCHelper
