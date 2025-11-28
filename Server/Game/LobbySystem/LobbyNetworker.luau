local TELEPORT_DELAY = 10

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local LobbyDataContainer = require(ReplicatedStorage.Common.Game.LobbySystem.LobbyDataContainer)
local LobbyHelper = require(script.Parent.LobbyHelper)
local NetLibServer = require(ReplicatedStorage.TLib.NetLib.NetLibServer)
local TimeLib = require(ReplicatedStorage.TLib.TimeLib)

local RE_StartTeleport = NetLibServer.RemoteEvent("LobbySystem/StartTeleport")
local RE_StopTeleport = NetLibServer.RemoteEvent("LobbySystem/StopTeleport")
local RE_ExitLobby = NetLibServer.RemoteEvent("LobbySystem/ExitLobby")

local LobbyNetworker = {}

RE_StartTeleport.OnServerEvent:Connect(function(player)
	LobbyHelper.startTeleport(player)
end)

RE_StopTeleport.OnServerEvent:Connect(function(player)
	LobbyHelper.stopTeleport(player)
end)

RE_ExitLobby.OnServerEvent:Connect(function(player)
	DataLibReplicator.dispatch(tostring(player.UserId))
	.action("CleanUser")
	.to("LobbyDataContainer")
	.proceed()
end)

return LobbyNetworker
