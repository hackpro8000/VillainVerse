local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VisualGuideTypes = require(ReplicatedStorage.Client.Game.VisualGuideSystem.VisualGuideTypes)
local VisualGuideDataContainer = require(ReplicatedStorage.Client.Game.VisualGuideSystem.VisualGuideDataContainer)

local VisualGuide = {}

function VisualGuide.setVisible(visualGuideID : string, visible : boolean)
	
end

function VisualGuide.setLocationA(visualGuideID : string, location : VisualGuideTypes.Location)
	VisualGuideDataContainer:DoAction("SetLocationA", visualGuideID, location)
end

function VisualGuide.setLocationB(visualGuideID : string, location : VisualGuideTypes.Location)
	VisualGuideDataContainer:DoAction("SetLocationB", visualGuideID, location)
end

function VisualGuide.create(locationA : VisualGuideTypes.Location, locationB : VisualGuideTypes.Location) : string
	local visualGuideID = HttpService:GenerateGUID(false)
	local visualGuide : VisualGuideTypes.VisualGuide = {}
	
	visualGuide.Visible = true
	visualGuide.LocationA = locationA
	visualGuide.LocationB = locationB
	visualGuide._instance = ReplicatedStorage.CommonResources.Prefabs.Beams.VisualGuideBeam:Clone()
	
	VisualGuideDataContainer:DoAction("CreateVisualGuide", visualGuideID, visualGuide)
	
	return visualGuideID
end

function VisualGuide.destroy(visualGuideID : string)
	local visualGuide : VisualGuideTypes.VisualGuide? = VisualGuideDataContainer.Data.VisualGuides[visualGuideID]
	
	if visualGuide then
		visualGuide._instance:Destroy()
	end
end

return VisualGuide
