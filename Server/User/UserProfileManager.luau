local UserProfileManager = {}
local UserProfileMemory = {}
local UserProfileReplicaMemory = {}

local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")

local Startup = require(ReplicatedStorage.Common.Startup)
local OrderedSignal = require(ReplicatedStorage.TLib.OrderedSignal)
local OrderedSignalTypes = require(ReplicatedStorage.TLib.OrderedSignal.OrderedSignalTypes)
local Promise = require(CommonPackages.Promise)
local ProfileService = require(CommonUtils.ProfileService)
local ReplicaServer = require(CommonUtils.ReplicaServer)
local UserProfileDefault = require(Common.User.UserProfileDefault)

local ProfileClassToken = ReplicaServer.NewClassToken("UserProfile")
local ProfileStore = ProfileService.GetProfileStore(
	"UserProfileStore-5",
	UserProfileDefault
)

UserProfileManager.OnProfileLoaded = OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(player : Player, profile : {
	Data : typeof(UserProfileDefault)
}, replica : {
	Data : typeof(UserProfileDefault)
}) -> ()>

UserProfileManager.OnProfileOffloading = OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(player : Player, profile : {
	Data : typeof(UserProfileDefault)
}, replica : {
	Data : typeof(UserProfileDefault)
}) -> ()>

function UserProfileManager.fetch(player)
	return Promise.new(function(resolve, reject, onCancel)
		while not UserProfileMemory[player] do
			task.wait()
		end

		resolve(UserProfileMemory[player], UserProfileReplicaMemory[player])
	end)
end

local function PlayerAdded(player)
	local key = `#USER_PROFILE:{player.UserId}`
	local profile = ProfileStore:LoadProfileAsync(key)
	
	if profile then
		profile:AddUserId(player.UserId)
		profile:Reconcile()
		profile:ListenToRelease(function()
			UserProfileMemory[player] = nil
		end)
		if player:IsDescendantOf(Players) == true then
			local replica = ReplicaServer.NewReplica {
				ClassToken = ProfileClassToken,
				Replication = "All",
				Data = profile.Data,
				WriteLib = game.ReplicatedStorage.Common.User.UserProfile,
				Tags = {
					player = player
				}
			}
			
			UserProfileReplicaMemory[player] = replica
			UserProfileMemory[player] = profile
			
			UserProfileManager.OnProfileLoaded:Fire(player, profile, replica)
		else
			profile:Release()
		end
	else
		TeleportService:Teleport(game.PlaceId, player)
	end
end

local function PlayerRemoving(player)
	local profile = UserProfileMemory[player]
	local replica = UserProfileReplicaMemory[player]
	
	UserProfileManager.OnProfileOffloading:Fire(player, profile, replica)
	
	if profile then
		profile:Release()
	end
	
	if replica then
		replica:Destroy()
	end
	
	UserProfileMemory[player] = nil
	UserProfileReplicaMemory[player] = nil
end

Startup.RegStart(function()
	for _, plr in Players:GetPlayers() do task.spawn(PlayerAdded, plr) end
	Players.PlayerAdded:Connect(PlayerAdded)
	Players.PlayerRemoving:Connect(PlayerRemoving)
end)

return UserProfileManager
