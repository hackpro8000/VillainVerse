local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerProfileDataTypes = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataTypes)
local DataLib = require(ReplicatedStorage.TLib.DataLib)
local DataLibTypes = require(ReplicatedStorage.TLib.DataLib.DataLibTypes)

local Actions : DataLibTypes.ActionObject<PlayerProfileDataTypes.Base> = {}

--[[
    (ASSUMING THE PURCHASE WAS VALID AND THE PLAYER HAD ENOUGH MONEY!!)
]]
function Actions:PurchaseWeapon(userIDString : string, weaponName : string, cost : number?)
    assert(userIDString, "Parameter `userIDString` cannot be nil!")
    assert(weaponName, "Parameter `weaponName` cannot be nil!")

    self:DoAction("IncrementShallowValue", userIDString, "money", -cost or 0)
    self:Set(
        DataLib.Path("PlayerProfiles", userIDString, "owned_weapons", weaponName),
        true
    )
end

return Actions
