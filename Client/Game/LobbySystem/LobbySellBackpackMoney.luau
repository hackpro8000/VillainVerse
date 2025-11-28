local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BeamCircleEvents = require(ReplicatedStorage.Client.Game.BeamCircleSystem.BeamCircleEvents)
local NetLibClient = require(ReplicatedStorage.TLib.NetLib.NetLibClient)

local RE_SellBackpackMoney = NetLibClient.RemoteEvent("SellBackpackMoney")

BeamCircleEvents.OnLocalPlayerEntered:Connect(function(beamCircleInstance : Instance)
    if not beamCircleInstance:HasTag("SellBeam") then
        return
    end
    
    RE_SellBackpackMoney:FireServer()
end)

return nil
