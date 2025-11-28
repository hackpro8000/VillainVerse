local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local LobbyDataContainer = require(ReplicatedStorage.Common.Game.LobbySystem.LobbyDataContainer)
local TimeLib = require(ReplicatedStorage.TLib.TimeLib)

RunService.Heartbeat:Connect(function()
	for userIDString : string, teleportDate : number in LobbyDataContainer.Data.UsersTeleporting do
		if TimeLib.getTime() < teleportDate then
			continue
		end
		
		DataLibReplicator.dispatch(userIDString)
		.action("UserEnter")
		.to("LobbyDataContainer")
		.proceed()
	end
end)

return nil
