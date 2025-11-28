local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local DestructionDataContainer = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructionDataContainer)
local NPCManager = require(ServerScriptService.Server.Game.NPCSystem.NPCManager)
local NPCDataTypes = require(ReplicatedStorage.Common.Game.NPCSystem.NPCDataTypes)
local NPCDataContainer = require(ReplicatedStorage.Common.Game.NPCSystem.NPCDataContainer)
local StreamingLib = require(ReplicatedStorage.TLib.StreamingLib)

local function CheckDestructibleExists(destructibleID : string)
	local destructible = DestructionDataContainer.Data.Destructibles[destructibleID]
	
	if destructible ~= nil then
		return true
	else
		return false
	end
end

local function CheckInstanceExists(destructibleID : string, npc : NPCDataTypes.NPC)
	local instance = StreamingLib.getInstance(npc.InstanceStreamableID)
	
	if instance ~= nil then
		return true
	else
		return false
	end
end

RunService.Heartbeat:Connect(function()
	for destructibleID : string, npc : NPCDataTypes.NPC in NPCDataContainer.Data.NPCs do
		local isGood = 
			CheckDestructibleExists(destructibleID) and
			CheckInstanceExists(destructibleID, npc)
		
		if isGood then
			continue
		else
			NPCManager.destroyNPC(destructibleID)
		end
	end
end)

return nil
