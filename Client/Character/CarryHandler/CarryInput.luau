local UserActionManager = require(game.ReplicatedStorage.Client.User.UserActionManager)

UserActionManager.createAction {
	Name = "Carry/Drop",
	Triggers = {
		Enum.KeyCode.C
	}
}

UserActionManager.createAction {
	Name = "Throw",
	Triggers = {
		Enum.UserInputType.MouseButton1
	}
}

local CarryInput = {}

function CarryInput.bindToCarryHandler(carryHandler)
	carryHandler:AddToCleanup(UserActionManager.bindTo("Carry/Drop", function(input : InputObject)
		if input.UserInputState == Enum.UserInputState.Begin then
			carryHandler.carryTriggered()
		end
	end))
	
	carryHandler:AddToCleanup(UserActionManager.bindTo("Throw", function(input : InputObject)
		if input.UserInputState == Enum.UserInputState.Begin then
			carryHandler.throwTriggered()
		end
	end))
end

return CarryInput
