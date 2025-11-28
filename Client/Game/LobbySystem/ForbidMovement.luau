local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LobbyNetworker = require(script.Parent.LobbyNetworker)
local LobbyDataContainer = require(ReplicatedStorage.Common.Game.LobbySystem.LobbyDataContainer)

local LocalPlayer : Player = Players.LocalPlayer

RunService.Heartbeat:Connect(function()
	if LobbyDataContainer.Data.UsersTeleporting[tostring(LocalPlayer.UserId)] == nil then
		return
	end
	
	local character : typeof(LocalPlayer.Character)? = LocalPlayer.Character
	local humanoid : Humanoid? = character and character:FindFirstChildOfClass("Humanoid")
	
	if character then
		if humanoid.MoveDirection.Magnitude > 0 then
			LobbyNetworker.stopTeleport()
		end
	end
end)

return nil
