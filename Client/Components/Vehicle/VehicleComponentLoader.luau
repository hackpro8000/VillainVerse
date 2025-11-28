local Loader = require(game.ReplicatedStorage.Packages.Loader)

local VehicleComponentLoader = {}
local LoadedComponents = nil

function VehicleComponentLoader.get()
	if not LoadedComponents then
		LoadedComponents = Loader.LoadChildren(script.Parent.VehicleComponents)
	end
	return LoadedComponents
end

return VehicleComponentLoader
