local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Promise = require(game.ReplicatedStorage.Packages.Promise)
local Signal = require(game.ReplicatedStorage.Packages.Signal)

local VehicleComponentBase = {}
VehicleComponentBase.__index = VehicleComponentBase

function VehicleComponentBase:CreateData()
	
end

function VehicleComponentBase:_construct()
	self:Construct()
	self.onConstruct:Fire(self)
	self._hasConstructed = true
end

function VehicleComponentBase:Construct()
	
end

function VehicleComponentBase:_start()
	self:Start()
	self.onStart:Fire(self)
	self._hasStarted = true
end

function VehicleComponentBase:Start()
	
end

function VehicleComponentBase:HeartbeatUpdate()
	
end

function VehicleComponentBase:HeartbeatUpdateOwned()
	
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

return function(componentType) : setmetatable<{}, typeof(VehicleComponentBase)>
	local self = setmetatable({}, VehicleComponentBase)
	self.__index = self
	self._hasConstructed = false
	self._hasStarted = false
	self.componentType = componentType
	self.onConstruct = Signal.new()
	self.onStart = Signal.new()
	
	function self.constructed()
		if self._hasConstructed then
			return Promise.resolve(self)
		end
		
		return Promise.fromEvent(self.onConstruct)
	end
	
	function self.started()
		if self._hasStarted then
			return Promise.resolve(self)
		end
		
		return Promise.fromEvent(self.onStart)
	end
	
	return self
end
