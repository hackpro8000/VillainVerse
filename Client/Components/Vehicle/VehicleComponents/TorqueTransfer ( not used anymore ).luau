local VehicleComponentBase = require(script.Parent.Parent.VehicleComponentBase)

local TorqueTransfer = VehicleComponentBase(script.Name)

function TorqueTransfer:Construct()
	self.outputTorque = 5000
	self.connectedWheelObjects = {}
end

function TorqueTransfer:ConnectWheel(wheelObject)
	table.insert(self.connectedWheelObjects, wheelObject)
end

return TorqueTransfer
