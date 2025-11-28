local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local TutorialDataContainer = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialDataContainer)
local PlayerProfileDataContainer = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataContainer)
local TutorialSession = require(ServerScriptService.Server.Game.TutorialSystem.TutorialSession)

PlayerProfileDataContainer:OnActionDone("PurchaseWeapon", function(userIDString : string)
    local tutorialSession = TutorialSession.getSession(userIDString)

    if tutorialSession == nil then
        return
    end

    if tutorialSession.State ~= "Upgrading" then
        return
    end

    TutorialSession.changeSessionState(userIDString, "Complete")
end)

TutorialDataContainer:OnActionDone("ChangeState", print)

return nil
