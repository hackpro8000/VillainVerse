local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DestructionDataContainer = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructionDataContainer)
local NPCDataContainer = require(ReplicatedStorage.Common.Game.NPCSystem.NPCDataContainer)
local NPCManager = require(script.Parent.NPCManager)
local NPCEvents = require(ReplicatedStorage.Common.Game.NPCSystem.NPCEvents)
local NPCDataTypes = require(ReplicatedStorage.Common.Game.NPCSystem.NPCDataTypes)
local Startup = require(ReplicatedStorage.Common.Startup)

Startup.RegStart(function()
	NPCEvents.NPCDamaged:Connect(function(destructibleID : string, damage : number)
		local npc : NPCDataTypes.NPC = NPCDataContainer.Data.NPCs[destructibleID]
		local destructible = DestructionDataContainer.Data.Destructibles[destructibleID]

		if destructible and destructible.CurrentHealth <= 0 then
			NPCManager.destroyNPC(destructibleID)
		end
	end)
end)

return nil
