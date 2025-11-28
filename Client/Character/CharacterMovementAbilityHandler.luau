local Client = game.ReplicatedStorage.Client

local CharacterManager = require(game.ReplicatedStorage.Client.Character.CharacterManager)
local UserProfileManager = require(game.ReplicatedStorage.Client.User.UserProfileManager)
local WalkSpeedMapping = require(game.ReplicatedStorage.Common.Configuration.PlayerAbilityConfiguration.WalkSpeedMapping)
local JumpHeightMapping = require(game.ReplicatedStorage.Common.Configuration.PlayerAbilityConfiguration.JumpHeightMapping)
local PlayerStatusEffectsHandler = require(Client.Game.PlayerStatusEffectsHandler)
local ShockedDebuff = require(PlayerStatusEffectsHandler.StatusEffectTypes.ShockedDebuff)

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local CharacterMovementAbilityHandler = {}
CharacterMovementAbilityHandler.immobile = false
CharacterMovementAbilityHandler.invisible = false

local function map(alpha, a, b, x, y)
	return x + (y-x) * ((alpha-a)/b)
end

UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
	local data = profile.Data
	
	local function setWalkSpeed(walkspeed)
		CharacterManager.fetchCharacter(LocalPlayer):andThen(function(character)
			local humanoid = character:WaitForChild("Humanoid")
			humanoid.WalkSpeed = walkspeed
		end)
	end
	
	local function setJumpHeight(jumpHeight)
		CharacterManager.fetchCharacter(LocalPlayer):andThen(function(character)
			local humanoid = character:WaitForChild("Humanoid")
			humanoid.JumpHeight = jumpHeight
		end)
	end
	
	local modifier = CharacterManager.addModifier("DefaultCharacterMovement")
	
	function modifier:Update(dt)
		local humanoid = self.character:FindFirstChildOfClass("Humanoid")
		
		if humanoid then
			local walkspeed = map(data.ability_levels.speed, 0, 100, WalkSpeedMapping.MinWalkSpeed, WalkSpeedMapping.MaxWalkSpeed)
			local jumpHeight = map(data.ability_levels.jump, 0, 100, JumpHeightMapping.MinJumpHeight, JumpHeightMapping.MaxJumpHeight)

			if PlayerStatusEffectsHandler.getStatusEffectInstance(LocalPlayer, ShockedDebuff) then
				walkspeed = WalkSpeedMapping.MinWalkSpeed
				jumpHeight = JumpHeightMapping.MinJumpHeight
			end

			if CharacterMovementAbilityHandler.immobile then
				humanoid.WalkSpeed = 0
				humanoid.JumpHeight = 0
			else
				humanoid.WalkSpeed = walkspeed
				humanoid.JumpHeight = jumpHeight
			end
			humanoid.AutoRotate = true
		end
		
		if CharacterMovementAbilityHandler.invisible then
			for _, part in self.character:GetDescendants() do
				if part:IsA("BasePart") then
					part.LocalTransparencyModifier = 1
				end
			end
		else
			for _, part in self.character:GetDescendants() do
				if part:IsA("BasePart") then
					part.LocalTransparencyModifier = 0
				end
			end
		end
	end
end)

return CharacterMovementAbilityHandler
