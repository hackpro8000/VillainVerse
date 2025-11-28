--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLib = require(ReplicatedStorage.TLib.DataLib)

local HUDUIDataContainer = DataLib.DataContainer({
	CurrentMenu = "None"
})

HUDUIDataContainer:SetActionsIn(script.Actions)

return HUDUIDataContainer