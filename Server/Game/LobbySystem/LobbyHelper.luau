local TELEPORT_DELAY = 10

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local LobbyDataContainer = require(ReplicatedStorage.Common.Game.LobbySystem.LobbyDataContainer)
local TimeLib = require(ReplicatedStorage.TLib.TimeLib)

local LobbyHelper = {}

function LobbyHelper.startTeleport(player)
	local userIDString = tostring(player.UserId)
	
	DataLibReplicator.dispatch(userIDString, TimeLib.getTime() + TELEPORT_DELAY)
	.action("StartUserTeleport")
	.to("LobbyDataContainer")
	.proceed()
end

function LobbyHelper.stopTeleport(player)
	local userIDString = tostring(player.UserId)

	DataLibReplicator.dispatch(userIDString)
	.action("StartUserTeleport")
	.to("LobbyDataContainer")
	.proceed()
end

return LobbyHelper
