local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local TutorialDataContainer = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialDataContainer)
local TutorialDataTypes = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialDataTypes)
local PlayerProfileDataContainer = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataContainer)
local TutorialSession = require(ServerScriptService.Server.Game.TutorialSystem.TutorialSession)
local PlayerProfile = require(ServerScriptService.Server.PlayerProfileSystem.PlayerProfile)

TutorialDataContainer:OnActionDone("ChangeState", function(tutorialSessionID : string, state : TutorialDataTypes.TutorialState)
    if state == "Complete" then
        PlayerProfile:Dispatch("CompleteTutorial", tutorialSessionID)

        task.delay(3, function()
            TutorialSession.endSession(tutorialSessionID)
        end)
    end
end)

return nil
