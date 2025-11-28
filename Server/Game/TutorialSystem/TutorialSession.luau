local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local TutorialDataContainer = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialDataContainer)
local TutorialDataTypes = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialDataTypes)

local TutorialSession = {}

function TutorialSession.startSession(player : Player) : string
	local tutorialSessionID : string = tostring(player.UserId)
	local tutorialSession : TutorialDataTypes.TutorialSession = {}
	tutorialSession.State = "DestroyingObjects"
	tutorialSession.UserID = tostring(player.UserId)
	
	DataLibReplicator.dispatch(tutorialSessionID, tutorialSession)
		.action("NewSession")
		.to("TutorialDataContainer")
		.proceed()
	
	return tutorialSessionID
end

function TutorialSession.endSession(tutorialSessionID : string)
	DataLibReplicator.dispatch(tutorialSessionID)
		.action("EndSession")
		.to("TutorialDataContainer")
		.proceed()
end

function TutorialSession.changeSessionState(tutorialSessionID : string, nextState : TutorialDataTypes.TutorialState)
	DataLibReplicator.dispatch(tutorialSessionID, nextState)
		.action("ChangeState")
		.to("TutorialDataContainer")
		.proceed()
end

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
