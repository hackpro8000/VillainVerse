local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NetLibClient = require(ReplicatedStorage.TLib.NetLib.NetLibClient)

local RE_StartTeleport = NetLibClient.RemoteEvent("LobbySystem/StartTeleport")
local RE_StopTeleport = NetLibClient.RemoteEvent("LobbySystem/StopTeleport")
local RE_ExitLobby = NetLibClient.RemoteEvent("LobbySystem/ExitLobby")

local LobbyNetworker = {}

function LobbyNetworker.startTeleport()
	RE_StartTeleport:FireServer()
end

function LobbyNetworker.stopTeleport()
	RE_StopTeleport:FireServer()
end

function LobbyNetworker.exitLobby()
	RE_ExitLobby:FireServer()
end

return LobbyNetworker
