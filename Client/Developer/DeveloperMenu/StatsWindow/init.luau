--!nocheck
local Iris = require(game.ReplicatedStorage.CommonUtils.Iris)
local State = require(script.Parent.State)
local UserProfileManager = require(game.ReplicatedStorage.Client.User.UserProfileManager)
local DeveloperMenuCommandPackets = require(game.ReplicatedStorage.Common.Packets.DeveloperMenuCommandPackets)
local EditableNumber = require(script.editableNumber)
local EditableAbilityStat = require(script.editableAbilityStat)
local PlayerNames, SelectedPlayer, SelectedPlayerProfile = require(script.states)()

local Players = game:GetService("Players")

local WindowName = "Player Stats"
local EnabledStateKey = `EnableWindow("{WindowName}")`

State[EnabledStateKey] = Iris.State(false)

return function()
	if State[EnabledStateKey]:get() then
		local window = Iris.Window {
			WindowName
		}
			local playerSelection = Iris.ComboArray({"Target Player"}, nil, PlayerNames)
			local playerName = playerSelection.state.index:get()
			
			if playerName ~= "No Selection" then
				local player = Players:FindFirstChild(playerName)
				
				SelectedPlayer:set(player)
			end
			
			local playerProfile = SelectedPlayerProfile:get()
			
			if playerProfile then
				Iris.Separator()

				EditableNumber(SelectedPlayer:get(), playerProfile, "money_in_backpack")
				EditableNumber(SelectedPlayer:get(), playerProfile, "money")
				EditableNumber(SelectedPlayer:get(), playerProfile, "level")
				EditableNumber(SelectedPlayer:get(), playerProfile, "rebirths")
				EditableNumber(SelectedPlayer:get(), playerProfile, "exp")
				EditableNumber(SelectedPlayer:get(), playerProfile, "daily_login")
				EditableNumber(SelectedPlayer:get(), playerProfile, "lucky_spins")
				
				Iris.Separator()
				
				EditableAbilityStat(SelectedPlayer:get(), playerProfile, "speed")
				EditableAbilityStat(SelectedPlayer:get(), playerProfile, "jump")
				EditableAbilityStat(SelectedPlayer:get(), playerProfile, "strength")
				EditableAbilityStat(SelectedPlayer:get(), playerProfile, "glide")
			end			
		Iris.End()
	end
end