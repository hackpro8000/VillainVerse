local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local TutorialSession = require(ServerScriptService.Server.Game.TutorialSystem.TutorialSession)
local AllBackpacks = require(ReplicatedStorage.Common.Configuration.BackpackConfiguration.AllBackpacks)
local PlayerProfileDataContainer = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataContainer)

PlayerProfileDataContainer:OnActionDone("FillBackpack", function(userIDString : string)
    local profile = PlayerProfileDataContainer.Data.PlayerProfiles[userIDString]
    local backpackConf = AllBackpacks[profile.equipped_backpack]

    if profile.money_in_backpack >= backpackConf.Capacity then
        local tutorialSession = TutorialSession.getSession(userIDString)

        print(tutorialSession)

        if tutorialSession == nil then
            return
        end

        if tutorialSession.State ~= "DestroyingObjects" then
            return
        end

        TutorialSession.changeSessionState(userIDString, "GoingToLobby")
    end
end)

return nil
