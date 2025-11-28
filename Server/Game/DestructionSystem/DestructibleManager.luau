local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)

local DestructibleManager = {}

function DestructibleManager.dealDamageTo(destructibleID : string, damage : number, metadata : {}?)
	DataLibReplicator.dispatch(destructibleID, damage, metadata)
	.action("DamageDestructible")
	.to("DestructionDataContainer")
	.proceed()
end

return DestructibleManager
