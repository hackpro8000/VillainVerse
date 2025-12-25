local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DestructibleHelper = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructibleHelper)
local NetLibClient = require(ReplicatedStorage.TLib.NetLib.NetLibClient)
local FallDamageState = require(ReplicatedStorage.Common.Game.FallDamageSystem.FallDamageState)
local TimeLib = require(ReplicatedStorage.TLib.TimeLib)

local LocalPlayer = Players.LocalPlayer

local RE_FallStarted = NetLibClient.RemoteEvent("FallDamageSystem/FallStarted")
local RE_FallEnded = NetLibClient.RemoteEvent("FallDamageSystem/FallEnded")

local function onCharacterAdded(character : Model)
    local humanoid : Humanoid = character.Humanoid

    humanoid.StateChanged:Connect(function(oldState: Enum.HumanoidStateType, newState: Enum.HumanoidStateType)
        local destructibleID : string? = DestructibleHelper.getFromInstance(character)
        local fallLocation : CFrame = character:GetPivot()

        if newState == Enum.HumanoidStateType.Freefall then
            -- Start tracking the fall
            if destructibleID then
                FallDamageState.startFall(destructibleID, fallLocation, TimeLib.getTime())
                RE_FallStarted:FireServer(destructibleID, fallLocation)
            end
        elseif oldState == Enum.HumanoidStateType.Freefall and newState ~= Enum.HumanoidStateType.Landed then
            -- End tracking the fall
            if destructibleID then
                FallDamageState.endFall(destructibleID, fallLocation)
                RE_FallEnded:FireServer(destructibleID, fallLocation)
            end
        end
    end)
end

task.spawn(onCharacterAdded, LocalPlayer.Character)
LocalPlayer.CharacterAdded:Connect(onCharacterAdded)

return nil
