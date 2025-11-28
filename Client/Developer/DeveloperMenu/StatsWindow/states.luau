--!nocheck
local Iris = require(game.ReplicatedStorage.CommonUtils.Iris)
local UserProfileManager = require(game.ReplicatedStorage.Client.User.UserProfileManager)

local Players = game:GetService("Players")

local PlayerNames = {}
local SelectedPlayer = Iris.State()
local SelectedPlayerProfile = Iris.ComputedState(SelectedPlayer, function(player)
	return player and UserProfileManager.fetch(player):expect()
end)

local function UpdatePlayerNames()
	table.clear(PlayerNames)

	for _, player in Players:GetPlayers() do
		table.insert(PlayerNames, player.Name)
	end
end

UpdatePlayerNames()
Players.PlayerAdded:Connect(UpdatePlayerNames)
Players.PlayerRemoving:Connect(UpdatePlayerNames)

return function()
	return PlayerNames, SelectedPlayer, SelectedPlayerProfile
end