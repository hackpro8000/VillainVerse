--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UILib = require(ReplicatedStorage.TLib.UILib)

local HUDUIViewer = UILib.Viewer()
HUDUIViewer:Hydrate(ReplicatedStorage.CommonResources.UIPrefabs.PlayerUIScreens.HUD:Clone())
HUDUIViewer:AutoParent()

return HUDUIViewer
