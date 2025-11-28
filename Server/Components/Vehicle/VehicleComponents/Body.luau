local VehicleComponentBase = require(script.Parent.Parent.VehicleComponentBase)

local Body = VehicleComponentBase(script.Name)

function Body:ApplyColor(color)
	for i, v in self.instance.Model:GetDescendants() do
		if v:IsA("BasePart") then
			if v:GetAttribute("IsColored") then
				v.Color = color
			end
		end
	end
end

function Body:Construct()
	self.vehicle:WeldModelToRoot(self.instance.Model)
end

return Body
