local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLib = require(ReplicatedStorage.TLib.DataLib)
local DataLibTypes = require(ReplicatedStorage.TLib.DataLib.DataLibTypes)
local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local NPCDataTypes = require(script.Parent.NPCDataTypes)

local Data = {
	NPCs = {} :: {[string] : NPCDataTypes.NPC}
}
local NPCDataContainer : DataLibTypes.DataContainer<typeof(Data)> = DataLib.DataContainer(Data)
local Actions = {} :: DataLibTypes.ActionObject<typeof(Data)>

function Actions:CreateNPC(destructibleID : string, npc : NPCDataTypes.NPC)
	assert(destructibleID, "Parameter `destructibleID` cannot be nil!")
	assert(npc, "Parameter `npc` cannot be nil!")

	self:Set(
		DataLib.Path("NPCs", destructibleID),
		npc
	)
end

function Actions:ScareNPC(destructibleID : string, scaredUntil : number)
	assert(destructibleID, "Parameter `destructibleID` cannot be nil!")
	assert(self.Data.NPCs[destructibleID], `NPC {destructibleID} does not exist!`)
	
	self:Set(
		DataLib.Path("NPCs", destructibleID, "ScaredUntil"),
		scaredUntil
	)
end

function Actions:BorrowNPC(destructibleID : string)
	assert(destructibleID, "Parameter `destructibleID` cannot be nil!")
	assert(self.Data.NPCs[destructibleID], `NPC {destructibleID} does not exist!`)

	self:Set(
		DataLib.Path("NPCs", destructibleID, "IsBorrowed"),
		true
	)
end

function Actions:UnborrowNPC(destructibleID : string)
	assert(destructibleID, "Parameter `destructibleID` cannot be nil!")
	assert(self.Data.NPCs[destructibleID], `NPC {destructibleID} does not exist!`)

	self:Set(
		DataLib.Path("NPCs", destructibleID, "IsBorrowed"),
		false
	)
end

function Actions:DestroyNPC(destructibleID : string)
	assert(destructibleID, "Parameter `destructibleID` cannot be nil!")

	self:Set(
		DataLib.Path("NPCs", destructibleID),
		nil
	)
end

function Actions:CreatePathData(destructibleID : string, pathData : NPCDataTypes.PathData)
	assert(destructibleID, "Parameter `destructibleID` cannot be nil!")
	assert(pathData, "Parameter `pathData` cannot be nil!")
	assert(pathData.Path, "PathData.Path cannot be nil!")
	assert(self.Data.NPCs[destructibleID], `NPC {destructibleID} does not exist!`)
	
	if self.Data.NPCs[destructibleID].PathData then
		self:DoAction("DestroyPathData", destructibleID)
	end
	
	self:Set(
		DataLib.Path("NPCs", destructibleID, "PathData"),
		pathData
	)
end

function Actions:DestroyPathData(destructibleID : string)
	assert(destructibleID, "Parameter `destructibleID` cannot be nil!")
	
	self:Set(
		DataLib.Path("NPCs", destructibleID, "PathData"),
		nil
	)
end

NPCDataContainer:SetActionsFromObject(Actions)
DataLibReplicator.addDataContainer("NPCDataContainer", NPCDataContainer)

return NPCDataContainer