local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local LobbyDataContainer = require(ReplicatedStorage.Common.Game.LobbySystem.LobbyDataContainer)

Players.PlayerRemoving:Connect(function(player : Player)
	local userIDString = tostring(player.UserId)
	
	DataLibReplicator.dispatch(userIDString)
	.action("CleanUser")
	.to("LobbyDataContainer")
	.proceed()
end)

return nil
