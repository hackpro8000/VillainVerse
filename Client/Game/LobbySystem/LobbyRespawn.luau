local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LobbyDataContainer = require(ReplicatedStorage.Common.Game.LobbySystem.LobbyDataContainer)
local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)

local LocalPlayer = Players.LocalPlayer

local function onCharacterAdded(character)
	if LobbyDataContainer.Data.UsersInLobby[tostring(LocalPlayer.UserId)] then
		local teleportLocation = CollectionService:GetTagged("Lobby")[1].TeleportLocation
		
		character:PivotTo(teleportLocation.CFrame)
	end
end

DataLibReplicator.whenInitialized():andThen(function()
	onCharacterAdded(LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait())
	LocalPlayer.CharacterAdded:Connect(onCharacterAdded)

	LobbyDataContainer:OnActionDone("UserEnter", function(userIDString : string)
		if userIDString ~= tostring(LocalPlayer.UserId) then
			return
		end

		onCharacterAdded(LocalPlayer.Character)
	end)

end)

return nil
