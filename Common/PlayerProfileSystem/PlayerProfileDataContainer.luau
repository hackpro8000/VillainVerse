local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerProfileDataTypes = require(script.Parent.PlayerProfileDataTypes)
local DataLib = require(ReplicatedStorage.TLib.DataLib)
local DataLibTypes = require(ReplicatedStorage.TLib.DataLib.DataLibTypes)
local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local ModuleLib = require(ReplicatedStorage.TLib.ModuleLib)

local Data = {
	PlayerProfiles = {} :: {[string] : PlayerProfileDataTypes.PlayerProfile}
}
local PlayerProfileDataContainer : DataLibTypes.DataContainer<PlayerProfileDataTypes.Base> = DataLib.DataContainer(Data)

for _, moduleScript in script.Parent.PlayerProfileActionObjects:GetChildren() do
    local actionObject : DataLibTypes.ActionObject<PlayerProfileDataTypes.Base> = require(moduleScript)

    PlayerProfileDataContainer:SetActionsFromObject(actionObject)
end

for _, moduleScript in script.Parent.PlayerProfileStateContainers:GetChildren() do
    task.defer(require, moduleScript)
end

DataLibReplicator.addDataContainer("PlayerProfileDataContainer", PlayerProfileDataContainer)
return PlayerProfileDataContainer