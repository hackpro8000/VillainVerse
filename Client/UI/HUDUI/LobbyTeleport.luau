--?module-ancestors {game.ReplicatedStorage}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local OrderedSignal = require(ReplicatedStorage.TLib.OrderedSignal)
local OrderedSignalTypes = require(ReplicatedStorage.TLib.OrderedSignal.OrderedSignalTypes)
local HUDUIViewer = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIViewer)
local HUDUIDataContainer = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIDataContainer)
local ButtonAnimated1 = require(ReplicatedStorage.Client.UI.UIComponents.ButtonAnimated1)
local LobbyNetworker = require(ReplicatedStorage.Client.Game.LobbySystem.LobbyNetworker)
local LobbyDataContainer = require(ReplicatedStorage.Common.Game.LobbySystem.LobbyDataContainer)
local TimeLib = require(ReplicatedStorage.TLib.TimeLib)

local LocalPlayer = Players.LocalPlayer

local LobbyTeleportButton = HUDUIViewer.InteractionContext:GetButton("LeftSide/TeleportLobby")

ButtonAnimated1(LobbyTeleportButton):ListenLMB(function(isDown)
	if isDown then
		return
	end
	
	if LobbyDataContainer.Data.UsersTeleporting[tostring(LocalPlayer.UserId)] then
		LobbyNetworker.stopTeleport()
	else
		LobbyNetworker.startTeleport()
	end
end)

RunService.RenderStepped:Connect(function()
	local teleportDate = LobbyDataContainer.Data.UsersTeleporting[tostring(LocalPlayer.UserId)]
	
	HUDUIViewer:SetLabelVisible("TopCenter/HeaderText", teleportDate ~= nil)
	if teleportDate ~= nil and TimeLib.getTime() < teleportDate then
		local timeLeft = math.round(teleportDate - TimeLib.getTime())
		local text = `{timeLeft}...`

		LobbyTeleportButton.buttonInstance.Upper.Timer.Text = text
		LobbyTeleportButton.buttonInstance.Upper.Timer.Visible = true
		LobbyTeleportButton.buttonInstance.Upper.Frame.TextLabel.Visible = false
	else
		LobbyTeleportButton.buttonInstance.Upper.Timer.Visible = false
		LobbyTeleportButton.buttonInstance.Upper.Frame.TextLabel.Visible = true
	end	
end)

return {}