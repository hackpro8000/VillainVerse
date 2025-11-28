local UserActionManager = require(game.ReplicatedStorage.Client.User.UserActionManager)

local ToolInput = {}

UserActionManager.createAction {
	Name = "ToolPrimary",
	Triggers = {
		Enum.UserInputType.MouseButton1
	}
}

UserActionManager.createAction {
	Name = "ToolSecondary",
	Triggers = {
		Enum.UserInputType.MouseButton2
	}
}

function ToolInput.bindToPrimary(callback)
	return UserActionManager.bindTo("ToolPrimary", callback)
end

function ToolInput.bindToSecondary(callback)
	return UserActionManager.bindTo("ToolSecondary", callback)
end

return ToolInput
