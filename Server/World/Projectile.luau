local CommonUtils = game.ReplicatedStorage.CommonUtils

local RunService = game:GetService("RunService")

local ReplicaClass = require(CommonUtils.ReplicaClass)

local Projectile = ReplicaClass("Projectile")
local NO_WHERE = CFrame.new(10e9, 10e9, 10e9)

function UpdateThread(self)
	while true do local dt = RunService.PostSimulation:Wait()
		self.instance.Parent = workspace.AllProjectiles
		self.instance:SetNetworkOwner(self.networkOwner)
		self.instance.CanCollide = not self.standby
		
		--if self.standby then
		--	self.instance.AssemblyLinearVelocity = Vector3.zero
		--	self.instance:PivotTo(NO_WHERE)
		--end
	end
end

function Projectile:Init(data, constructArgs)
	self.networkOwner = constructArgs.networkOwner
	self.instance = constructArgs.instance
	self.standby = constructArgs.standby == true
	
	self.instance.Parent = workspace.AllProjectiles
	self.instance.Anchored = false
	self.instance:SetNetworkOwner(self.networkOwner)
end

function Projectile:Start()
	local update = task.spawn(UpdateThread, self)
	
	self:AddCleanupTask(self.instance)
	self:AddCleanupTask(function()
		task.cancel(update)
	end)
end

function Projectile:OnDestroy()
	
end

function Projectile.fromClient:LoadInstance()
	return self.instance
end

return Projectile