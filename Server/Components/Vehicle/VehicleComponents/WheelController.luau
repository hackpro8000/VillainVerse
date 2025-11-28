local VehicleComponentBase = require(script.Parent.Parent.VehicleComponentBase)

local WheelController = VehicleComponentBase(script.Name)

local function lerp(a, b, x)
	return a + (b-a) * x
end

function WheelController:Start()
	self.attr = self.instance:GetAttributes()
	self.vehicleAttr = self.vehicle.instance.Main:GetAttributes()
	self.wheels = self.vehicle:GetComponentsOfType("Wheel")
	self.inTorque = 0
	self.inRPM = 0
	self.feedbackTorque = 0
	self.averageFeedbackTorque = 0
	self.averageWheelRPM = 0
	self.averagePoweredWheelRPM = 0
	self.highestSteeringAngle = 0
	self.steer = 0
	self.brake = 0
	self.poweredWheelCount = 0

	for _, wheel in self.wheels do
		if wheel.attr["IsPowered"] then
			self.poweredWheelCount += 1
		end
	end
end

function WheelController:CalculateFeedbackTorque(dt)
	local rpmDifference = -(-self.averagePoweredWheelRPM - self.inRPM) * dt

	self.feedbackTorque = rpmDifference * self.vehicleAttr["Mass"] * dt
end

function WheelController:TurnWheel(wheel, dt)
	local isRight = wheel.attr["IsRight"]
	local isLeft = not isRight
	local isInner = self.steer > 0 and isRight or self.steer < 0 and isLeft
	local goalSteer = isInner and wheel.attr["SteerAngleInner"] or wheel.attr["SteerAngleOuter"] or 0

	wheel.steerAngle = -self.steer * goalSteer
end

function WheelController:HeartbeatUpdate(dt)
	if not self.wheels then
		return -- this check really shouldnt be here but idk wtf is going on lol
	end	
	
	local totalWheelRPM = 0
	local totalPoweredWheelRPM = 0
	local totalFeedbackTorque = 0

	for _, wheel in self.wheels do
		local rpmDifference = -(-wheel.wheelRPM - self.inRPM) * dt
		local brakeTorque = -math.clamp(wheel.wheelRPM, -1, 1) * wheel.attr["BrakeTorque"] * self.brake

		totalWheelRPM += wheel.wheelRPM
		totalFeedbackTorque += rpmDifference * wheel.attr["ForwardFriction"] * dt

		if wheel.attr["IsPowered"] then
			totalPoweredWheelRPM += wheel.wheelRPM

			wheel.appliedTorque = -self.inTorque / self.poweredWheelCount + brakeTorque
		else
			wheel.appliedTorque = brakeTorque
		end

		self:TurnWheel(wheel, dt)

		if math.abs(wheel.steerAngle) >= self.highestSteeringAngle then
			self.highestSteeringAngle = wheel.steerAngle
		end
	end

	self.feedbackTorque = totalFeedbackTorque / #self.wheels
	self.averageWheelRPM = totalWheelRPM / #self.wheels
	self.averagePoweredWheelRPM = totalPoweredWheelRPM / self.poweredWheelCount

	--print(math.round(self.inRPM), math.round(self.averagePoweredWheelRPM), math.round(self.inTorque))

	--self:CalculateFeedbackTorque(dt)
end

return WheelController
