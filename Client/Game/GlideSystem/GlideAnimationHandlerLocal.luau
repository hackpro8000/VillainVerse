local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AnimationManager = require(ReplicatedStorage.Client.Character.AnimationManager)
local GlideState = require(ReplicatedStorage.Common.Game.GlideSystem.GlideState)

local LocalPlayer = Players.LocalPlayer
local LocalUserIDString = `{LocalPlayer.UserId}`

GlideState.startGlide.listen(function(gliderID: string)
    if gliderID == LocalUserIDString then
        AnimationManager.playAnimation(ReplicatedStorage.CommonResources.Animations.GlideLoop)
    end
end)

GlideState.endGlide.listen(function(gliderID: string)
    if gliderID == LocalUserIDString then
        AnimationManager.stopAnimation(ReplicatedStorage.CommonResources.Animations.GlideLoop)
    end
end)

return nil
