export type UserActionDef = {
	Name : string,
	Triggers : {Enum.UserInputType | Enum.KeyCode},
	ActivateWhenTextboxFocused : boolean
}

local ConstructibleClass = require(game.ReplicatedStorage.CommonUtils.ConstructibleClass)
local Signal = require(game.ReplicatedStorage.Packages.Signal)

local UserActionClass, UserAction = ConstructibleClass()

function UserActionClass.__call(tbl, def : UserActionDef)
	local self = setmetatable({}, UserAction)
	
	self.Name = def.Name
	self.Triggers = def.Triggers
	self.ActivateWhenTextboxFocused = def.ActivateWhenTextboxFocused or false
	self.OnTrigger = Signal.new()
	self.state = false
	
	return self
end

return UserAction
