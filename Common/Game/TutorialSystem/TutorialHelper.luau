local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TutorialDataContainer = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialDataContainer)
local TutorialDataTypes = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialDataTypes)

local TutorialHelper = {}

function TutorialHelper.getPlayerSession(player : Player) : (string?, TutorialDataTypes.TutorialSession?)
	local tutorialSessionID = TutorialHelper.getPlayerSessionID(player)
	local tutorialSession = TutorialHelper.getSession(tutorialSessionID)
	
	if tutorialSession == nil then
		return nil, nil
	end
	
	return tutorialSessionID, tutorialSession
end

function TutorialHelper.getPlayerSessionID(player : Player) : string?
	return tostring(player.UserId)
end

function TutorialHelper.getSession(tutorialSessionID : string) : TutorialDataTypes.TutorialSession?
	return tutorialSessionID and TutorialDataContainer.Data.Sessions[tutorialSessionID]
end

return TutorialHelper
