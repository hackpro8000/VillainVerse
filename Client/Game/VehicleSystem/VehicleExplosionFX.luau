local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Vehicle = require(ReplicatedStorage.Client.Components.Vehicle)
local AudioAssets = require(ReplicatedStorage.Common.AudioSystem.AudioAssets)
local AudioManager = require(ReplicatedStorage.Common.AudioSystem.AudioManager)
local DestructionDataContainer = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructionDataContainer)
local DestructionDataTypes = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructionDataTypes)
local DestructionEvents = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructionEvents)
local StreamingLib = require(ReplicatedStorage.TLib.StreamingLib)

--[[
    Imagine using that buggy outdated vehicle system, it doesn't even support instance streaming!
    It is extremely unoptimized, causing fps drops, increased network load, among other things!
    It isn't even picked up by intellisense!
]]
local function PlayFX(vehicle : unknown)
    local vehicleInstance = vehicle.instance
    local vehicleCFrame = vehicle:GetPivot()
    local vfxAdornee = ReplicatedStorage.CommonResources.Prefabs.VFX.VehicleExplosion:Clone()

    AudioManager.playAtPosition(AudioAssets.Explosions.CarExplosion, vehicleCFrame.Position)

    vfxAdornee.CFrame = vehicleCFrame
    vfxAdornee.Anchored = true
    vfxAdornee.CanCollide = false
    vfxAdornee.CanQuery = false
    vfxAdornee.CanTouch = false
    vfxAdornee.Parent = vehicleInstance

    for _, particleEmitter : ParticleEmitter in vfxAdornee:GetChildren() do
        if particleEmitter:IsA("ParticleEmitter") then
            particleEmitter:Emit(300)
        end
    end

    Debris:AddItem(vfxAdornee, 4)
end

DestructionEvents.DestructibleDamaged:Connect(function(destructibleID: string, damage: number, metadata: {  }?)
    local destructible : DestructionDataTypes.Destructible = DestructionDataContainer.Data.Destructibles[destructibleID]
    local vehicleInstance : Instance? = StreamingLib.getInstance(destructible.InstanceStreamableID)

    if vehicleInstance ~= nil then
        if vehicleInstance:HasTag("Vehicle") == false then
            return
        end

        if destructible.CurrentHealth > 0 then
            return
        end

        local vehicle = Vehicle.getFromInstance(vehicleInstance)

        if vehicle == nil then
            return
        end

        PlayFX(vehicle)
    end
end)

return nil
