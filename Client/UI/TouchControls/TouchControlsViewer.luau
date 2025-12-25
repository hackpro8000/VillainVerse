--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UILib = require(ReplicatedStorage.TLib.UILib)

local TouchControlsViewer = UILib.Viewer()
TouchControlsViewer:Hydrate(ReplicatedStorage.CommonResources.UIPrefabs.PlayerUIScreens.TouchControls:Clone())
TouchControlsViewer:SetVisible(false)
TouchControlsViewer:AutoParent()

return TouchControlsViewer
