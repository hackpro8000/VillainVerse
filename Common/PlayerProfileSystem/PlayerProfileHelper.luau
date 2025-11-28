local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerProfileDataContainer = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataContainer)
local PlayerProfileDataTypes = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataTypes)
local PromiseLib = require(ReplicatedStorage.TLib.PromiseLib)
local PromiseLibTypes = require(ReplicatedStorage.TLib.PromiseLib.PromiseLibTypes)

local PlayerProfileHelper = {}

function PlayerProfileHelper.getPlayerProfile(player : Player) : PlayerProfileDataTypes.PlayerProfile?
    assert(player, "Parameter `player` cannot be nil!")
    
    local userIDString = tostring(player.UserId)

    return PlayerProfileDataContainer.Data.PlayerProfiles[userIDString]
end

function PlayerProfileHelper.fetch(player : Player) : PromiseLibTypes.Promise
    local userIDString = tostring(player.UserId)

    return PromiseLib.new(function(resolve: () -> (), reject: () -> (), onCancel: (() -> ()) -> boolean, onCleanup: () -> ())
        if PlayerProfileDataContainer.Data.PlayerProfiles[userIDString] then
            resolve(PlayerProfileDataContainer.Data.PlayerProfiles[userIDString])

            return
        end

        onCleanup(PlayerProfileDataContainer:OnActionDone("AddProfile", function(userIDString1 : string, profile : PlayerProfileDataTypes.PlayerProfile)
            if userIDString ~= userIDString1 then
                return
            end
            
            resolve(profile)
        end))

        onCleanup(player.AncestryChanged:Connect(function()
            if player:IsDescendantOf(Players) then
                return
            end

            reject("PlayerDisconnected")
        end))
    end)
end

return PlayerProfileHelper
