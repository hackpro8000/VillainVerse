local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local TutorialDataContainer = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialDataContainer)
local PlayerProfileDataContainer = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataContainer)
local TutorialSession = require(ServerScriptService.Server.Game.TutorialSystem.TutorialSession)

PlayerProfileDataContainer:OnActionDone("SellBackpackMoney", function(userIDString : string)
    local tutorialSession = TutorialSession.getSession(userIDString)

    if tutorialSession == nil then
        return
    end

    if tutorialSession.State ~= "SellingEarnings" then
        return
    end

    TutorialSession.changeSessionState(userIDString, "Upgrading")
end)

return nil
