local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DestructibleStructureEvents = require(ReplicatedStorage.Common.Game.DestructibleStructure.DestructibleStructureEvents)
local StreamingLib = require(ReplicatedStorage.TLib.StreamingLib)
local Startup = require(ReplicatedStorage.Common.Startup)

local function onAdded(instance : Instance)
	local destructibleID = instance:GetAttribute("DestructibleID")

	if destructibleID then
		DestructibleStructureEvents.DestructibleStructureAdded:Fire(destructibleID)
	end
end

local function onRemoved(instance : Instance)
	local destructibleID = instance:GetAttribute("DestructibleID")

	if destructibleID then
		DestructibleStructureEvents.DestructibleStructureRemoving:Fire(destructibleID)
	end
end

local function onStart()
	for _, instance : Instance in CollectionService:GetTagged("DestructibleStructure") do
		task.spawn(onAdded, instance)
	end
	
	CollectionService:GetInstanceAddedSignal("DestructibleStructure"):Connect(onAdded)
	CollectionService:GetInstanceRemovedSignal("DestructibleStructure"):Connect(onRemoved)
end

Startup.RegStart(onStart)

return nil
