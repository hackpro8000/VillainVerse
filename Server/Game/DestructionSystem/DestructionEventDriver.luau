local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DestructionEvents = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructionEvents)
local DestructionDataContainer = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructionDataContainer)

DestructionDataContainer:OnActionDone("DamageDestructible", function(destructibleID : string, damage : number, metadata : {}?)
	DestructionEvents.DestructibleDamaged:Fire(destructibleID, damage, metadata)
end)

DestructionDataContainer:OnActionDone("HealDestructible", function(destructibleID : string, health : number, metadata : {}?)
	DestructionEvents.DestructibleHealed:Fire(destructibleID, health, metadata)
end)

DestructionDataContainer:OnActionDone("CreateDestructible", function(destructibleID : string)
	DestructionEvents.DestructibleAdded:Fire(destructibleID)
end)

DestructionDataContainer:BeforeActionDone("DestroyDestructible", function(destructibleID : string)
	DestructionEvents.DestructibleRemoving:Fire(destructibleID)
end)

return nil
