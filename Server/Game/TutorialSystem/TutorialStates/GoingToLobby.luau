local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local TutorialSession = require(ServerScriptService.Server.Game.TutorialSystem.TutorialSession)
local LobbyDataContainer = require(ReplicatedStorage.Common.Game.LobbySystem.LobbyDataContainer)

LobbyDataContainer:OnActionDone("UserEnter", function(userIDString : string)
    local tutorialSession = TutorialSession.getSession(userIDString)
    
    if tutorialSession == nil then
        return
    end

    if tutorialSession.State ~= "GoingToLobby" then
        return
    end

    TutorialSession.changeSessionState(userIDString, "SellingEarnings")
end)

return nil
