--?module-ancestors {game.ReplicatedStorage}

local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CarryableObject = require(ReplicatedStorage.Client.Components.CarryableObject)
local rules = {}

local function carryingObjectRule()
	local carryableObject = CarryableObject.getActive()
	
	return carryableObject and carryableObject.carrying
end

function WhenUpdated(newRules, oldRules)
	rules = newRules
end

RunService.Heartbeat:Connect(function()
	local isAllowed = true
	
	if carryingObjectRule() then
		isAllowed = false
	end

	if rules.allowEquipping and isAllowed then
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true)
	else
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	end
end)

return WhenUpdated