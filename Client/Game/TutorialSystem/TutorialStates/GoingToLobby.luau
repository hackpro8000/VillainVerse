local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local HUDUIHeader = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIHeader)
local HUDUIViewer = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIViewer)
local TutorialDataTypes = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialDataTypes)
local TutorialHelper = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialHelper)
local TimeLib = require(ReplicatedStorage.TLib.TimeLib)

local ActiveHeader : typeof(setmetatable({}, HUDUIHeader)) = nil

local function map(alpha, a, b, x, y)
	return x + (y-x) * ((alpha-a)/b)
end

local function IsCurrentState(tutorialSession : TutorialDataTypes.TutorialSession)
    return tutorialSession.State == "GoingToLobby"
end

local function UpdateTutorial(tutorialSessionID : string, tutorialSession : TutorialDataTypes.TutorialSession, dt : number)
    local tutorialTeleportArrow : ImageLabel = HUDUIViewer:FromRef("TutorialTeleportArrow")

    if not IsCurrentState(tutorialSession) then
        if ActiveHeader then
            ActiveHeader:Destroy()
        end

        tutorialTeleportArrow.Visible = false

        return
    end

    ActiveHeader = ActiveHeader or HUDUIHeader.new("Head back to the lair once you’re done")

    local positionOriginal = tutorialTeleportArrow.Position
    local positionScale = UDim2.fromScale(positionOriginal.X.Scale, positionOriginal.Y.Scale)

    tutorialTeleportArrow.Visible = true
    tutorialTeleportArrow.Position = UDim2.new(positionScale.X.Scale, map(math.sin(TimeLib.getTime() * 10), -1, 1, 0, 1) * 15, positionScale.Y.Scale,0)
end

RunService.Heartbeat:Connect(function(dt : number)
    local tutorialSessionID : string? = TutorialHelper.getPlayerSessionID(LocalPlayer)
    local tutorialSession : TutorialDataTypes.TutorialSession? = TutorialHelper.getSession(tutorialSessionID)

    if getmetatable(ActiveHeader) == nil then
        ActiveHeader = nil
    end

    if tutorialSession then
        UpdateTutorial(tutorialSessionID, tutorialSession, dt)
    end
end)

return nil
