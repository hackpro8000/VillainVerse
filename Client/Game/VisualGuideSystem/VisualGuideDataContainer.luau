local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VisualGuideTypes = require(ReplicatedStorage.Client.Game.VisualGuideSystem.VisualGuideTypes)
local DataLibTypes = require(ReplicatedStorage.TLib.DataLib.DataLibTypes)
local DataLib = require(ReplicatedStorage.TLib.DataLib)

local Data = {
	VisualGuides = {}
}
local Actions : DataLibTypes.ActionObject<typeof(Data)> = {}
local VisualGuideDataContainer : DataLibTypes.DataContainer<typeof(Data)> = DataLib.DataContainer(Data)

function Actions:SetLocationA(visualGuideID : string, location : VisualGuideTypes.Location)
	assert(visualGuideID, "Parameter `visualGuideID` cannot be nil!")
	assert(self.Data.VisualGuides[visualGuideID], `VisualGuide {visualGuideID} does not exist!`)

	self:Set(
		DataLib.Path("VisualGuides", visualGuideID, "LocationA"),
		location
	)
end

function Actions:SetLocationB(visualGuideID : string, location : VisualGuideTypes.Location)
	assert(visualGuideID, "Parameter `visualGuideID` cannot be nil!")
	assert(self.Data.VisualGuides[visualGuideID], `VisualGuide {visualGuideID} does not exist!`)

	self:Set(
		DataLib.Path("VisualGuides", visualGuideID, "LocationB"),
		location
	)
end

function Actions:CreateVisualGuide(visualGuideID : string, visualGuide : VisualGuideTypes.VisualGuide)
	assert(visualGuideID, "Parameter `visualGuideID` cannot be nil!")
	
	self:Set(
		DataLib.Path("VisualGuides", visualGuideID),
		visualGuide
	)
end

function Actions:DestroyVisualGuide(visualGuideID : string)
	assert(visualGuideID, "Parameter `visualGuideID` cannot be nil!")
	
	self:Set(
		DataLib.Path("VisualGuides", visualGuideID),
		nil
	)
end

VisualGuideDataContainer:SetActionsFromObject(Actions)
return VisualGuideDataContainer