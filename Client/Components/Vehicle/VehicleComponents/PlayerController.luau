local VehicleComponentBase = require(script.Parent.Parent.VehicleComponentBase)
local UserActionManager = require(game.ReplicatedStorage.Client.User.UserActionManager)

local PlayerController = VehicleComponentBase(script.Name)

local InputUp = UserActionManager.createAction {
	Name = "VehicleUp",
	Triggers = {
		Enum.KeyCode.W
	}
}

local InputDown = UserActionManager.createAction {
	Name = "VehicleDown",
	Triggers = {
		Enum.KeyCode.S
	}
}

local InputLeft = UserActionManager.createAction {
	Name = "VehicleLeft",
	Triggers = {
		Enum.KeyCode.A
	}
}

local InputRight = UserActionManager.createAction {
	Name = "VehicleRight",
	Triggers = {
		Enum.KeyCode.D
	}
}

local function safeNum(num)
	if num == num then
		return num
	else
		return 0
	end
end

local function getVertical()
	if InputUp.state then
		return 1
	end
	
	if InputDown.state then
		return -1
	end
	
	return 0
end

local function getHorizontal()
	if InputLeft.state then
		return -1
	end
	
	if InputRight.state then
		return 1
	end
	
	return 0
end

function PlayerController:ShiftUp()
	if self:IsValidGear(self.transmission.currentGear + 1) then
		self.engine.throttle = 0
		self.isShifting = true
		self.transmission.clutchEngagement = 0
		self.transmission.currentGear += 1
		task.delay(self.attr["ShiftUpTime"], function()
			self.transmission.clutchEngagement = 1
			self.isShifting = false
		end)
	end
end

function PlayerController:ShiftDown()
	if self:IsValidGear(self.transmission.currentGear - 1) then
		self.engine.throttle = 1
		self.isShifting = true
		self.transmission.clutchEngagement = 0
		self.transmission.currentGear -= 1
		task.delay(self.attr["ShiftDnTime"], function()
			self.transmission.clutchEngagement = 1
			self.isShifting = false
		end)
	end
end

function PlayerController:Start()
	self.attr = self.instance:GetAttributes()
	self.engine = self.vehicle:FindFirstComponentOfType("Engine")
	self.wheelController = self.vehicle:FindFirstComponentOfType("WheelController")
	self.transmission = self.vehicle:FindFirstComponentOfType("Transmission")
	
	self.isShifting = false
	self.direction = 1
end

function PlayerController:IsValidGear(gear)
	return self.transmission.gearboxConfiguration[gear] ~= nil
end

function PlayerController:HeartbeatUpdateOwned(dt)
	--if 1 then
	--	self.engine.throttle = math.max(0, getVertical())
	--	return
	--end
	
	local horizontal, vertical = getHorizontal(), getVertical()
	local velocity = self.vehicle:GetRoot().AssemblyLinearVelocity
	local relativeVelocity = self.vehicle:GetRoot().CFrame:VectorToObjectSpace(velocity)
	local steerDecay = 1-math.clamp(math.abs(relativeVelocity.Z)/self.attr["TopTurningSpeed"], 0, 1-self.attr["MinTurning"])
	
	self.wheelController.steer = horizontal * steerDecay
	
	if self.attr["TCSEnabled"] then
		for _, wheel in self.wheelController.wheels do
			if wheel.onGround then
				local brakeFac = math.clamp(wheel.wheelSlippage * self.attr["TCSSensitivity"], -1, 1)

				wheel.TCSBrakeTorque = -self.attr["TCSBrakeTorque"] * -brakeFac * dt
			end
		end
	end
	
	if math.abs(relativeVelocity.Z) <= 5 then
		if vertical > 0 then
			self.direction = 1
		elseif vertical < 0 then
			self.direction = -1
		end
	else
		if relativeVelocity.Z < 0 and vertical > 0 then
			self.direction = 1
		elseif relativeVelocity.Z > 0 and vertical < 0 then
			self.direction = -1
		end
	end	
	

	self.wheelController.brake = math.max(0, -vertical * self.direction)
	
	if not self.isShifting then
		--local clutchFac = math.abs((self.direction*-relativeVelocity.Z)/self.attr["ClutchEngagementSpeed"])
		--local halfClutchRevFac = math.clamp((self.engine.rpm-self.engine.attr["IdleRPM"])/(self.engine.attr["IdleRPM"]+3000), 0, 1)
		--local halfClutchFac = math.abs((self.direction*-relativeVelocity.Z)/(self.attr["ClutchEngagementSpeed"]/2)) * self.engine.throttle * 0.5
		
		--self.transmission.clutchEngagement = math.clamp(clutchFac + halfClutchFac + halfClutchRevFac, 0, 1)

		local baseClutchFac = math.clamp(self.transmission.feedbackRPM/self.engine.attr["IdleRPM"], 0, 1) * self.engine.throttle
		local halfClutchRevFac = math.clamp((self.engine.rpm-self.engine.attr["IdleRPM"])/(self.engine.attr["IdleRPM"])*0.1, 0, 1) * self.engine.throttle
		local halfClutchTorqueFac = math.clamp(1-safeNum((self.transmission.feedbackTorqueRaw-self.engine.outTorque)/5000), 0, 1)
		local halfClutchFac = math.abs((self.direction*-relativeVelocity.Z)/(self.attr["ClutchEngagementSpeed"]/2))
		
		self.transmission.clutchEngagement = math.clamp(baseClutchFac + halfClutchRevFac + halfClutchTorqueFac, 0, 1)
		
		if self.direction > 0 then
			self.engine.throttle = math.max(0, vertical)

			if self.transmission.currentGear <= 0 then
				self.transmission.currentGear = 1
			end

			if self.transmission.clutchEngagement >= 0.9 then
				if self.engine.rpm >= self.attr["ShiftUpRPM"] and self.engine.throttle > 0 then
					self:ShiftUp()
				elseif self.engine.rpm <= self.attr["ShiftDnRPM"] and self.engine.throttle <= 0 then
					if self.transmission.currentGear > 1 then
						self:ShiftDown()
					end
				end
			end
		elseif self.direction < 0 then
			self.engine.throttle = math.max(0, -vertical)

			self.transmission.currentGear = -1
		end	
	end
end

return PlayerController
