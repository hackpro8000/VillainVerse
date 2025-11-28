local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AllBackpacks = require(ReplicatedStorage.Common.Configuration.BackpackConfiguration.AllBackpacks)
local PlayerProfileDataTypes = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataTypes)
local DataLib = require(ReplicatedStorage.TLib.DataLib)
local DataLibTypes = require(ReplicatedStorage.TLib.DataLib.DataLibTypes)

local Actions : DataLibTypes.ActionObject<PlayerProfileDataTypes.Base> = {}

function Actions:FillBackpack(userIDString : string, amount : number)
    assert(userIDString, "Parameter `userIDString` cannot be nil!")
    assert(amount, "Parameter `amount` cannot be nil!")

    local profile = assert(self.Data.PlayerProfiles[userIDString], `Profile {userIDString} not found!`)
	local backpackConf = AllBackpacks[profile.equipped_backpack]

    self:DoAction("ChangeShallowValue", userIDString, "money_in_backpack", math.clamp(profile.money_in_backpack + amount, 0, backpackConf.Capacity))
end

function Actions:SellBackpackMoney(userIDString : string)
    assert(userIDString, "Parameter `userIDString` cannot be nil!")

    local profile = assert(self.Data.PlayerProfiles[userIDString], `Profile {userIDString} not found!`)

    self:DoAction("IncrementShallowValue", userIDString, "money", profile.money_in_backpack)
    self:DoAction("ChangeShallowValue", userIDString, "money_in_backpack", 0)
end

return Actions
