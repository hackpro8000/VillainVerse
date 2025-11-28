--!nocheck
local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils
local Common = game.ReplicatedStorage.Common
local Server = game.ServerScriptService.Server

local LuckySpinRewards = require(Common.Configuration.LuckySpinConfiguration.LuckySpinRewards)
local RandomUtil = require(CommonUtils.RandomUtil)
local ReplicaComponent = require(CommonUtils.ReplicaComponent)
local Signal = require(CommonPackages.Signal)
local Trove = require(CommonPackages.Trove)
local UserProfileManager = require(Server.User.UserProfileManager)

local SpinningWheel = ReplicaComponent {
	Tag = script.Name,
}

SpinningWheel:CreateEvent("onSuccessfulSpin")

local function getWeights()
	local result = {}
	
	for i, reward in LuckySpinRewards do
		result[i] = reward.Weight
	end
	
	return result
end

local function hasDailySpin(timeStamp)
	local currentTime = DateTime.now().UnixTimestamp
	
	return currentTime - timeStamp > 86400
end

function SpinningWheel:SpinFor(player)
	local function onFetch(profile, profileReplica)
		local data = profile.Data
		
		local function giveReward()
			local rewardIndex = RandomUtil.WeightedRandomIndex(getWeights())
			local reward = rewardIndex and LuckySpinRewards[rewardIndex]
			
			if reward then
				for i, writeArgs in reward.Writes do
					profileReplica:Write(unpack(writeArgs))
				end
			end
			
			self.clientEvents.onSuccessfulSpin:Fire(player, rewardIndex)
		end
		
		if hasDailySpin(data.free_lucky_spin_claimed_on) then
			giveReward()
			profileReplica:SetValue("free_lucky_spin_claimed_on", DateTime.now().UnixTimestamp)
		elseif data.lucky_spins > 0 then
			giveReward()
			profileReplica:Write("IncrementLuckySpins", -1)
		end
	end
	
	UserProfileManager.fetch(player):andThen(onFetch)
end

function SpinningWheel:Construct()
end

function SpinningWheel.client:SpinAsync(player)
	self:SpinFor(player)
end

return SpinningWheel:Init()