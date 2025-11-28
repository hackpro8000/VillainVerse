local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local PlayerProfile = require(script.Parent.PlayerProfile)
local PlayerProfileLoader = require(ServerScriptService.Server.PlayerProfileSystem.PlayerProfileLoader)
local UserProfileManager = require(ServerScriptService.Server.User.UserProfileManager)
local PlayerProfileStruct = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileStruct)
local ProfileStore = require(ReplicatedStorage.Common.ProfileStore)

--[[
    * This script provides a loose coupling between the old and new profile systems for temporary cross compatibility.

    * We'll be using this until we can fully eliminate the old "UserProfileManager" system.
    
    * As of [November 16, 2025 12:00 PM PH Time] there are 30 server scripts and 17 client scripts which use the old profile system.
    
    * Once the old profile system has been eliminated, simply delete this script.

    * This was written as a reminder to myself or any new scripter just incase Earl replaces me, which I really hope doesn't happen. :(
]]

local PlayerProfileLoaderTemp = {}

UserProfileManager.OnProfileLoaded:Connect(function(player: Player, profile : ProfileStore.Profile<typeof(PlayerProfileStruct)>)
    PlayerProfileLoader.getActiveProfiles()[tostring(player.UserId)] = profile
    PlayerProfile.add(tostring(player.UserId), profile.Data)
end)

UserProfileManager.OnProfileOffloading:Connect(function(player: Player)
    PlayerProfileLoader.getActiveProfiles()[tostring(player.UserId)] = nil
    PlayerProfile.remove(tostring(player.UserId))
end)

return PlayerProfileLoaderTemp
