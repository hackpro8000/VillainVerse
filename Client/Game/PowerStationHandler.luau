--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local PowerStation = require(ReplicatedStorage.Client.PlayerUI.Viewers.PowerStation)
local Comm = require(ReplicatedStorage.Packages.Comm)
local BeamCircleEvents = require(ReplicatedStorage.Client.Game.BeamCircleSystem.BeamCircleEvents)
local BeamCircle = require(ReplicatedStorage.Client.Components.BeamCircle)

local PowerStationHandlerComm = Comm.ClientComm.new(ReplicatedStorage.Common.Commspace, true, "PowerStationHandler")
local PowerStationHandler = setmetatable({}, {__index = PowerStationHandlerComm:BuildObject()})

function onPowerStationAdded(powerStation)
	--BeamCircle.fetchFromInstance(powerStation.BeamCircle):andThen(function(beamCircle)
	--	beamCircle.onLocalPlayerEntered:Connect(function()
	--		PowerStation:ViewPowerStation(powerStation)
	--	end)

	--	beamCircle.onLocalPlayerExit:Connect(function()
	--		PowerStation:Unview()
	--	end)
	--end)
	
	BeamCircleEvents.OnLocalPlayerEntered:Connect(function(beamCircleInstance)
		if beamCircleInstance == powerStation.BeamCircle then
			PowerStation:ViewPowerStation(powerStation)
		end
	end)
	
	BeamCircleEvents.OnLocalPlayerExited:Connect(function(beamCircleInstance)
		if beamCircleInstance == powerStation.BeamCircle then
			PowerStation:Unview()
		end
	end)
end

for _, powerStation in CollectionService:GetTagged("PowerStation") do
	task.spawn(onPowerStationAdded, powerStation)
end
CollectionService:GetInstanceAddedSignal("PowerStation"):Connect(onPowerStationAdded)

return PowerStationHandler
