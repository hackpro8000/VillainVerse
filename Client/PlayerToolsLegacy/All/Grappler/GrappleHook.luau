local RunService = game:GetService("RunService")

local CommonPackages = game.ReplicatedStorage.Packages

local Trove = require(CommonPackages.Trove)

local GrappleHook = {}
GrappleHook.__index = GrappleHook

function GrappleHook.new()
	local self = setmetatable({}, GrappleHook)

	self.isVisible = false
	self.isTravelling = false
	self.isRetracting = false
	self.isPulling = false
	self.isGrounded = true
	self.travelTime = 0
	self._trove = Trove.new()
	self._hookCFrame = CFrame.new()
	self._travelSpeed = 150
	self._reelSpeed = 40
	self._pullSpeed = 100
	self._pullPower = 3000
	self._hangFreeLength = 15
	self._currentReelLength = 0

	function self.setForcePart(part : BasePart)
		self._forcePart = part
		
		local bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.Velocity = Vector3.zero
		bodyVelocity.MaxForce = Vector3.zero
		bodyVelocity.Parent = part
		
		self._bodyVelocity = bodyVelocity

		return self
	end

	function self.setBase(base : PVInstance)
		self._base = base
		return self
	end
	
	function self.setHangFreeLength(length)
		self._hangFreeLength = length
		return self
	end
	
	function self.setTravelSpeed(speed)
		self._travelSpeed = speed
		return self
	end
	
	function self.setReelSpeed(speed)
		self._reelSpeed = speed
		return self
	end
	
	function self.setPullSpeed(speed)
		self._pullSpeed = speed
		return self
	end
	
	function self.setPullPower(power)
		self._pullPower = power
		return self
	end
	
	function self.setGrounded(grounded)
		self.isGrounded = grounded
		return self
	end

	function self.startTravel(goal : Vector3, startingPoint : Vector3?)
		self.travelTime = 0
		self._startingPoint = startingPoint or self._base.Position
		self._goal = goal
		self.isTravelling = true

		return self
	end
	
	function self.cancel()
		self.isTravelling = false
		self.isPulling = false
		self.isRetracting = false
		self:_setModelVisibility(false)
	end

	function self.setModel(model : PVInstance)
		self:_prepModel(model)
		self:_setModelVisibility(false)

		return self
	end

	self._trove:Connect(RunService.Heartbeat, function(dt)
		self:_physicsUpdate(dt)
	end)
	
	return self
end

function GrappleHook:_setModelVisibility(state)
	self._isVisible = state
	
	if self._model then
		if self._model:IsA("BasePart") then
			self._model.Transparency = state and 0 or 1
		end
		
		for _, descendant in self._model:GetDescendants() do
			if descendant:IsA("BasePart") then
				descendant.Transparency = state and 0 or 1
			elseif descendant:IsA("Beam") then
				descendant.Enabled = state
			end
		end
	end
end

function GrappleHook:_prepModel(model : PVInstance)
	self._model = model:Clone()
	self._model.Anchored = true
	self._model.Parent = workspace
	self._model:BreakJoints()
	self._trove:Add(self._model)
end

function GrappleHook:_physicsUpdate(dt)
	local isVisible = false
	
	if self.isTravelling and self._startingPoint and self._goal then
		isVisible = true
		
		local travelDistance = (self._startingPoint - self._goal).Magnitude
		local totalTravelTime = travelDistance / self._travelSpeed
		local currentPosition = self._startingPoint:Lerp(self._goal, math.min(1,self.travelTime / totalTravelTime))
		local distanceFromGoal = (currentPosition - self._goal).Magnitude
		local currentCFrame = CFrame.new(currentPosition, self._goal)
		
		self._hookCFrame = currentCFrame
		
		if self._model then
			self._model:PivotTo(self._hookCFrame)
		end
		
		self._currentReelLength = travelDistance
		self.travelTime = math.clamp(self.travelTime + dt, 0, totalTravelTime)
		
		if self.travelTime >= totalTravelTime then
			self.isTravelling = false
			
			if self.isGrounded then
				self.isPulling = true
			else
				self.isRetracting = true
			end
		end
	elseif self.isPulling and self._startingPoint and self._goal then
		if self._forcePart then
			isVisible = true
			
			local differenceFromGoal = self._forcePart.Position - self._goal
			local distanceFromGoal = differenceFromGoal.Magnitude
			
			--[[
			local tension = (math.min(distanceFromGoal-self._hangFreeLength, self._hangFreeLength))/self._hangFreeLength

			if not self._oldTension then
				self._oldTension = tension
			end
			
			local currentSpeed = -self._forcePart.AssemblyLinearVelocity:Dot(differenceFromGoal.Unit)-self._pullSpeed
			local stiffnessFac = tension * self._pullPower * (1-math.clamp(currentSpeed/self._pullSpeed, 0, 1))
			local dampingFac = currentSpeed * self._pullPower
			
			self._currentReelLength = math.clamp(self._currentReelLength - self._pullSpeed * dt, 0, math.huge)		
			self._forcePart:ApplyImpulse(-differenceFromGoal.Unit * (stiffnessFac-dampingFac))
			]]
			
			local hangFreeLengthFac = math.clamp((distanceFromGoal-self._hangFreeLength)/self._hangFreeLength, 0, 1)
			
			local velocity = -differenceFromGoal.Unit * self._pullSpeed * math.clamp((distanceFromGoal-(self._hangFreeLength))/(self._hangFreeLength+5), 0, 1)
			local force = Vector3.one * hangFreeLengthFac * self._pullPower
			
			self._bodyVelocity.Velocity = velocity
			self._bodyVelocity.MaxForce = force
		end
	elseif self.isRetracting then
		isVisible = true
		
		local basePosition = self._base.Position
		local hookPosition = self._hookCFrame.Position
		
		self._hookCFrame -= (hookPosition - basePosition).Unit * self._reelSpeed * dt
		
		if self._model then
			self._model:PivotTo(self._hookCFrame)
		end
		
		if (hookPosition - basePosition).Magnitude <= 1 then
			self.isRetracting = false
		end		
	else
		self._bodyVelocity.Velocity = Vector3.zero
		self._bodyVelocity.MaxForce = Vector3.zero
	end
	
	self:_setModelVisibility(isVisible)
end

function GrappleHook:Destroy()
	self._trove:Destroy()
end

return GrappleHook
