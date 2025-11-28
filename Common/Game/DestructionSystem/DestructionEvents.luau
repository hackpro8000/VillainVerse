local OrderedSignal = require(game:GetService("ReplicatedStorage").TLib.OrderedSignal)
local OrderedSignalTypes = require(game:GetService("ReplicatedStorage").TLib.OrderedSignal.OrderedSignalTypes)

return {
	DestructibleDamaged 	= OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(destructibleID : string, damage : number, metadata : {}?) -> ()>,
	DestructibleHealed 		= OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(destructibleID : string, health : number, metadata : {}?) -> ()>,
	DestructibleAdded 		= OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(destructibleID : string) -> ()>,
	DestructibleRemoving 	= OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(destructibleID : string) -> ()>
}