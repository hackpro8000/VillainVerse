local CollectionService = game:GetService("CollectionService")

local BeamCircleCollector = {}

local function beamCircleAdded(beamCircleInstance)
	
end

local function beamCircleRemoved(beamCircleInstance)
	
end

for _, beamCircleInstance in CollectionService:GetTagged("BeamCircle") do
	beamCircleAdded(beamCircleInstance)
end
CollectionService:GetInstanceAddedSignal("BeamCircle"):Connect(beamCircleAdded)
CollectionService:GetInstanceRemovedSignal("BeamCircle"):Connect(beamCircleRemoved)

return BeamCircleCollector
