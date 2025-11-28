local VehicleComponentBase = {}
VehicleComponentBase.__index = VehicleComponentBase

function VehicleComponentBase:CreateData()
	
end

function VehicleComponentBase:Construct()
	
end

function VehicleComponentBase:Start()
	
end

function VehicleComponentBase:HeartbeatUpdate()
	
end

function VehicleComponentBase:HeartbeatUpdateOwned()
	
end

function VehicleComponentBase:PreSimulationUpdate()
	
end

function VehicleComponentBase:PreSimulationUpdateOwned()

end

function VehicleComponentBase:PreDestruction()
	
end

function VehicleComponentBase:PostDestruction()
	
end

function VehicleComponentBase:GetAttribute(name)
	return self.instance:GetAttribute(name)
end

function VehicleComponentBase:GetData()
	return self.vehicle.data.vehicleComponentData[self.id]
end

function VehicleComponentBase:WriteToData(method, path, ...)
	return self.vehicle[method]({"vehicleComponentData", unpack(path)}, ...)
end

function VehicleComponentBase:_newObject(vehicle, vehicleComponentInstance)
	local componentId = vehicleComponentInstance.Name
	local newObject = setmetatable({}, self)
	
	newObject.vehicle = vehicle
	newObject.instance = vehicleComponentInstance
	newObject.id = componentId
	
	return newObject
end

return function(componentType)
	local self = setmetatable({}, VehicleComponentBase)
	self.__index = self
	self.componentType = componentType

	return self
end
