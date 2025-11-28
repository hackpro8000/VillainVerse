local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLib = require(ReplicatedStorage.TLib.DataLib)
local DataLibTypes = require(ReplicatedStorage.TLib.DataLib.DataLibTypes)
local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local LobbyDataTypes = require(script.Parent.LobbyDataTypes)
local TimeLib = require(ReplicatedStorage.TLib.TimeLib)

local Data = {
	UserTeleportationData = {} :: {[string] : LobbyDataTypes.TeleportationData},
	UsersTeleporting = {} :: {[string] : number},
	UsersInLobby = {} :: {[string] : boolean}
}
local LobbyDataContainer : DataLibTypes.DataContainer<typeof(Data)> = DataLib.DataContainer(Data)
local Actions = {} :: DataLibTypes.ActionObject<typeof(Data)>

function Actions:StartUserTeleport(userID : string, teleportDate : number)
	assert(userID, "UserID cannot be nil!")
	
	self:Set(
		DataLib.Path("UsersTeleporting", userID),
		teleportDate
	)
end

function Actions:StopUserTeleport(userID : string)
	assert(userID, "UserID cannot be nil!")
	
	self:Set(
		DataLib.Path("UsersTeleporting", userID),
		nil
	)
end

function Actions:UserEnter(userID : string)
	assert(userID, "UserID cannot be nil!")
	print(userID)

	self:DoAction("StopUserTeleport", userID)
	self:Set(
		DataLib.Path("UsersInLobby", userID),
		true
	)
end

function Actions:UserExit(userID : string)
	assert(userID, "UserID cannot be nil!")
	
	self:Set(
		DataLib.Path("UsersInLobby", userID),
		nil
	)
end

function Actions:CleanUser(userID : string)
	assert(userID, "UserID cannot be nil!")
	
	self:DoAction("UserExit", userID)
	self:DoAction("StopUserTeleport", userID)
end

LobbyDataContainer:SetActionsFromObject(Actions)
DataLibReplicator.addDataContainer("LobbyDataContainer", LobbyDataContainer)
return LobbyDataContainer