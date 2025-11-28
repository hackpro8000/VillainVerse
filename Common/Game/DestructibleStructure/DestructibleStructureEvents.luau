local OrderedSignal = require(game:GetService("ReplicatedStorage").TLib.OrderedSignal)
local OrderedSignalTypes = require(game:GetService("ReplicatedStorage").TLib.OrderedSignal.OrderedSignalTypes)

return {
	DestructibleStructureAdded 		= OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(destructibleID : string) -> ()>,
	DestructibleStructureRemoving 	= OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(destructibleID : string) -> ()>
}