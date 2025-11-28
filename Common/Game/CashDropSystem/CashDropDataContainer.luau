local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLib = require(ReplicatedStorage.TLib.DataLib)
local DataLibTypes = require(ReplicatedStorage.TLib.DataLib.DataLibTypes)
local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local CashDropDataTypes = require(script.Parent.CashDropDataTypes)
local TimeLib = require(ReplicatedStorage.TLib.TimeLib)

local Data = {
	Collection = {} :: {[string] : CashDropDataTypes.CashDrop}
}
local CashDropDataContainer : DataLibTypes.DataContainer<typeof(Data)> = DataLib.DataContainer(Data)
local Actions = {} :: DataLibTypes.ActionObject<typeof(Data)>

function Actions:CreateCashDrop(cashDropID : string, cashDrop : CashDropDataTypes.CashDrop)
	assert(cashDropID, "Parameter `cashDropID` must not be nil!")
	assert(cashDrop, "Parameter `cashDrop` must not be nil!")
	
	self:Set(
		DataLib.Path("Collection", cashDropID),
		cashDrop
	)
end

function Actions:DestroyCashDrop(cashDropID : string)
	assert(cashDropID, "Parameter `cashDropID` must not be nil!")
	
	self:Set(
		DataLib.Path("Collection", cashDropID),
		nil
	)
end

CashDropDataContainer:SetActionsFromObject(Actions)
DataLibReplicator.addDataContainer("CashDropDataContainer", CashDropDataContainer)

return CashDropDataContainer