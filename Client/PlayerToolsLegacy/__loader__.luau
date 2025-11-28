local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages

local Loader = require(CommonPackages.Loader)
local Startup = require(Common.Startup)

Startup.RegStart(function()
	Loader.LoadChildren(script.Parent.All)
end)

return nil