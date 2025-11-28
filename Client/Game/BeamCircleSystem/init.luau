--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loader = require(ReplicatedStorage.Packages.Loader)

local BeamCircleSystem = Loader.LoadChildren(script)

return BeamCircleSystem
