local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DestructionDataContainer = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructionDataContainer)
local DestructionEvents = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructionEvents)
local DamageHandler = require(ReplicatedStorage.Client.Game.DamageHandler)
local StreamingLib = require(ReplicatedStorage.TLib.StreamingLib)
local HealthBarViewer = require("./HealthBarViewer")

local LocalPlayer = Players.LocalPlayer

local CurrentHealthBar = nil
local DisappearTime = 0

local function addCommas(number)
	local result = tostring(number)
		:reverse()
		:gsub("(%d%d%d)", "%1,")
		:reverse()
		:gsub("^,", "")

	return result
end

DamageHandler.OnDamage:Connect(function(healthTracker, newHealth)
	local fillCoeff = newHealth/healthTracker.data.maxHealth
	
	if CurrentHealthBar then
		CurrentHealthBar:Destroy()
	end
	
	CurrentHealthBar = HealthBarViewer(healthTracker:GetInstance(), newHealth, fillCoeff)
	DisappearTime = os.clock() + 5
end)

DestructionEvents.DestructibleDamaged:Connect(function(destructibleID: string, damage: number, metadata : {}?)
	if metadata == nil then
		return
	end
	
	local destructible = DestructionDataContainer.Data.Destructibles[destructibleID]
	local instance = StreamingLib.getInstance(destructible.InstanceStreamableID)
	
	if instance and metadata.InflictorUserIDString == tostring(LocalPlayer.UserId) then
		if CurrentHealthBar then
			CurrentHealthBar:Destroy()
		end

		CurrentHealthBar = HealthBarViewer(instance, destructible.CurrentHealth, destructible.CurrentHealth/destructible.MaximumHealth)
		DisappearTime = os.clock() + 5
	end
end)

RunService.RenderStepped:Connect(function()
	if CurrentHealthBar and os.clock() >= DisappearTime then
		CurrentHealthBar:Destroy()
		
		CurrentHealthBar = nil
	end
end)

return {}
