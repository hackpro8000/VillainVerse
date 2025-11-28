--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLib = require(ReplicatedStorage.TLib.DataLib)

return DataLib.DataContainer({})
:SetActionsIn(script.Actions)