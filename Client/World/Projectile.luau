--[[
	REMINDER: THIS IS THE CLIENT SIDE!
]]

local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils

local RunService = game:GetService("RunService")

local Promise = require(CommonPackages.Promise)
local ReplicaClass = require(CommonUtils.ReplicaClass)

local Projectile = ReplicaClass("Projectile")
local NO_WHERE = CFrame.new(10e9, 10e9, 10e9)

function UpdateThread(self)
	while not self.instance do
		self.instance = self.toServer:LoadInstance():expect()
	end
	
	while true do local dt = RunService.PostSimulation:Wait()
		self.instance.Anchored = self.standby
		if self.standby then
			self.instance.AssemblyLinearVelocity = Vector3.zero
			self.instance:PivotTo(NO_WHERE)
		else
			self.instance:ApplyImpulse(Vector3.yAxis * (workspace.Gravity - self.localGravity) * self.instance.AssemblyMass + (self.launchForce or Vector3.zero))
			
			if self.launchForce then
				self.launchForce = nil
			end
		end
	end
end

function Projectile:Launch(origin, force)
	if not self.instance then
		return
	end
	
	self.standby = false
	self.instance:PivotTo(origin)
	self.launchForce = origin.LookVector * force
end

function Projectile:OnHit(blacklist)
	local blacklist = blacklist or {}
	
	return Promise.new(function(resolve, reject, onCancel)
		self.instance.Touched:Once(function(basepart)
			for i, instance in blacklist do
				if instance == basepart or basepart:IsDescendantOf(instance) then
					return false
				end
			end
			
			resolve(basepart)
			self.standby = true
		end)
	end)
end

function Projectile:Init(data, constructArgs)
	self.networkOwner = constructArgs.networkOwner
	self.instance = constructArgs.instance
	self.standby = constructArgs.standby == true
	self.localGravity = constructArgs.localGravity or workspace.Gravity
end

function Projectile:Start()
	local update = task.spawn(UpdateThread, self)
	self:AddCleanupTask(function()
		task.cancel(update)
	end)
end

return Projectile