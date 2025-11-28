--?module-ancestors {game.ReplicatedStorage}
-- what is this stupid red bar that appears here? I WANT IT GONE!!! MY INTELLISENSE ISNT WORKING
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- refactoring needed!!!
local Trove = require(game.ReplicatedStorage.Packages.Trove)
local Promise = require(game.ReplicatedStorage.Packages.Promise)
-- inconsistent!
local PlayerToolsManager = require(ReplicatedStorage.Client.PlayerTools.PlayerToolsManager)
local Highlight = require(script.Highlight)
local Debounce = require(game.ReplicatedStorage.CommonUtils.Debounce)
local CharacterManager = require(game.ReplicatedStorage.Client.Character.CharacterManager)
local CarryableObject = require(game.ReplicatedStorage.Client.Components.CarryableObject)
local CarryInput = require(script.CarryInput)

local LocalPlayer = Players.LocalPlayer

local ActiveCarryHandler;
local CarryHandler = {}
CarryHandler.__index = CarryHandler

local function map(alpha, a, b, x, y)
	return x + (y-x) * ((alpha-a)/b)
end

function CarryHandler.new(character)
	local self = setmetatable({}, CarryHandler)
	
	self.character = character
	self.__cleanup = Trove.new()
	self.__cleanup:AttachToInstance(character)
	self.previouslyEquippedTool = nil
	
	self:SetupInput()
	self:SetupHeartbeat()
	
	return self
end

function CarryHandler:GetNearestCarryableObject()
	local nearestCarryableObject = nil
	local nearestDistance = 30
	
	for instance, carryableObject in CarryableObject.getAll() do
		local nearestPoint, distance = carryableObject:GetClosestPointToCharacter(self.character)
		
		if distance < nearestDistance then
			nearestCarryableObject = carryableObject
			nearestDistance = distance
		end
	end
	
	return nearestCarryableObject, nearestDistance
end

function CarryHandler:HeartbeatUpdate(dt)
	self.nearestCarryableObject = self:GetNearestCarryableObject()
	
	local activeCarryableObject = CarryableObject.getActive()
	local equippedTool = PlayerToolsManager.getEquippedTool()

	if activeCarryableObject and activeCarryableObject.carrying then
		if equippedTool then
			self.previouslyEquippedTool = equippedTool

			PlayerToolsManager.unequipEquippedTools()
		end
	else
		if self.previouslyEquippedTool then
			PlayerToolsManager.equipTool(self.previouslyEquippedTool)
			self.previouslyEquippedTool = nil
		end
	end
end

function CarryHandler:AddToCleanup(...)
	self.__cleanup:Add(...)
end

function CarryHandler:SetupInput()
	self.carryTriggered = Debounce(function()
		if self.nearestCarryableObject then
			self.nearestCarryableObject:Carry()
		end
	end).setDelay(0.5)
	
	self.throwTriggered = Debounce(function()
		local carryableObject = CarryableObject.getActive()
		
		if carryableObject then
			carryableObject:Throw()
		end
	end).setDelay(0.5)
end

function CarryHandler:SetupHeartbeat()
	self.__cleanup:Connect(RunService.Heartbeat, function(dt)
		self:HeartbeatUpdate(dt)
	end)
end

function CarryHandler:Destroy()
	self.__cleanup:Destroy()
end

CharacterManager.observeCharacterAdded(LocalPlayer, function(character)
	ActiveCarryHandler = CarryHandler.new(character)
	ActiveCarryHandler:AddToCleanup(function()
		ActiveCarryHandler = nil
	end)
	CarryInput.bindToCarryHandler(ActiveCarryHandler)
end)

return CarryHandler
