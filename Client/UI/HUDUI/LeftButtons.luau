--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HUDUIViewer = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIViewer)
local HUDUIDataContainer = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIDataContainer)
local ButtonAnimated1 = require(ReplicatedStorage.Client.UI.UIComponents.ButtonAnimated1)

for _, MenuName in {"Shop", "Rebirth", "Reward"} do
	local button = HUDUIViewer.InteractionContext:GetButton(`LeftSide/{MenuName}`)
	ButtonAnimated1(button)
	
	button:ListenLMB(function(isDown)
		if isDown then
			return
		end
		
		HUDUIDataContainer:DoAction("SetCurrentMenu", `{MenuName}Menu`)
	end)
end

return {}