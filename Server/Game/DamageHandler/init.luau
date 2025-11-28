local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CommonUtils = game.ReplicatedStorage.CommonUtils

local HealthTracker = require(script.HealthTracker)
local ReplicaServer = require(CommonUtils.ReplicaServer)
local OrderedSignal = require(ReplicatedStorage.TLib.OrderedSignal)
local OrderedSignalTypes = require(ReplicatedStorage.TLib.OrderedSignal.OrderedSignalTypes)

local AllHealthTrackers = {}
local DamageHandler = {}
DamageHandler.OnDamage = OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(healthTracker : typeof(HealthTracker.new())) -> ()>

function DamageHandler.addHealthTracker(instance, health)
	if AllHealthTrackers[instance] then
		return
	end
	
	local newHealthTracker = HealthTracker.new(instance, health)
	
	newHealthTracker._cleanup:Connect(instance.AncestryChanged, function()
		if instance.Parent ~= workspace then
			newHealthTracker:Destroy()
		end
	end)
	
	newHealthTracker.OnDamage:Connect(function(...)
		DamageHandler.OnDamage:Fire(...)
	end)
	
	AllHealthTrackers[instance] = newHealthTracker
	
	return newHealthTracker
end

function DamageHandler.getHealthTrackerFromDescendant(descendant)
	for instance, healthTracker in AllHealthTrackers do
		if descendant:IsDescendantOf(instance) then
			return healthTracker
		end
	end
end

function DamageHandler.removeHealthTracker(instance)
	if AllHealthTrackers[instance] then
		AllHealthTrackers[instance]:Destroy()
		AllHealthTrackers[instance] = nil
	end
end

function DamageHandler.getHealthTracker(instance)
	return AllHealthTrackers[instance]
end

return DamageHandler
