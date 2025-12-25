local ReplicatedStorage = game:GetService("ReplicatedStorage")

local OrderedSignal = require(ReplicatedStorage.TLib.OrderedSignal)

return {
    FallStarted = OrderedSignal.new(),
    FallEnded = OrderedSignal.new(),
}