local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local DestructibleFactory = require(ServerScriptService.Server.Game.DestructionSystem.DestructibleFactory)
local StreamingLib = require(ReplicatedStorage.TLib.StreamingLib)
local Startup = require(ReplicatedStorage.Common.Startup)

local function onAdded(instance : Instance)
	local destructibleID : string = DestructibleFactory.createDestructible({
		MaximumHealth = instance:GetAttribute("MaximumHealth"),
		CurrentHealth = instance:GetAttribute("MaximumHealth"),
		CashReward = instance:GetAttribute("CashReward")
	})
	
	instance:SetAttribute("DestructibleID", destructibleID)
end

local function onRemoved(instance : Instance)
	local destructibleID = instance:GetAttribute("DestructibleID")
	
	if destructibleID then
		DestructibleFactory.destroyDestructible(destructibleID)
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
