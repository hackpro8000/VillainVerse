local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TutorialDataTypes = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialDataTypes)
local OrderedSignal = require(ReplicatedStorage.TLib.OrderedSignal)
local OrderedSignalTypes = require(ReplicatedStorage.TLib.OrderedSignal.OrderedSignalTypes)

return {
    OnNewSession = OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(tutorialSessionID : string, tutorialSession : TutorialDataTypes.TutorialSession) -> ()>,
    OnSessionEnd = OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(tutorialSessionID : string) -> ()>,
    OnStateChanged = OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(tutorialSessionID : string, state : TutorialDataTypes.TutorialState) -> ()>
}