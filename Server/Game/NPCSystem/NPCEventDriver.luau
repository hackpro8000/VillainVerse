local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DestructionDataContainer = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructionDataContainer)
local DestructionEvents = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructionEvents)
local NPCDataContainer = require(ReplicatedStorage.Common.Game.NPCSystem.NPCDataContainer)
local NPCEvents = require(ReplicatedStorage.Common.Game.NPCSystem.NPCEvents)

DestructionEvents.DestructibleDamaged:Connect(function(destructibleID: string, damage: number, metadata : {}?)
	if NPCDataContainer.Data.NPCs[destructibleID] == nil then
		return
	end

	NPCEvents.NPCDamaged:Fire(destructibleID, damage, metadata)
end)

DestructionEvents.DestructibleHealed:Connect(function(destructibleID: string, damage: number, metadata : {}?)
	if NPCDataContainer.Data.NPCs[destructibleID] == nil then
		return
	end

	NPCEvents.NPCHealed:Fire(destructibleID, damage, metadata)
end)

return nil
