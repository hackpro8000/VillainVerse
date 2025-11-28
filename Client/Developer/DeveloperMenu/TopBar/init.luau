local Iris = require(game.ReplicatedStorage.CommonUtils.Iris)
local MenuBar = require(script.MenuBar)

return function()
	local topBarWindow = Iris.Window({
		"TopBarWindow",
		nil,
		true,
		true,
		true,
		true,
		true,
		true
	})
		topBarWindow.state.position:set(Vector2.zero)
		topBarWindow.state.size:set(Vector2.new(workspace.CurrentCamera.ViewportSize.X, 50))
		MenuBar()
	Iris.End()
end