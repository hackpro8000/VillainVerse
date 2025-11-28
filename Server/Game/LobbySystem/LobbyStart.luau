local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local LobbyDataContainer = require(ReplicatedStorage.Common.Game.LobbySystem.LobbyDataContainer)
local TimeLib = require(ReplicatedStorage.TLib.TimeLib)
local UserProfileManager = require(ServerScriptService.Server.User.UserProfileManager)

local function onPlayerAdded(player : Player)
	local userIDString = tostring(player.UserId)

	UserProfileManager.fetch(player):andThen(function(profile)
		if profile.Data.should_take_tutorial then
			return
		end
		
		DataLibReplicator.dispatch(userIDString)
		.action("UserEnter")
		.to("LobbyDataContainer")
		.proceed()
	end)
end

for _, player in Players:GetPlayers() do task.spawn(onPlayerAdded) end
Players.PlayerAdded:Connect(onPlayerAdded)

return nil
