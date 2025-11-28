local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local VisualGuideTypes = require(ReplicatedStorage.Client.Game.VisualGuideSystem.VisualGuideTypes)
local VisualGuideDataContainer = require(ReplicatedStorage.Client.Game.VisualGuideSystem.VisualGuideDataContainer)
local VisualGuide = require(ReplicatedStorage.Client.Game.VisualGuideSystem.VisualGuide)
local TutorialHelper = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialHelper)

local ReallyReallyFarAway = CFrame.new(10e9, 10e9, 10e9)

local TutorialVisualGuide = {}
local VisualGuideID = VisualGuide.create(ReallyReallyFarAway, ReallyReallyFarAway)

function TutorialVisualGuide.getID() : string
	return VisualGuideID
end

function TutorialVisualGuide.pointAt(location : VisualGuideTypes.Location)
	VisualGuide.setLocationB(VisualGuideID, location)
end

local function onHeartbeat(dt)
	if LocalPlayer.Character ~= nil then
		VisualGuide.setLocationA(VisualGuideID, LocalPlayer.Character)
	end

	if TutorialHelper.getPlayerSession(LocalPlayer) ~= nil then
		VisualGuide.setVisible(VisualGuideID, true)
	else
		VisualGuide.setVisible(VisualGuideID, false)
	end
end

RunService.Heartbeat:Connect(onHeartbeat)

return TutorialVisualGuide
