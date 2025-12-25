local Client = game.ReplicatedStorage.Client

local CharacterManager = require(game.ReplicatedStorage.Client.Character.CharacterManager)
local UserProfileManager = require(game.ReplicatedStorage.Client.User.UserProfileManager)
local WalkSpeedMapping = require(game.ReplicatedStorage.Common.Configuration.PlayerAbilityConfiguration.WalkSpeedMapping)
local JumpHeightMapping = require(game.ReplicatedStorage.Common.Configuration.PlayerAbilityConfiguration.JumpHeightMapping)
local PlayerStatusEffectsHandler = require(Client.Game.PlayerStatusEffectsHandler)
local ShockedDebuff = require(PlayerStatusEffectsHandler.StatusEffectTypes.ShockedDebuff)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GlideDataTypes = require(ReplicatedStorage.Common.Game.GlideSystem.GlideDataTypes)
local GlideState = require(ReplicatedStorage.Common.Game.GlideSystem.GlideState)
local LocalPlayer = Players.LocalPlayer
local LocalUserIDString = `{LocalPlayer.UserId}`

local CharacterMovementAbilityHandler = {}
CharacterMovementAbilityHandler.immobile = false
CharacterMovementAbilityHandler.invisible = false

local function map(alpha, a, b, x, y)
	return x + (y-x) * ((alpha-a)/b)
end

UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
	local data = profile.Data
	
	-- Define the character modifier function (CineLib-style)
	local function characterMovementModifier(characterChanges, character, dt)
		local glider : GlideDataTypes.Glider = GlideState.Data.Gliders[LocalUserIDString]
		local humanoid : Humanoid = character:FindFirstChildOfClass("Humanoid")
		
		if humanoid then
			local walkspeed = map(data.ability_levels.speed, 0, 100, WalkSpeedMapping.MinWalkSpeed, WalkSpeedMapping.MaxWalkSpeed)
			local jumpHeight = map(data.ability_levels.jump, 0, 100, JumpHeightMapping.MinJumpHeight, JumpHeightMapping.MaxJumpHeight)
			
			if PlayerStatusEffectsHandler.getStatusEffectInstance(LocalPlayer, ShockedDebuff) then
				walkspeed = WalkSpeedMapping.MinWalkSpeed
				jumpHeight = JumpHeightMapping.MinJumpHeight
			end
			
			if CharacterMovementAbilityHandler.immobile then
				walkspeed = 0
				jumpHeight = 0
			end
			
			-- Apply humanoid properties to the changes table
			if not characterChanges.HumanoidProperties then
				characterChanges.HumanoidProperties = {}
			end
			
			characterChanges.HumanoidProperties.WalkSpeed = walkspeed
			characterChanges.HumanoidProperties.JumpHeight = jumpHeight
			characterChanges.HumanoidProperties.AutoRotate = true
			characterChanges.HumanoidProperties.PlatformStand = false
		end
		
		-- Handle invisibility through transparency
		if CharacterMovementAbilityHandler.invisible then
			for _, part in character:GetDescendants() do
				if part:IsA("BasePart") then
					part.LocalTransparencyModifier = 1
				end
			end
		else
			for _, part in character:GetDescendants() do
				if part:IsA("BasePart") then
					part.LocalTransparencyModifier = 0
				end
			end
		end
	end
	
	-- Add the modifier using CineLib-style format "modifierID@priority"
	CharacterManager.addModifier("DefaultCharacterMovement@1", characterMovementModifier)
end)

return CharacterMovementAbilityHandler
