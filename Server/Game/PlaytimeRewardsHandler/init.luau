local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages
local Server = game.ServerScriptService.Server

local Players = game:GetService("Players")

local AllRewards = require(Common.Configuration.PlaytimeRewardConfiguration.AllRewards)
local Comm = require(CommonPackages.Comm)
local PlaytimeTracker = require(script.PlaytimeTracker)
local UserProfileManager = require(Server.User.UserProfileManager)

local PlaytimeRewardsComm = Comm.ServerComm.new(Common.Commspace, "PlaytimeRewards")
local PlaytimeRewardsHandler = {}
local ActivePlaytimeTrackers = {}

PlaytimeRewardsComm:BindFunction("ClaimRewardAsync", function(player, rewardId)
	local rewardConf = AllRewards[rewardId]
	
	if rewardConf then
		UserProfileManager.fetch(player):andThen(function(profile, profileReplica)
			if profile.Data.claimed_rewards_today[rewardId] then
				return
			end
			
			if profile.Data.playtime_today >= rewardConf.RequiredPlaytime then
				for _, writeArgs in rewardConf.Writes do
					profileReplica:Write(unpack(writeArgs))
				end
				profileReplica:SetValue({"claimed_rewards_today", rewardId}, true)
			end
		end)
	end
end)

function PlaytimeRewardsHandler.getPlaytimeTrackerFor(player)
	return ActivePlaytimeTrackers[player]
end

local function CreatePlaytimeTrackerFor(player)
	local playtimeTracker = PlaytimeTracker.new(player)
	
	ActivePlaytimeTrackers[player] = playtimeTracker
end

local function DestroyPlaytimeTrackerFor(player)
	local playtimeTracker = ActivePlaytimeTrackers[player]
	
	if playtimeTracker then
		playtimeTracker:Destroy()
		ActivePlaytimeTrackers[player] = nil
	end
end

local function onPlayerAdded(player)
	UserProfileManager.fetch(player):andThen(function(profile, profileReplica)
		local data = profileReplica.Data
		local timeStamp = DateTime.now().UnixTimestamp
		
		if timeStamp - data.daily_login >= 86400 then
			print(`Reset playtime reward timer for {player.Name} at {DateTime.now():ToIsoDate()}`)

			profileReplica:SetValue("daily_login", timeStamp)
			profileReplica:SetValue("playtime_today", 0)
			profileReplica:SetValue("claimed_rewards_today", {})
			profileReplica:SetValue("friends_referred_today", {})
			profileReplica:SetValue({"has_claimed_group_rewards_today"}, false)
		end
	end)
	CreatePlaytimeTrackerFor(player)
end

local function onPlayerRemoving(player)
	DestroyPlaytimeTrackerFor(player)
end

for _, player in Players:GetPlayers() do task.defer(onPlayerAdded, player) end
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

return PlaytimeRewardsHandler
