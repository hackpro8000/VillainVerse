-- IS CLIENT SIDE!!!
local VehicleComponentBase = require(script.Parent.Parent.VehicleComponentBase)

local Wheel = VehicleComponentBase(script.Name)

local function getCFrameBetween(pv0, pv1)
	return pv0:GetPivot():ToObjectSpace(pv1:GetPivot())
end

local function createVectorForce(attachment0)
	local vectorForce = Instance.new("VectorForce")
	vectorForce.Attachment0 = attachment0
	vectorForce.RelativeTo = Enum.ActuatorRelativeTo.World
	vectorForce.Force = Vector3.zero
	vectorForce.Parent = attachment0

	return vectorForce
end

local function createRaycastParams(self)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {self.vehicle.instance}

	return params
end

local function linearSpeedToRPM(speed, radius)
	return speed * 60 / (2 * math.pi * radius)
end

local function RPMToLinearSpeed(RPM, radius)
	return RPM * 2 * math.pi * radius / 60
end

local function torqueToForce(torque, radius)
	return torque / radius
end

local function forceToTorque(force, radius)
	return force * radius
end
-- IS CLIENT SIDE!!!!!
function Wheel:CreateData(data)
	data.steerAngle = 0
end
-- IS CLIENT SIDE!!!!!
function Wheel:PreloadAttributes()
	self.attr = self.instance:GetAttributes()
	self.vehicleAttr = self.vehicle.instance.Main:GetAttributes()
end
-- IS CLIENT SIDE!!!!!
function Wheel:Construct()
	self:PreloadAttributes()
	self.oldSpringLength = self:GetAttribute("SpringLength")
	self.oldWheelSpaceVelocity = Vector3.zero
	self.axleRotation = 0
	self.steerAngle = 0
	self.wheelAttachment = self.vehicle:GetRoot():FindFirstChild(`wheelAttachment-{self.id}`)
	self.wheelTraction = 0
	self.wheelRPM = 0
	self.wheelSlippage = 0
	self.TCSBrakeTorque = 0
	self.appliedTorque = 0
	self.feedbackTorque = 0
	self.vectorForce = self.wheelAttachment:FindFirstChildOfClass("VectorForce")
	self.raycastParams = createRaycastParams(self)
end
-- IS CLIENT SIDE!!!
function Wheel:UpdateSuspension(dt)
	local wheelCFrame = self.wheelAttachment.WorldCFrame * CFrame.Angles(0, math.rad(self.steerAngle), 0)
	local vehicleMass = self.vehicleAttr["Mass"]
	local rayLength = self.attr["SpringLength"] + self.attr["WheelRadius"]
	--local raycast = workspace:Raycast(self.wheelAttachment.WorldPosition, Vector3.yAxis * -rayLength)

	local raycast = workspace:Spherecast((wheelCFrame * CFrame.new(0, self.attr.WheelRadius/2, 0)).Position, self.attr.WheelRadius/2, wheelCFrame.YVector * -rayLength, self.raycastParams)

	if raycast then
		local maxSpringLength = self.attr["SpringLength"]
		local springLength = raycast.Distance - self.attr.WheelRadius
		local springCompression = (maxSpringLength - springLength)
		local compressionForceFac = (springCompression/(1-self.attr["SpringMinLength"])*2)^self.attr["CompressionExponent"]
		local springSpeed = (springLength - self.oldSpringLength) / (1/60)
		local stiffnessFac = self.attr["SpringStiffness"] * vehicleMass-- * compressionForceFac
		local dampingFac = self.attr["SpringDamping"] * stiffnessFac
		local upForce = math.clamp(springCompression * stiffnessFac - springSpeed * dampingFac, -self.vehicleAttr["Mass"]*100, self.vehicleAttr["Mass"]*100)

		self.onGround = true
		self.suspensionForce = wheelCFrame.YVector * upForce
		--self.vehicle:GetRoot():ApplyImpulseAtPosition(self.wheelAttachment.WorldPosition, Vector3.yAxis * upForce)
		self.oldSpringLength = springLength 
	else
		self.onGround = false
		self.oldSpringLength = self:GetAttribute("SpringLength")
		self.suspensionForce = Vector3.zero
	end
end

function Wheel:UpdateProperties(props)
	for k, v in props do
		self[k] = v
	end
end

-- IS CLIENT SIDE!!!
function Wheel:UpdateInOutTorque(dt)
	local wheelCFrame = self.wheelAttachment.WorldCFrame * CFrame.Angles(0, math.rad(self.steerAngle), 0)
	local velocity = self.vehicle:GetRoot():GetVelocityAtPosition(self.wheelAttachment.WorldPosition)
	local wheelSpaceVelocity = wheelCFrame:VectorToObjectSpace(velocity)

	local potentialRPM = linearSpeedToRPM(wheelSpaceVelocity.Z, self.attr["WheelRadius"])
	local slippage = (potentialRPM - self.wheelRPM)
	local traction = self.onGround and 1-math.clamp(math.abs(slippage)/400, 0, 1) or 0
	local baseForce = self.vehicleAttr["Mass"] * self.vehicleAttr["LocalGravity"]
	local vehicleVelocityDiffForce = (RPMToLinearSpeed(self.wheelRPM, self.attr["WheelRadius"]) - wheelSpaceVelocity.Z)*self.attr["ForwardFriction"]
	--local vehicleInertiaTorque = forceToTorque(vehicleVelocityDiffForce, self.attr["WheelRadius"])
	local vehicleInertiaTorque = self.onGround and (self.wheelRPM - potentialRPM) / self.attr["WheelInertia"] or 0
	local inTorque = (self.appliedTorque) - vehicleInertiaTorque + self.TCSBrakeTorque

	local angularAcceleration = (inTorque / (self.attr["WheelInertia"]*self.attr["WheelRadius"]))
	local rpmAcceleration = angularAcceleration * dt
	local newRPM = math.clamp(self.wheelRPM + rpmAcceleration, -1500, 1500)
	local outForce = ((vehicleVelocityDiffForce * math.clamp(traction, 0.1, 1) * self.vehicleAttr["Mass"]) / self.attr["WheelRadius"]) * dt

	self.feedbackTorque = -vehicleInertiaTorque
	self.wheelSlippage = slippage
	self.wheelTraction = traction
	self.wheelRPM = newRPM
	self.wheelForce = outForce
end
-- IS CLIENT SIDE!!!
function Wheel:UpdateWheel(dt)
	local wheelCFrame = self.wheelAttachment.WorldCFrame * CFrame.Angles(0, math.rad(self.steerAngle), 0)
	local wheelRadius = self.attr["WheelRadius"]
	local velocity = self.vehicle:GetRoot():GetVelocityAtPosition(self.wheelAttachment.WorldPosition)
	local wheelSpaceVelocity = wheelCFrame:VectorToObjectSpace(velocity)

	self.axleRotation += (self.wheelRPM*math.pi*2/60)*dt

	if self.onGround then		
		local axleResistanceTorque = math.clamp(-self.wheelRPM, -1, 1) * self.attr["AxleResistance"]

		self.appliedAxleForce = wheelCFrame.ZVector * torqueToForce(self.appliedTorque, wheelRadius)
		self.axleResistanceForce = wheelCFrame.ZVector * torqueToForce(axleResistanceTorque, wheelRadius)
		self.sidewaysFrictionForce = wheelCFrame.XVector * -wheelSpaceVelocity.X * self.attr["SidewaysFriction"] * self.vehicleAttr["Mass"] / (dt*60) * self.wheelTraction
		self.forwardFrictionForce = wheelCFrame.ZVector * self.wheelForce	
	else
		self.axleResistanceForce = Vector3.zero
		self.sidewaysFrictionForce = Vector3.zero
		self.forwardFrictionForce = Vector3.zero
	end

	self.oldWheelSpaceVelocity = wheelSpaceVelocity
end
-- IS CLIENT SIDE!!!
function Wheel:UpdateModel(dt)
	local baseCFrame = self.wheelAttachment.WorldCFrame
	local axleCFrame = baseCFrame * CFrame.new(0,-self.oldSpringLength-self.attr.WheelRadius/2,0)
	local steerCFrame = CFrame.Angles(0,math.rad(self.steerAngle),0)
	local axleRotationCFrame = CFrame.Angles(self.axleRotation,0,0)

	self.instance.Model:PivotTo(axleCFrame * steerCFrame * axleRotationCFrame)
end
-- IS CLIENT SIDE!!!
function Wheel:UpdateForce(dt)
	self.vectorForce.Force = 
		self.suspensionForce + 
		self.sidewaysFrictionForce +
		self.forwardFrictionForce
end
-- IS CLIENT SIDE!!!
function Wheel:Anchor()
	for i, v in self.instance.Model:GetDescendants() do
		if v:IsA("BasePart") then
			v.Anchored = true
		end
	end
end
-- IS CLIENT SIDE!!!
function Wheel:HeartbeatUpdate(dt)
	if self.vehicle.data.networkOwner ~= game.Players.LocalPlayer then
		local rayLength = self.attr["SpringLength"] + self.attr["WheelRadius"]
		local raycast = workspace:Raycast(self.wheelAttachment.WorldPosition, Vector3.yAxis * -rayLength)
		local baseCFrame = self.wheelAttachment.WorldCFrame
		local axleCFrame = baseCFrame * CFrame.new(0,-((raycast and raycast.Distance or rayLength)-self.attr.WheelRadius/2),0)
		local steerCFrame = CFrame.Angles(0,math.rad(self.steerAngle),0)
		local axleRotationCFrame = CFrame.Angles(self.axleRotation,0,0)
		
		self.instance.Model:PivotTo(axleCFrame * steerCFrame * axleRotationCFrame)
	else
		self:UpdateModel(dt)
	end
end
-- IS CLIENT SIDE!!!
function Wheel:PreSimulationUpdateOwned(dt)
	self:UpdateSuspension(dt)
	self:UpdateInOutTorque(dt)
	self:UpdateWheel(dt)
	self:UpdateForce(dt)
end
-- IS CLIENT SIDE!!!!!
function Wheel:Start()
	self:Anchor()
end
-- IS CLIENT SIDE!!!!!
return Wheel
-- IS CLIENT SIDE!!!!!