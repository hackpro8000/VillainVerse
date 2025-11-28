local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TutorialDataContainer = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialDataContainer)
local TutorialDataTypes = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialDataTypes)
local TutorialEvents = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialEvents)

TutorialDataContainer:OnActionDone("NewSession", function(tutorialSessionID : string, tutorialSession : TutorialDataTypes.TutorialSession)
    TutorialEvents.OnNewSession:Fire(tutorialSessionID, tutorialSession)
end)

TutorialDataContainer:OnActionDone("EndSession", function(tutorialSessionID : string)
    TutorialEvents.OnSessionEnd:Fire(tutorialSessionID)
end)

TutorialDataContainer:OnActionDone("ChangeState", function(tutorialSessionID : string, state : TutorialDataTypes.TutorialState)
    TutorialEvents.OnStateChanged:Fire(tutorialSessionID, state)
end)

return nil
