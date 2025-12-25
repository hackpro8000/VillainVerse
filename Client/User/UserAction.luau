local ReplicatedStorage = game:GetService("ReplicatedStorage")
export type UserActionDef = {
	Name : string,
	Triggers : {Enum.UserInputType | Enum.KeyCode},
	ActivateWhenTextboxFocused : boolean
}

local ConstructibleClass = require(game.ReplicatedStorage.CommonUtils.ConstructibleClass)
local OrderedSignal = require(ReplicatedStorage.TLib.OrderedSignal)

local UserActionClass, UserAction = ConstructibleClass()

function UserActionClass.__call(tbl, def : UserActionDef)
	local self = setmetatable({}, UserAction)
	
	self.Name = def.Name
	self.Triggers = def.Triggers or {}
	self.ActivateWhenTextboxFocused = def.ActivateWhenTextboxFocused or false
	self.OnTrigger = OrderedSignal.new()
	self.state = false
	
	return self
end

return UserAction
