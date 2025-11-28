local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local TutorialVisualGuide = require(ReplicatedStorage.Client.Game.TutorialSystem.TutorialVisualGuide)
local HUDUIHeader = require(ReplicatedStorage.Client.UI.HUDUI.HUDUIHeader)
local TutorialDataTypes = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialDataTypes)
local TutorialHelper = require(ReplicatedStorage.Common.Game.TutorialSystem.TutorialHelper)

local ActiveHeader : typeof(setmetatable({}, HUDUIHeader)) = nil

local function IsCurrentState(tutorialSession : TutorialDataTypes.TutorialSession)
    return tutorialSession.State == "SellingEarnings"
end

local function UpdateTutorial(tutorialSessionID : string, tutorialSession : TutorialDataTypes.TutorialSession, dt : number)
    if not IsCurrentState(tutorialSession) then
        if ActiveHeader then
            ActiveHeader:Destroy()
        end

        return
    end

    ActiveHeader = ActiveHeader or HUDUIHeader.new("Sell your earnings in your bag.")

    local sellBeam = CollectionService:GetTagged("SellBeam")[1]

    if sellBeam then
        TutorialVisualGuide.pointAt(sellBeam)
    end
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
