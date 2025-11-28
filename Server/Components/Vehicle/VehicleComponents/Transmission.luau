local VehicleComponentBase = require(script.Parent.Parent.VehicleComponentBase)

local Gearboxes = game.ReplicatedStorage.Common.Configuration.VehicleConfiguration.Gearboxes
local Transmission = VehicleComponentBase(script.Name)

function Transmission:Construct()
	self.vehicleAttr = self.vehicle.instance.Main:GetAttributes()
	self.attr = self.instance:GetAttributes()
	self.wheelController = self.vehicle:FindFirstComponent(self.attr["WheelControllerId"])
	self.clutchEngagement = 1
	self.inTorque = 0
	self.outTorque = 0
	self.feedbackTorque = 0
	self.feedbackTorqueRaw = 0
	self.feedbackRPM = 0
	self.inRPM = 0
	self.outRPM = 0
	self.currentGear = 1
	self.gearboxConfiguration = require(Gearboxes:FindFirstChild(self.attr["GearboxConfiguration"]))
end

function Transmission:GetGearRatio()
	return self.gearboxConfiguration[self.currentGear]
end

function Transmission:HeartbeatUpdate(dt)
	local gearRatio = self:GetGearRatio()
		
	self.outRPM = self.inRPM / gearRatio / self.attr["FinalDriveRatio"]
	self.outTorque = (self.outRPM - -self.wheelController.averagePoweredWheelRPM) * self.clutchEngagement * math.abs(gearRatio) * self.attr["FinalDriveRatio"] * self.attr["ClutchEffectiveness"] * dt
	self.wheelController.inRPM = self.outRPM
	self.wheelController.inTorque = self.outTorque
	self.feedbackRPM = self.wheelController.averagePoweredWheelRPM * gearRatio * self.attr["FinalDriveRatio"]
	self.feedbackTorque = self.wheelController.feedbackTorque * gearRatio * self.clutchEngagement * self.attr["FinalDriveRatio"] * self.attr["ClutchEffectiveness"] * 50 * dt
	self.feedbackTorqueRaw = self.wheelController.feedbackTorque * gearRatio * self.attr["FinalDriveRatio"] * self.attr["ClutchEffectiveness"] * 50 * dt
end

return Transmission
