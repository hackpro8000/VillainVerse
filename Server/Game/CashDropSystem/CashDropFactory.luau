local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local CashDropDataTypes = require(ReplicatedStorage.Common.Game.CashDropSystem.CashDropDataTypes)

local CashDropFactory = {}

function CashDropFactory.createCashDrop(cashDrop : CashDropDataTypes.CashDrop) : string
	local cashDropID : string = HttpService:GenerateGUID(false)
	
	DataLibReplicator.dispatch(cashDropID, cashDrop)
	.action("CreateCashDrop")
	.to("CashDropDataContainer")
	.proceed()
	
	return cashDropID
end

function CashDropFactory.destroyCashDrop(cashDropID : string)
	DataLibReplicator.dispatch(cashDropID)
	.action("DestroyCashDrop")
	.to("CashDropDataContainer")
	.proceed()
end

return CashDropFactory
