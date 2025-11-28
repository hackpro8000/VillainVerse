--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BeamCircleEvents = {}

local OrderedSignalTypes = require(ReplicatedStorage.TLib.OrderedSignal.OrderedSignalTypes)
local OrderedSignal = require(ReplicatedStorage.TLib.OrderedSignal.orderedSignal)

BeamCircleEvents.OnLocalPlayerEntered = OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(beamCircleInstance : Instance) -> ()>
BeamCircleEvents.OnLocalPlayerExited = OrderedSignal.new() :: OrderedSignalTypes.OrderedSignal<(beamCircleInstance : Instance) -> ()>

return BeamCircleEvents
