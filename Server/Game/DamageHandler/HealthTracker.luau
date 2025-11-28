local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils
local Server = game.ServerScriptService.Server

local ReplicaServer = require(CommonUtils.ReplicaServer)
local Signal = require(CommonPackages.Signal)
local Trove = require(CommonPackages.Trove)
local UserProfileManager = require(Server.User.UserProfileManager)

local HealthTrackerClassToken = ReplicaServer.NewClassToken("HealthTracker")
local HealthTracker = {}
HealthTracker.__index = HealthTracker

function HealthTracker.new(instance, health, maxHealth)
	local self = setmetatable({}, HealthTracker)
	local cleanup = Trove.new()
	local replica = ReplicaServer.NewReplica{
		ClassToken = HealthTrackerClassToken,
		Tags = {instance = instance},
		Data = {
			maxHealth = maxHealth or health or 0,
			currentHealth = health or 0,
			taggedBy = {}
		},
		Replication = "All"
	}

	self._cleanup = cleanup
	self._instance = instance
	self._replica = cleanup:Add(replica)
	self.data = replica.Data
	self.OnDamage = cleanup:Construct(Signal)
	self.OnHeal = cleanup:Construct(Signal)
	self.OnDeath = cleanup:Construct(Signal)

	return self
end

function HealthTracker:WhenDamaged() end

function HealthTracker:WhenHealed() end

function HealthTracker:WhenKilled() end

function HealthTracker:CanDamage()
	return true
end

function HealthTracker:Damage(amount, player, ...)
	local health = self.data.currentHealth - amount
	
	if self.data.dead then
		return
	end
	
	if health <= 0 then
		self._replica:SetValue("dead", true)
		self.OnDeath:Fire()
		self:WhenKilled(player, ...)
	end
	
	if player then
		local playerDamageDealt = self.data.taggedBy[player] or 0
		
		self._replica:SetValue({"taggedBy", player}, playerDamageDealt + amount)
	end
	
	self.OnDamage:Fire(self.data.currentHealth, health)
	self:_pushUpdate(health)
	self:WhenDamaged(amount, player, ...)
end

function HealthTracker:Heal(amount, ...)
	local health = self.data.currentHealth + amount
	
	if self.data.dead then
		self._replica:SetValue("dead", false)
	end
	
	self.OnHeal:Fire(self.data.currentHealth, health)
	self:_pushUpdate(health)
	self:WhenHealed(amount, ...)
end

function HealthTracker:_pushUpdate(health)
	local health = health and math.max(health, 0) or self.data.currentHealth
	
	self._replica:SetValue("currentHealth", health)
end

function HealthTracker:Destroy()
	self._cleanup:Destroy()
end

return HealthTracker
