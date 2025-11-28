--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local StationButtonAnimations = {}

local HUDUIViewer = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIViewer)
local ButtonAnimated1 = require(ReplicatedStorage.Client.UI.UIComponents.ButtonAnimated1)

for _, buttonID in {"BagShop", "GadgetShop", "PowerStation", "WeaponShop", "WheelSpin"} do
	ButtonAnimated1(HUDUIViewer.InteractionContext:GetButton(buttonID))
end

return StationButtonAnimations
