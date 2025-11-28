local MONEY_PER_REFERRAL = 1000

local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages
local Server = game.ServerScriptService.Server

local Players = game:GetService("Players")

local Comm = require(CommonPackages.Comm)
local UserProfileManager = require(Server.User.UserProfileManager)

local ReferralRewardsHandler = {}

local function grantReferralReward(player, referringPlayer)
	UserProfileManager.fetch(player):andThen(function(profile, profileReplica)
		if profile.Data.friends_referred_today[referringPlayer.UserId] then
			return
		end
		
		profileReplica:Write("IncrementMoney", MONEY_PER_REFERRAL)
		profileReplica:SetValue({"friends_referred_today", referringPlayer.UserId}, true)
	end)
end

local function onPlayerAdded(player)
	for _, otherPlayer in Players:GetPlayers() do
		if otherPlayer == player then
			continue
		end
		
		if player:IsFriendsWith(otherPlayer.UserId) then
			grantReferralReward(otherPlayer, player)
		end
	end
end

local function onPlayerRemoving(player)
	
end

for _, player in Players:GetPlayers() do task.defer(onPlayerAdded, player) end
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

return ReferralRewardsHandler
