local VehicleComponentBase = require(script.Parent.Parent.VehicleComponentBase)

local Players = game:GetService("Players")

local PlayerController = VehicleComponentBase(script.Name)

function PlayerController:Construct()
	self.driverSeat = self.vehicle:FindFirstComponent("DriverSeat")
end

function PlayerController:GetPlayer()
	local occupant = self.driverSeat and self.driverSeat.instance.Seat.Occupant
	local player = Players:GetPlayerFromCharacter(occupant and occupant.Parent)
	
	return player
end

function PlayerController:HeartbeatUpdate(dt)
	self.vehicle.setValue({"networkOwner"}, self:GetPlayer())
end

return PlayerController
