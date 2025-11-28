local VehicleComponentBase = require(script.Parent.Parent.VehicleComponentBase)

local Engine = VehicleComponentBase(script.Name)

local function evalNS(sequence: NumberSequence, time: number)
	if time == 0 then
		return sequence.Keypoints[1].Value
	elseif time == 1 then
		return sequence.Keypoints[#sequence.Keypoints].Value
	end

	for i = 1, #sequence.Keypoints - 1 do
		local currKeypoint = sequence.Keypoints[i]
		local nextKeypoint = sequence.Keypoints[i + 1]
		if time >= currKeypoint.Time and time < nextKeypoint.Time then
			local alpha = (time - currKeypoint.Time) / (nextKeypoint.Time - currKeypoint.Time)
			return currKeypoint.Value + (nextKeypoint.Value - currKeypoint.Value) * alpha
		end
	end

	return 0
end

function Engine:LoadTransmission()
	self.transmission = self.vehicle:FindFirstComponent(self.attr["TransmissionId"])

	if self.transmission then
		self.transmissionAttr = self.transmission.instance:GetAttributes()
	else
		warn(`{self.vehicle.instance.Name} {self.id} requires a valid transmission id!`)
	end
end

function Engine:PreloadAttributes()
	self.attr = self.instance:GetAttributes()
	self.vehicleAttr = self.vehicle.instance.Main:GetAttributes()
end

function Engine:Construct()
	self:PreloadAttributes()
	self.throttle = 0
	self.outTorque = 0
	self.oldRPM = 0
	self.rpm = 0
	self.ignition = 1
	self.instance.SoundSource.Sound.Playing = true
	self.vehicle:WeldToRoot(self.instance.SoundSource)
end

function Engine:Start()
	self:LoadTransmission()
end

function Engine:HeartbeatUpdateOwned(dt)
	self.instance.SoundSource.Sound.Pitch = self.rpm/3000
	self.instance.SoundSource.Sound.Distortion.Level = self.throttle * 0.1
	self.instance.SoundSource.Sound.EQ.LowGain = self.throttle * 20
	self.instance.SoundSource.Sound.EQ.HighGain = self.throttle * 20
	self.instance.SoundSource.Sound.EQ.MidGain = self.throttle * 20

	local minRPM = self.attr["IdleRPM"] * self.ignition
	local idlerTorque = self.attr["EngineIdlerTorque"] * math.max(0, 1-self.rpm/minRPM)
	local accelerationTorque = self.attr["EngineTorqueBase"] * evalNS(self.attr["TorqueCurve"], self.rpm/self.attr["MaxRPM"]) * self.throttle
	local decelerationTorque = self.attr["EngineResistanceTorque"] * (1-self.throttle) * math.clamp(math.sign(self.rpm - minRPM), 0, 1)
	local torque = accelerationTorque
	local rpmAcceleration = (torque + idlerTorque - decelerationTorque - self.transmission.feedbackTorque)/self.attr["EngineInertia"]
	local rpmChange = rpmAcceleration * dt

	self.oldRPM = self.rpm
	self.rpm = math.clamp(self.rpm + rpmChange, 0, self.attr["MaxRPM"])
	self.outTorque = torque
	self.transmission.inRPM = self.rpm
	self.transmission.inTorque = self.outTorque
end

return Engine
