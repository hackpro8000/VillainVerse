local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AllBackpacks = require(ReplicatedStorage.Common.Configuration.BackpackConfiguration.AllBackpacks)
local PlayerProfileDataTypes = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataTypes)
local DataLib = require(ReplicatedStorage.TLib.DataLib)
local DataLibTypes = require(ReplicatedStorage.TLib.DataLib.DataLibTypes)

local Actions : DataLibTypes.ActionObject<PlayerProfileDataTypes.Base> = {}

function Actions:ClaimFreeLuckySpin(userIDString : string, unix : number)
    assert(userIDString, "Parameter `userIDString` cannot be nil!")
    assert(self.Data.PlayerProfiles[userIDString], `Profile {userIDString} not found!`)

    self:DoAction("ChangeShallowValue", userIDString, "free_lucky_spin_claimed_on", unix)
end

function Actions:UseLuckySpin(userIDString : string)
    assert(userIDString, "Parameter `userIDString` cannot be nil!")

    local profile = assert(self.Data.PlayerProfiles[userIDString], `Profile {userIDString} not found!`)

    self:DoAction("IncrementShallowValue", userIDString, "money", profile.money_in_backpack)
    self:DoAction("ChangeShallowValue", userIDString, "money_in_backpack", 0)
end

return Actions
