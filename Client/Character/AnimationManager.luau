local CharacterManager = require(game.ReplicatedStorage.Client.Character.CharacterManager)
local Promise = require(game.ReplicatedStorage.Packages.Promise)

local Players = game:GetService("Players")

local CommonResources = game.ReplicatedStorage.CommonResources
local LocalPlayer = Players.LocalPlayer

local AnimationManager = {}
local AnimationTrackMemory = {[LocalPlayer]={}}

function AnimationManager.fetchAnimator(player : Player)
	return Promise.new(function(resolve)
		CharacterManager.fetchCharacter(player):andThen(function(character)
			local humanoid = character:WaitForChild("Humanoid")
			local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
			
			resolve(animator)
		end)
	end)
end

function AnimationManager.loadAnimation(animation : Animation)
	if AnimationTrackMemory[LocalPlayer][animation] then
		return Promise.resolve(AnimationTrackMemory[LocalPlayer][animation])
	end	
	
	return Promise.new(function(resolve)
		AnimationManager.fetchAnimator(LocalPlayer):andThen(function(animator)
			local animationTrack = animator:LoadAnimation(animation)

			AnimationTrackMemory[LocalPlayer][animation] = animationTrack

			resolve(animationTrack)
		end)
	end)
end

function AnimationManager.playAnimation(animation : Animation, ...)
	local playbackArgs = {...}
	
	return Promise.new(function(resolve)
		AnimationManager.loadAnimation(animation):andThen(function(animationTrack)
			animationTrack:Play(unpack(playbackArgs))
		end)
	end)
end

function AnimationManager.stopAnimation(animation : Animation, ...)
	if AnimationTrackMemory[LocalPlayer][animation] then
		AnimationTrackMemory[LocalPlayer][animation]:Stop(...)
	end
end

LocalPlayer.CharacterAdded:Connect(function()
	AnimationTrackMemory[LocalPlayer] = {}
end)

return AnimationManager
