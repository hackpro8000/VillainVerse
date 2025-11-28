local CommonPackages = game.ReplicatedStorage.Packages

local Signal = require(CommonPackages.Signal)
local Trove = require(CommonPackages.Trove)

local HealthTracker = {}
HealthTracker.__index = HealthTracker

function HealthTracker.new(instance, replica, health)
	local self = setmetatable({}, HealthTracker)
	local cleanup = Trove.new()
	
	if replica then
		self.data = replica.Data
	end
	
	self._replica = replica
	self._cleanup = cleanup
	self._instance = instance
	self._currentHealth = health or 0
	self.OnDamage = cleanup:Construct(Signal)
	self.OnHeal = cleanup:Construct(Signal)
	self.OnDeath = cleanup:Construct(Signal)
	
	return self
end

function HealthTracker:GetInstance()
	return self._instance
end

function HealthTracker:Destroy()
	self._cleanup:Destroy()
end

return HealthTracker
