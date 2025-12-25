local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local CharacterManager = require(ReplicatedStorage.Client.Character.CharacterManager)
local GlideConfig = require(ReplicatedStorage.Common.Configuration.GlideConfiguration.GlideConfig)
local GlideState = require(ReplicatedStorage.Common.Game.GlideSystem.GlideState)
local PlayerProfileDataContainer = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataContainer)
local PlayerProfileHelper = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileHelper)
local PlayerProfileAbilityLevels = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileStateContainers.PlayerProfileAbilityLevels)
local CleanerLib = require(ReplicatedStorage.TLib.CleanerLib)
local DataLib = require(ReplicatedStorage.TLib.DataLib)

local LocalPlayer = Players.LocalPlayer
local LocalUserIDString = `{LocalPlayer.UserId}`

local function map(x, m0, n0, m1, n1)
    return m1 + (n1 - m1) * ((x-m0)/(n0-m0))
end

local function startPhysics()
    local bodyVelocity = Instance.new("BodyVelocity")
    local bodyGyro = Instance.new("BodyGyro")
    
    bodyVelocity.MaxForce = Vector3.one * math.huge
    
    bodyGyro.MaxTorque = Vector3.one * math.huge
    bodyGyro.P = 500
    bodyGyro.D = 50
    
    local cleaner = CleanerLib.Cleaner()
    cleaner:Add(bodyVelocity)
    cleaner:Add(bodyGyro)
    
    -- Define the character modifier function (CineLib-style)
    local function glidePhysicsModifier(characterChanges, character, dt)
        local profile = PlayerProfileHelper.getPlayerProfile(LocalPlayer)
        local humanoid : Humanoid = character.Humanoid
        local cameraCF : CFrame = workspace.CurrentCamera.CFrame
        
        local fallSpeed = map(profile.ability_levels.glide, 0, 100, GlideConfig.MinFallSpeed, GlideConfig.MaxFallSpeed)
        local horizontalSpeed = map(profile.ability_levels.glide, 0, 100, GlideConfig.MinHorizontalSpeed, GlideConfig.MaxHorizontalSpeed)
        
        local moveDirection = humanoid.MoveDirection
        local downwardsVelocity = Vector3.yAxis * -fallSpeed
        local directionalVelocity = moveDirection * horizontalSpeed
        
        bodyGyro.CFrame = cameraCF
        bodyVelocity.Velocity = downwardsVelocity + directionalVelocity
        
        bodyVelocity.Parent = humanoid.RootPart
        bodyGyro.Parent = humanoid.RootPart
        
        -- Apply humanoid properties to the changes table
        if not characterChanges.HumanoidProperties then
            characterChanges.HumanoidProperties = {}
        end
        
        characterChanges.HumanoidProperties.PlatformStand = true
    end
    
    -- Add the modifier using CineLib-style format "modifierID@priority"
    local modifier = CharacterManager.addModifier("GlidePhysics@4", glidePhysicsModifier)
    modifier.Cleanup = cleaner
end

local function endPhysics()
    CharacterManager.removeModifier("GlidePhysics")
end

GlideState.startGlide.listen(function(gliderID: string)
    if gliderID == LocalUserIDString then
        print("start")
        startPhysics()
    end
end)

GlideState.endGlide.listen(function(gliderID: string)
    if gliderID == LocalUserIDString then
        print("end")
        endPhysics()
    end
end)

PlayerProfileAbilityLevels.addLevel.listen(function(userIDString: string)
    if userIDString ~= LocalUserIDString then
        return
    end
end)

return nil