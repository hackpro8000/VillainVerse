local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLib = require(ReplicatedStorage.TLib.DataLib)
local DataLibTypes = require(ReplicatedStorage.TLib.DataLib.DataLibTypes)
local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local TutorialDataTypes = require(script.Parent.TutorialDataTypes)
local TimeLib = require(ReplicatedStorage.TLib.TimeLib)

local Data = {
	Sessions = {} :: {[string] : TutorialDataTypes.TutorialSession}
}
local TutorialDataContainer : DataLibTypes.DataContainer<typeof(Data)> = DataLib.DataContainer(Data)
local Actions = {} :: DataLibTypes.ActionObject<typeof(Data)>

function Actions:ChangeState(tutorialSessionID : string, nextState : TutorialDataTypes.TutorialState)
	assert(tutorialSessionID, "Parameter `tutorialSessionID` must not be nil!")
	assert(self.Data.Sessions[tutorialSessionID], `Couldn't find tutorial session {tutorialSessionID}!`)
	
	self:Set(
		DataLib.Path("Sessions", tutorialSessionID, "State"),
		nextState
	)
end

function Actions:NewSession(tutorialSessionID : string, tutorialSession : TutorialDataTypes.TutorialSession)
	assert(tutorialSessionID, "Parameter `tutorialSessionID` must not be nil!")
	assert(tutorialSession, "Parameter `tutorialSession` must not be nil!")
	
	self:Set(
		DataLib.Path("Sessions", tutorialSessionID),
		tutorialSession
	)
end

function Actions:EndSession(tutorialSessionID : string)
	assert(tutorialSessionID, "Parameter `tutorialSessionID` must not be nil!")
	
	self:Set(
		DataLib.Path("Sessions", tutorialSessionID),
		nil
	)
end

TutorialDataContainer:SetActionsFromObject(Actions)
DataLibReplicator.addDataContainer("TutorialDataContainer", TutorialDataContainer)

return TutorialDataContainer