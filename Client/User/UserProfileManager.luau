local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserProfileManager = {}
local UserProfileMemory = {}

local PlayerProfileDataContainer = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataContainer)
local PlayerProfileHelper = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileHelper)
local Promise = require(game.ReplicatedStorage.Packages.Promise)
local ReplicaClient = require(game.ReplicatedStorage.CommonUtils.ReplicaClient)

function UserProfileManager.fetch(player)
	return Promise.new(function(resolve, reject, onCancel)
		while not UserProfileMemory[player] do
			task.wait()
		end
		
		resolve(UserProfileMemory[player])
	end)
end

ReplicaClient.ReplicaOfClassCreated("UserProfile", function(replica)
	local player = replica.Tags.player

	PlayerProfileHelper.fetch(player):Then(function(data)
		replica.Data = data
	end)
	UserProfileMemory[player] = replica

	replica:AddCleanupTask(function()
		UserProfileMemory[player] = nil
	end)
end)

return UserProfileManager
