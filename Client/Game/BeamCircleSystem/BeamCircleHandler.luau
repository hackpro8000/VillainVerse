--?module-ancestors {game.ReplicatedStorage}

local BEAM_CIRCLE_RADIUS = 4
local BEAM_CIRCLE_HEIGHT = 7

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local CharacterManager = require(ReplicatedStorage.Client.Character.CharacterManager)
local BeamCircleEvents = require(ReplicatedStorage.Client.Game.BeamCircleSystem.BeamCircleEvents)

local LocalPlayer = Players.LocalPlayer
local CurrentBeamCircleInstance = nil

local BeamCircleHandler = {}

local DriveEvents do
	local BeamCircleInstanceLast = CurrentBeamCircleInstance
	
	local function onEntered()
		BeamCircleEvents.OnLocalPlayerEntered:Fire(CurrentBeamCircleInstance)
	end
	
	local function onExited()
		BeamCircleEvents.OnLocalPlayerExited:Fire(BeamCircleInstanceLast)
	end
	
	function DriveEvents()
		if BeamCircleInstanceLast ~= CurrentBeamCircleInstance then
			if BeamCircleInstanceLast == nil and CurrentBeamCircleInstance ~= nil then
				onEntered()
			elseif BeamCircleInstanceLast ~= nil and CurrentBeamCircleInstance == nil then
				onExited()
			end
		end		
		
		BeamCircleInstanceLast = CurrentBeamCircleInstance
	end
end

local function UpdateBeamCircle(character, beamCircleInstance)
	local characterCF = character:GetPivot()
	local difference = beamCircleInstance.Position - characterCF.Position
	local horizontalDistance = (difference * Vector3.new(1,0,1)).Magnitude
	local verticalDistance = math.abs(difference.Y)
	
	if horizontalDistance <= BEAM_CIRCLE_RADIUS and 
		verticalDistance <= BEAM_CIRCLE_HEIGHT then
		
		CurrentBeamCircleInstance = beamCircleInstance
	else
		if CurrentBeamCircleInstance == beamCircleInstance then
			CurrentBeamCircleInstance = nil
		end
	end
end

--[[

	Main Loop
	
]]
RunService.Heartbeat:Connect(function(dt)
	CharacterManager.fetchCharacter(LocalPlayer):andThen(function(character)
		for _, beamCircleInstance in CollectionService:GetTagged("BeamCircle") do
			UpdateBeamCircle(character, beamCircleInstance)
		end
	end)
	
	DriveEvents()
end)

return BeamCircleHandler
