local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local TutorialDataContainer = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialDataContainer)
local TutorialDataTypes = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialDataTypes)

local TutorialSession = {}

function TutorialSession.getPlayerSession(player : Player) : (string?, TutorialDataTypes.TutorialSession?)
	local tutorialSessionID = TutorialSession.getPlayerSessionID(player)
	local tutorialSession = TutorialSession.getSession(tutorialSessionID)
	
	if tutorialSession == nil then
		return nil, nil
	end
	
	return tutorialSessionID, tutorialSession
end

function TutorialSession.getPlayerSessionID(player : Player) : string?
	return tostring(player.UserId)
end

function TutorialSession.getSession(tutorialSessionID : string) : TutorialDataTypes.TutorialSession?
	return TutorialDataContainer.Data.Sessions[tutorialSessionID]
end

return TutorialSession
