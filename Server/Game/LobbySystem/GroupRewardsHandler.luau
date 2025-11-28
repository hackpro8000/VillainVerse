local FS_STUDIOS_GROUP = 32352578

local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages
local Configuration = Common.Configuration
local Server = game.ServerScriptService.Server

local CollectionService = game:GetService("CollectionService")

local BeamCircle = require(Server.Components.BeamCircle)
local GroupDailyRewards = require(Configuration.GroupRewardConfiguration.GroupDailyRewards)
local Loader = require(CommonPackages.Loader)
local Comm = require(CommonPackages.Comm)
local PlayerProgressionConfiguration = require(Common.Configuration.PlayerProgressionConfiguration)
local UserProfileManager = require(Server.User.UserProfileManager)

local GroupRewardsHandler = {}

local function PlayerGroupRewards(player)
	if not player:IsInGroup(FS_STUDIOS_GROUP) then
		return
	end
	
	UserProfileManager.fetch(player):andThen(function(profile, profileReplica)
		if profile.Data.has_claimed_group_rewards_today then
			warn(`{player.Name} already claimed their daily group rewards!`)
			
			return
		end
		
		for i, writeArgs in GroupDailyRewards.Writes do
			profileReplica:Write(unpack(writeArgs))
		end
		
		profileReplica:SetValue({"has_claimed_group_rewards_today"}, true)
	end)
end

for _, GroupRewardsBeamInstance in CollectionService:GetTagged("GroupRewardsBeam") do
	BeamCircle.fetchFromInstance(GroupRewardsBeamInstance):andThen(function(beamCircle)
		beamCircle.onPlayerEntered:Connect(PlayerGroupRewards)
	end)
end

return GroupRewardsHandler
