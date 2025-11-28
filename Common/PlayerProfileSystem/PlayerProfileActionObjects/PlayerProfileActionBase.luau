local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerProfileDataTypes = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataTypes)
local DataLib = require(ReplicatedStorage.TLib.DataLib)
local DataLibTypes = require(ReplicatedStorage.TLib.DataLib.DataLibTypes)

local Actions : DataLibTypes.ActionObject<PlayerProfileDataTypes.Base> = {}

function Actions:AddProfile(userIDString : string, playerProfile : PlayerProfileDataTypes.PlayerProfile)
    assert(userIDString, "Parameter `userIDString` cannot be nil!")
    assert(playerProfile, "Parameter `playerProfile` cannot be nil!")

    self:Set(
        DataLib.Path("PlayerProfiles", userIDString),
        playerProfile
    )
end

function Actions:RemoveProfile(userIDString : string)
    assert(userIDString, "Parameter `userIDString` cannot be nil!")

    self:Set(
        DataLib.Path("PlayerProfiles", userIDString),
        nil
    )
end

function Actions:ChangeShallowValue(userIDString : string, valueName : string, value : any)
    assert(userIDString, "Parameter `userIDString` cannot be nil!")
    assert(valueName, "Parameter `valueName` cannot be nil!")
    assert(self.Data.PlayerProfiles[userIDString], `Player profile for user ID {userIDString} was not found!`)

    self:Set(
        DataLib.Path("PlayerProfiles", userIDString, valueName),
        value
    )
end

function Actions:IncrementShallowValue(userIDString : string, valueName : string, amount : number)
    assert(userIDString, "Parameter `userIDString` cannot be nil!")
    assert(valueName, "Parameter `valueName` cannot be nil!")
    assert(amount, "Parameter `amount` cannot be nil!")
    assert(self.Data.PlayerProfiles[userIDString], `Player profile for user ID {userIDString} was not found!`)

    local oldValue = self.Data.PlayerProfiles[userIDString][valueName] or 0

    self:DoAction("ChangeShallowValue", userIDString, valueName, oldValue + amount)
end

return Actions
