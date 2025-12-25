local UserInputService = game:GetService("UserInputService")
local TouchControlsDriver = require(script.Parent.TouchControlsDriver)

local TouchControls = {}

function TouchControls.isEnabled() : boolean
    return TouchControlsDriver.isEnabled()
end



return TouchControls
