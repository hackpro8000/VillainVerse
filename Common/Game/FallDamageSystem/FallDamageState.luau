local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLib = require(ReplicatedStorage.TLib.DataLib)
local FallDamageDataTypes = require(script.Parent.FallDamageDataTypes)

local Actions, Data = {}, {
    Falls = {} :: {[string] : FallDamageDataTypes.Fall}
}

Actions.startFall = DataLib.Action(function(destructibleID : string, startingLocation : CFrame, timeOfFall : number)
    Data.Falls[destructibleID] = {
        StartingLocation = startingLocation,
        TimeOfFall = timeOfFall
    }
end)

Actions.endFall = DataLib.Action(function(destructibleID : string, landingLocation : CFrame)
    Data.Falls[destructibleID] = nil
end)

return DataLib.StateContainer(Actions, Data)
:SetTag("NetworkDiscriminator", "FallDamageState")
:AddToNetwork()