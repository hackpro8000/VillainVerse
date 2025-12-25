local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local UserActionManager = require(ReplicatedStorage.Client.User.UserActionManager)
local UILib = require(ReplicatedStorage.TLib.UILib)
local TouchControlsViewer = require(script.Parent.TouchControlsViewer)

local TouchControlsDriver = {}
local Action1Button : typeof(UILib.ButtonBasic()) = TouchControlsViewer.InteractionContext:GetButton("Action1")
local AimInputObject : InputObject? = nil

function TouchControlsDriver.getAimInputObject() : InputObject?
    return AimInputObject
end

function TouchControlsDriver.isEnabled() : boolean
    return UserInputService.TouchEnabled == true and
        UserInputService.KeyboardEnabled == false
end

function OnHeartbeat(dt : number)
    local mobileAction1 = UserActionManager.getAction("MobileAction1")
    local isEnabled = TouchControlsDriver.isEnabled()

    TouchControlsViewer:SetVisible(isEnabled)
    Action1Button.buttonInstance.Visible = #mobileAction1.OnTrigger:GetConnections() > 0
end

Action1Button.buttonInstance.InputBegan:Connect(function(inputObject: InputObject)
    if inputObject.UserInputType ~= Enum.UserInputType.Touch then
        return
    end

    UserActionManager.activateAction("MobileAction1", inputObject)
end)

Action1Button.buttonInstance.InputEnded:Connect(function(inputObject: InputObject)
    if inputObject.UserInputType ~= Enum.UserInputType.Touch then
        return
    end

    UserActionManager.activateAction("MobileAction1", inputObject)
end)

UserInputService.TouchStarted:Connect(function(inputObject: InputObject, gameProcessed: boolean)
    if gameProcessed then
        return
    end

    if AimInputObject == nil then
        UserActionManager.activateAction("MobileAimShoot", inputObject)
        AimInputObject = inputObject
    end
end)

UserInputService.TouchEnded:Connect(function(inputObject: InputObject, gameProcessed: boolean)    
    if inputObject == AimInputObject then
        UserActionManager.activateAction("MobileAimShoot", inputObject)
        AimInputObject = nil
    end
end)

UserActionManager.createAction({
    Name = "MobileAction1",
})
UserActionManager.createAction({
    Name = "MobileAimShoot",
})
RunService.Heartbeat:Connect(OnHeartbeat)

return TouchControlsDriver
