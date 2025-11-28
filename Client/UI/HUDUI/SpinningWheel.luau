--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SpinningWheel = require(ReplicatedStorage.Client.Components.SpinningWheel)
local HUDUIHelper = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIHelper)

HUDUIHelper.onStationButtonPressed("WheelSpin", function(isDown)
	if isDown then
		return
	end
	
	if not SpinningWheel.getActive() then
		return
	end
	
	SpinningWheel.getActive():TrySpin()
end)

return {}
