local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GlideDataTypes = require(script.Parent.GlideDataTypes)
local DataLib = require(ReplicatedStorage.TLib.DataLib)

local Actions, Data = {}, {
	Gliders = {} :: {[string] : GlideDataTypes.Glider}
}

Actions.addGlider = DataLib.Action(function(gliderID : string, glider : GlideDataTypes.Glider)
	assert(gliderID, "No glider ID was provided!")
	assert(glider, "Glider cannot be nil!")

	Data.Gliders[gliderID] = glider
end)

Actions.removeGlider = DataLib.Action(function(gliderID : string)
	assert(gliderID, "No glider ID was provided!")

	Data.Gliders[gliderID] = nil
end)

Actions.enableGlider = DataLib.Action(function(gliderID : string)
	assert(gliderID, "No glider ID was provided!")

	Data.Gliders[gliderID].isEnabled = true
end)

Actions.disableGlider = DataLib.Action(function(gliderID : string)
	assert(gliderID, "No glider ID was provided!")

	Data.Gliders[gliderID].isEnabled = false
end)

Actions.startGlide = DataLib.Action(function(gliderID : string)
	assert(gliderID, "No glider ID was provided!")

	Data.Gliders[gliderID].isGliding = true
end)

Actions.endGlide = DataLib.Action(function(gliderID : string)
	assert(gliderID, "No glider ID was provided!")

	Data.Gliders[gliderID].isGliding = false
end)

return DataLib.StateContainer(Actions, Data)
:SetTag("NetworkDiscriminator", "GlideState")
:AddToNetwork()
