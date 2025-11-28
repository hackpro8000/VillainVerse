local TLib = game.ReplicatedStorage.TLib
local CommonUtils = game.ReplicatedStorage.CommonUtils

local HealthTracker = require(script.HealthTracker)
local ReplicaClient = require(CommonUtils.ReplicaClient)
local OrderedSignal = require(TLib.OrderedSignal)

local AllHealthTrackers = {}
local DamageHandler = {}
DamageHandler.OnDamage = OrderedSignal.new()

function DamageHandler.getHealthTracker(instance)
	return AllHealthTrackers[instance]
end

function DamageHandler.getHealthTrackerFromDescendant(descendant)
	for instance, healthTracker in AllHealthTrackers do
		if descendant:IsDescendantOf(instance) then
			return healthTracker
		end
	end
end

function DamageHandler.getHealthTrackersWithinRadius(position, radius)
	local healthTrackers = {}
	for instance, healthTracker in AllHealthTrackers do
		if not instance:IsA("PVInstance") then
			continue
		end
		
		if (position - instance:GetPivot().Position).Magnitude <= radius then
			table.insert(healthTrackers, healthTracker)
		end
	end
	return healthTrackers
end

ReplicaClient.ReplicaOfClassCreated("HealthTracker", function(replica)
	local instance = replica.Tags.instance
	local newHealthTracker = HealthTracker.new(instance, replica, replica.Data.currentHealth)
	
	AllHealthTrackers[instance] = newHealthTracker
	
	newHealthTracker.OnDamage:Connect(function(...)
		DamageHandler.OnDamage:Fire(newHealthTracker, ...)
	end)
	
	replica:ListenToChange({"currentHealth"}, function(newHealth, oldHealth)
		if newHealth < oldHealth then
			newHealthTracker.OnDamage:Fire(newHealth, oldHealth)
		end
	end)
	
	replica:AddCleanupTask(newHealthTracker)
end)

return DamageHandler
