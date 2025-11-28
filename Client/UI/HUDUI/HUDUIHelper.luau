--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HUDUIViewer = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIViewer)
local HUDUIDataContainer = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIDataContainer)

local HUDUIHelper = {}

function HUDUIHelper.showStationButton(buttonID)
	HUDUIViewer.InteractionContext:GetButton(buttonID).buttonInstance.Visible = true
end

function HUDUIHelper.hideStationButton(buttonID)
	HUDUIViewer.InteractionContext:GetButton(buttonID).buttonInstance.Visible = false
end

function HUDUIHelper.onStationButtonPressed(buttonID, callback)
	return HUDUIViewer.InteractionContext:GetButton(buttonID):ListenLMB(callback)
end

function HUDUIHelper.setHeaderText(text : string)
	HUDUIViewer:SetLabel("HeaderText", text)
end

function HUDUIHelper.setHeaderVisibility(visibility : boolean)
	HUDUIViewer:SetLabelVisible("HeaderText", visibility)
end

function HUDUIHelper.onMenuOpen(menu, callback)
	return HUDUIDataContainer:OnActionDone("SetCurrentMenu", function(newMenu)
		if menu == newMenu then
			callback()
		end
	end)
end

function HUDUIHelper.onMenuClose(menu, callback)
	return HUDUIDataContainer:OnActionDone("SetCurrentMenu", function(newMenu)
		if menu ~= newMenu then
			callback()
		end
	end)
end

function HUDUIHelper.defineMenu()
	local menuDefinition = {
		MenuName = "None",
	}
	
	function menuDefinition.setName(name : string)
		menuDefinition.MenuName = name
		
		return menuDefinition
	end
	
	function menuDefinition.setOpenHandler(handlerFn : () -> ())
		menuDefinition.OnMenuOpenConnection = HUDUIHelper.onMenuOpen(
			menuDefinition.MenuName, 
			handlerFn
		)
		
		return menuDefinition
	end
	
	function menuDefinition.setCloseHandler(handlerFn : () -> ())
		menuDefinition.OnMenuCloseConnection = HUDUIHelper.onMenuClose(
			menuDefinition.MenuName,
			handlerFn
		)
		
		return menuDefinition
	end
	
	return menuDefinition
end

return HUDUIHelper
