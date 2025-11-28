local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerProfileDataContainer = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataContainer)
local PlayerProfileDataTypes = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataTypes)
local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local PromiseLib = require(ReplicatedStorage.TLib.PromiseLib)
local PromiseLibTypes = require(ReplicatedStorage.TLib.PromiseLib.PromiseLibTypes)

local PlayerProfile = {}

function PlayerProfile:Dispatch(actionName : string, ...)
    DataLibReplicator.dispatch(...)
    .action(actionName)
    .to("PlayerProfileDataContainer")
    .proceed()
end

function PlayerProfile.add(userIDString : string, playerProfile : PlayerProfileDataTypes.PlayerProfile)
    DataLibReplicator.dispatch(userIDString, playerProfile)
    .action("AddProfile")
    .to("PlayerProfileDataContainer")
    .proceed()
end

function PlayerProfile.remove(userIDString : string)
    DataLibReplicator.dispatch(userIDString)
    .action("RemoveProfile")
    .to("PlayerProfileDataContainer")
    .proceed()
end

return PlayerProfile
