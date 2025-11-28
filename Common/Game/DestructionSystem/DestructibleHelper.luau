local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DestructionDataContainer = require("./DestructionDataContainer")
local DestructionDataTypes = require("./DestructionDataTypes")
local StreamingLib = require(ReplicatedStorage.TLib.StreamingLib)

local DestructibleHelper = {}

--[[
	Get instance from ID
]]
function DestructibleHelper.getInstance(destructibleID : string) : Instance?
	return StreamingLib.getInstance(DestructionDataContainer.Data.Destructibles[destructibleID].InstanceStreamableID)
end

--[[
	Get the ID and destructible data from the instance.
]]
function DestructibleHelper.getFromInstance(instance : Instance) : (string?, DestructionDataTypes.Destructible?)
	if instance == nil then
		return nil, nil
	end
	
	for destructibleID : string, destructible : DestructionDataTypes.Destructible in DestructionDataContainer.Data.Destructibles do
		if StreamingLib.getInstance(destructible.InstanceStreamableID) == instance then
			return destructibleID, destructible
		end
	end
	
	return nil, nil
end

--[[
	Get the ID and destructible data from the descendant. 
]]
function DestructibleHelper.getFromDescendant(descendant : Instance) : (string?, DestructionDataTypes.Destructible?)
	if descendant == nil then
		return nil, nil
	end
	
	for destructibleID : string, destructible : DestructionDataTypes.Destructible in DestructionDataContainer.Data.Destructibles do
		local instance : Instance? = StreamingLib.getInstance(destructible.InstanceStreamableID)
		
		if instance and descendant:IsDescendantOf(instance) then
			return destructibleID, destructible
		end
	end

	return nil
end

--[[
	Get the nearest destructible to the provided location.
]]
function DestructibleHelper.getNearest(location : Vector3)
	local nearestDistance : number = math.huge
	local nearestDestructibleID : string? = nil

	for destructibleID : string, destructible : DestructionDataTypes.Destructible in DestructionDataContainer.Data.Destructibles do
		local instance : PVInstance? = StreamingLib.getInstance(destructible.InstanceStreamableID)

		if instance == nil then
			continue
		end

		local distance = (location - instance:GetPivot().Position).Magnitude

		if distance < nearestDistance then
			nearestDistance = distance
			nearestDestructibleID = destructibleID
		end
	end

	return nearestDestructibleID
end

return DestructibleHelper
