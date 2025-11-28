local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerProfileStruct = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileStruct)
local ProfileStore = require(ReplicatedStorage.Common.ProfileStore)

local PlayerProfileLoader = {}

local PlayerStore : ProfileStore.ProfileStore<typeof(PlayerProfileStruct)> = ProfileStore.New("UserProfileStore-3", PlayerProfileStruct)
local ActiveProfiles = {} :: {[string] : ProfileStore.Profile<typeof(PlayerProfileStruct)>}

function PlayerProfileLoader.getActiveProfiles()
    return ActiveProfiles
end

local function onPlayerAdded(player : Player)
    -- local profile = PlayerStore:StartSessionAsync(`#USER_PROFILE:{player.UserId}`, {
    --     Cancel = function()
    --         return player.Parent ~= Players
    --     end
    -- })

    -- if profile ~= nil then
    --     print(profile)
    -- else
    --     player:Kick("Profile failed to load. Please rejoin!")
    -- end
end

local function onPlayerRemoving(player : Player)
    
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

return PlayerProfileLoader
