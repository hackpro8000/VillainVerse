local VehicleComponentBase = require(script.Parent.Parent.VehicleComponentBase)

local Body = VehicleComponentBase(script.Name)

function Body:Construct()
	self.vehicle:WeldModelToRoot(self.instance.Model)
end

return Body
