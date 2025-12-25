local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DestructionDataContainer = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructionDataContainer)
local DestructionDataTypes = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructionDataTypes)
local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)

local DestructibleManager = {}

function DestructibleManager.dealDamageTo(destructibleID : string, damage : number, metadata : {}?)
	local destructible : DestructionDataTypes.Destructible = DestructionDataContainer.Data.Destructibles[destructibleID]

	assert(destructible, `Destructible {destructibleID} wasn't found!`)

	if destructible.CurrentHealth > 0 then
		DataLibReplicator.dispatch(destructibleID, damage, metadata)
		.action("DamageDestructible")
		.to("DestructionDataContainer")
		.proceed()
	end
end

return DestructibleManager
