local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLib = require(ReplicatedStorage.TLib.DataLib)
local DataLibTypes = require(ReplicatedStorage.TLib.DataLib.DataLibTypes)
local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local DestructibleStructureDataTypes = require(script.Parent.DestructibleStructureDataTypes)
local TimeLib = require(ReplicatedStorage.TLib.TimeLib)

local Data = {
	DestructibleStructures = {} :: {[string] : DestructibleStructureDataTypes.DestructibleStructure}
}
local DestructionDataContainer : DataLibTypes.DataContainer<typeof(Data)> = DataLib.DataContainer(Data)
local Actions = {} :: DataLibTypes.ActionObject<typeof(Data)>

function Actions:Create(destructibleID : string, destructibleStructure : DestructibleStructureDataTypes.DestructibleStructure)
	assert(destructibleID, "Parameter `destructibleID` cannot be nil!")
	assert(destructibleStructure, "Parameter `destructibleStructure` cannot be nil!")
	
	self:Set(
		DataLib.Path("DestructibleStructures", destructibleID),
		destructibleStructure
	)
end

function Actions:Destroy(destructibleID : string)
	assert(destructibleID, "Parameter `destructibleID` cannot be nil!")
	
	self:Set(
		DataLib.Path("DestructibleStructures", destructibleID),
		nil
	)
end

DestructionDataContainer:SetActionsFromObject(Actions)
DataLibReplicator.addDataContainer("DestructionDataContainer", DestructionDataContainer)

return DestructionDataContainer