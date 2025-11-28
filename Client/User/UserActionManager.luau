local UserActionManager = {}
local UserAction = require(script.Parent.UserAction)
local UserInputService = game:GetService("UserInputService")

local ActionMemory = {}
local ActionDisabledOverrides = {}

local function isActionDisabled(action)
	if ActionDisabledOverrides[action.Name] then
		for _, v in pairs(ActionDisabledOverrides[action.Name]) do
			return true
		end
	end
	
	return false
end

function UserActionManager.isActionDisabled(actionName)
	assert(ActionMemory[actionName], "Invalid action.")
	return isActionDisabled(ActionMemory[actionName])
end

function UserActionManager.getAction(actionName)
	assert(ActionMemory[actionName], "Invalid action.")
	return ActionMemory[actionName]
end

function UserActionManager.bindTo(actionName, callback)
	assert(ActionMemory[actionName], "Invalid action.")
	
	return ActionMemory[actionName].OnTrigger:Connect(callback)
end

function UserActionManager.activateAction(actionName, ...)
	assert(ActionMemory[actionName], "Invalid action.")
	
	local action = ActionMemory[actionName]
	
	if isActionDisabled(action) then
		return
	end
	
	action.OnTrigger:Fire(...)
end

function UserActionManager.createAction(def : UserAction.UserActionDef)
	local action = UserAction(def)
	
	ActionMemory[action.Name] = action
	
	return action
end

function UserActionManager.disableAction(overrideName, actionName)
	assert(ActionMemory[actionName], "Invalid action.")
	
	if not ActionDisabledOverrides[actionName] then
		ActionDisabledOverrides[actionName] = {}
	end
	
	ActionDisabledOverrides[actionName][overrideName] = true
end

function UserActionManager.enableAction(overrideName, actionName)
	assert(ActionMemory[actionName], "Invalid action.")
	
	if ActionDisabledOverrides[actionName] then
		ActionDisabledOverrides[actionName] = {}
	end
	
	ActionDisabledOverrides[actionName][overrideName] = nil
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	for _, action in pairs(ActionMemory) do
		if not action.ActivateWhenTextboxFocused then
			if UserInputService:GetFocusedTextBox() then
				continue
			end
		end
		
		for _, trigger in action.Triggers do
			if trigger == input.KeyCode then
				action.OnTrigger:Fire(input)
				action.state = true
			elseif trigger == input.UserInputType then
				action.OnTrigger:Fire(input)
				action.state = true
			end
		end
	end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
	for _, action in pairs(ActionMemory) do
		if not action.ActivateWhenTextboxFocused then
			if UserInputService:GetFocusedTextBox() then
				continue
			end
		end
		
		for _, trigger in action.Triggers do
			if trigger == input.KeyCode then
				action.OnTrigger:Fire(input)
				action.state = false
			elseif trigger == input.UserInputType then
				action.OnTrigger:Fire(input)
				action.state = false
			end
		end
	end
end)

export type UserActionDef = UserAction.UserActionDef

return UserActionManager