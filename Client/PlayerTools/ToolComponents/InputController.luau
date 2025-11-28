local CommonPackages = game.ReplicatedStorage.Packages
local Client = game.ReplicatedStorage.Client

local UserActionManager = require(Client.User.UserActionManager)
local Signal = require(CommonPackages.Signal)
local ToolComponent = require("../ToolComponent")

local InputController = ToolComponent("InputController")

function InputController:BindPrimary(callback)
	return self:AddTemp(UserActionManager.bindTo("ToolPrimary", callback))
end

function InputController:BindSecondary(callback)
	return self:AddTemp(UserActionManager.bindTo("ToolSecondary", callback))
end

return InputController
