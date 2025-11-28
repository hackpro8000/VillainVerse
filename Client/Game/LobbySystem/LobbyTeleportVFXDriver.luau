local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LobbyDataContainer = require(ReplicatedStorage.Common.Game.LobbySystem.LobbyDataContainer)
local LobbyTeleportVFX = require(script.Parent.LobbyTeleportVFX)

LobbyDataContainer:OnActionDone("UserEnter", function(userIDString : string)
	local player = Players:GetPlayerByUserId(tonumber(userIDString))
	local character = player and player.Character
	
	if character == nil then
		return
	end
	
	LobbyTeleportVFX(character:GetPivot())
end)

return nil
