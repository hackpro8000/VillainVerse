local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLib = require(ReplicatedStorage.TLib.DataLib)
local DataLibTypes = require(ReplicatedStorage.TLib.DataLib.DataLibTypes)
local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local PlayerGlideDataTypes = require(script.Parent.PlayerGlideDataTypes)
local TimeLib = require(ReplicatedStorage.TLib.TimeLib)

local Data = {
	PhysicalCapabilities = {} :: {[string] : PlayerGlideDataTypes.PhysicalCapabilities}
}
local PlayerGlideDataContainer : DataLibTypes.DataContainer<typeof(Data)> = DataLib.DataContainer(Data)
local Actions = {} :: DataLibTypes.ActionObject<typeof(Data)>

function Actions:UpdateUser(userIDString : string, physicalCapabilities : PlayerGlideDataTypes.PhysicalCapabilities)
	self:Set(
		DataLib.Path("PhysicalCapabilities", userIDString),
		physicalCapabilities
	)
end

function Actions:AddUser(userIDString : string, physicalCapabilities : PlayerGlideDataTypes.PhysicalCapabilities)
	self:DoActionRaw("UpdateUser", userIDString, physicalCapabilities)
end

function Actions:RemoveUser(userIDString : string)
	self:Set(
		DataLib.Path("PhysicalCapabilities", userIDString),
		nil
	)
end

PlayerGlideDataContainer:SetActionsFromObject(Actions)
DataLibReplicator.addDataContainer("PlayerGlideDataContainer", PlayerGlideDataContainer)
return PlayerGlideDataContainer