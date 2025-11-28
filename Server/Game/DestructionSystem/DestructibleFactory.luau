local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local DestructionDataTypes = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructionDataTypes)

local DestructionFactory = {}

function DestructionFactory.createDestructible(destructible : DestructionDataTypes.Destructible) : string
	local destructibleID : string = HttpService:GenerateGUID(false)
	
	DataLibReplicator.dispatch(destructibleID, destructible)
	.action("CreateDestructible")
	.to("DestructionDataContainer")
	.proceed()
	
	return destructibleID
end

function DestructionFactory.destroyDestructible(destructibleID : string)
	DataLibReplicator.dispatch(destructibleID)
	.action("DestroyDestructible")
	.to("DestructionDataContainer")
	.proceed()
end

return DestructionFactory
