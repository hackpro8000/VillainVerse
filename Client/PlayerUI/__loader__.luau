local CommonPackages = game.ReplicatedStorage.Packages
local Common = game.ReplicatedStorage.Common

local Loader = require(CommonPackages.Loader)
local Startup = require(Common.Startup)

local AllViewerModules = Loader.LoadChildren(script.Parent.Viewers)

for name, UIModule in AllViewerModules do
	UIModule:__instantiate()
end
Loader.SpawnAll(AllViewerModules, "UIAwake")

return AllViewerModules