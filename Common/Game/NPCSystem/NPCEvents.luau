local OrderedSignal = require(game:GetService("ReplicatedStorage").TLib.OrderedSignal)
local OrderedSignalTypes = require(game:GetService("ReplicatedStorage").TLib.OrderedSignal.OrderedSignalTypes)

return {
	NPCDamaged 		= OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(destructibleID : string, damage : number, metadata : {}?) -> ()>,
	NPCHealed 		= OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(destructibleID : string, health : number, metadata : {}?) -> ()>,
	NPCAdded 		= OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(destructibleID : string) -> ()>,
	NPCRemoving 	= OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(destructibleID : string) -> ()>
}