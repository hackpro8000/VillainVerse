local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AllBackpacks = require(ReplicatedStorage.Common.Configuration.BackpackConfiguration.AllBackpacks)
local PlayerProfileDataTypes = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataTypes)
local DataLib = require(ReplicatedStorage.TLib.DataLib)
local DataLibTypes = require(ReplicatedStorage.TLib.DataLib.DataLibTypes)

local Actions : DataLibTypes.ActionObject<PlayerProfileDataTypes.Base> = {}

function Actions:CompleteTutorial(userIDString : string)
    assert(userIDString, "Parameter `userIDString` cannot be nil!")
    assert(self.Data.PlayerProfiles[userIDString], `Profile {userIDString} not found!`)

    self:DoAction("ChangeShallowValue", userIDString, "should_take_tutorial", false)
end

return Actions
