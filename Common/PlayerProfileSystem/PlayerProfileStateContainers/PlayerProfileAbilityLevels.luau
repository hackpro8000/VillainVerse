local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerProfileDataContainer = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataContainer)
local DataLib = require(ReplicatedStorage.TLib.DataLib)

local Actions, Data = {}, PlayerProfileDataContainer.Data

Actions.purchaseLevel = DataLib.Action(function(userIDString : string, ability : string, cost : number)
    PlayerProfileDataContainer:DoAction("IncrementShallowValue", userIDString, "money", -cost)
    Actions.addLevel(userIDString, ability, 1)
end)

Actions.addLevel = DataLib.Action(function(userIDString : string, ability : string, amount : number)
    assert(userIDString, "No user ID provided!")

    local profile = assert(Data.PlayerProfiles[userIDString], `Profile {userIDString} not found!`)

    profile.ability_levels[ability] += amount
end)

Actions.subLevel = DataLib.Action(function(userIDString : string, ability : string, amount : number)
    assert(userIDString, "No user ID provided!")
    
    local profile = assert(Data.PlayerProfiles[userIDString], `Profile {userIDString} not found!`)

    profile.ability_levels[ability] -= amount
end)

return DataLib.StateContainer(Actions, Data)
:SetTag("NetworkDiscriminator", "PlayerProfileAbilityLevels")
:AddToNetwork()
