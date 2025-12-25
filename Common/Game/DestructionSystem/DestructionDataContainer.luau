local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLib = require(ReplicatedStorage.TLib.DataLib)
local DataLibTypes = require(ReplicatedStorage.TLib.DataLib.DataLibTypes)
local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local DestructionDataTypes = require(script.Parent.DestructionDataTypes)
local TimeLib = require(ReplicatedStorage.TLib.TimeLib)

local Data = {
	Destructibles = {} :: {[string] : DestructionDataTypes.Destructible}
}
local DestructionDataContainer : DataLibTypes.DataContainer<typeof(Data)> = DataLib.DataContainer(Data)
local Actions = {} :: DataLibTypes.ActionObject<typeof(Data)>

function Actions:CreateDestructible(destructibleID : string, destructible : DestructionDataTypes.Destructible)
	assert(destructibleID, "Parameter `destructibleID` cannot be nil!")
	assert(destructible, "Parameter `destructible` cannot be nil!")
	
	self:Set(
		DataLib.Path("Destructibles", destructibleID),
		destructible
	)
end

function Actions:DestroyDestructible(destructibleID : string)
	assert(destructibleID, "Parameter `destructibleID` cannot be nil!")
	
	self:Set(
		DataLib.Path("Destructibles", destructibleID),
		nil
	)
end

function Actions:Revitalize(destructibleID : string)
	assert(destructibleID, "Parameter `destructibleID cannot be nil!")
	assert(self.Data.Destructibles[destructibleID], `Couldn't find destructible {destructibleID}!`)

	local destructible = self.Data.Destructibles[destructibleID]

	self:DoAction("HealDestructible", destructibleID, destructible.MaximumHealth)
end

function Actions:HealDestructible(destructibleID : string, health : number, metadata : {}?)
	assert(destructibleID, "Parameter `destructibleID cannot be nil!")
	assert(self.Data.Destructibles[destructibleID], `Couldn't find destructible {destructibleID}!`)
	
	local destructible = self.Data.Destructibles[destructibleID]
	local oldHealth = destructible.CurrentHealth
	
	self:Set(
		DataLib.Path("Destructibles", destructibleID, "CurrentHealth"),
		math.clamp(oldHealth + health, 0, destructible.MaximumHealth)
	)
end

function Actions:DamageDestructible(destructibleID : string, damage : number, metadata : {}?)
	self:DoActionRaw("HealDestructible", destructibleID, -damage) -- why does this look so clean??
end

function Actions:UpdateDestructibleInstance(destructibleID : string, newInstanceStreamableID : string)
	assert(destructibleID, "Parameter `destructibleID` cannot be nil!")
	assert(self.Data.Destructibles[destructibleID], `Couldn't find destructible {destructibleID}!`)
	
	self:Set(
		DataLib.Path("Destructibles", destructibleID, "InstanceStreamableID"),
		newInstanceStreamableID
	)
end

DestructionDataContainer:SetActionsFromObject(Actions)
DataLibReplicator.addDataContainer("DestructionDataContainer", DestructionDataContainer)

return DestructionDataContainer