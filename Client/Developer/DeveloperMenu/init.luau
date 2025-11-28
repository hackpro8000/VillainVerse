local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages

local DeveloperMenuPackets = require(Common.Packets.DeveloperMenuPackets)
local Iris = require(game.ReplicatedStorage.CommonUtils.Iris)
local UserActionManager = require(game.ReplicatedStorage.Client.User.UserActionManager)
local Loader = require(CommonPackages.Loader)
local Startup = require(Common.Startup)
local State = require(script.State)
local StatsWindow = require(script.StatsWindow)
local TopBar = require(script.TopBar)

State.Enabled = Iris.State(false)

local DeveloperMenu = {}

Startup.RegStart(function()
	if DeveloperMenuPackets.queries.hasPermission.invoke() then
		warn(`Developer Menu Access Granted.`)

		UserActionManager.createAction {
			Name = "ToggleDeveloperMenu",
			Triggers = {
				Enum.KeyCode.Semicolon
			}
		}

		UserActionManager.bindTo("ToggleDeveloperMenu", function(inputObject)
			if inputObject.UserInputState == Enum.UserInputState.Begin then
				State.Enabled:set(not State.Enabled:get())
			end
		end)
		
		Iris:Connect(function()
			if State.Enabled:get() then
				TopBar()
				StatsWindow()
			end
		end)
	end
end)

return DeveloperMenu
