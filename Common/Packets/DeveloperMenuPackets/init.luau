local ByteNetMax = require(game.ReplicatedStorage.CommonUtils.ByteNetMax)
local Loader = require(game.ReplicatedStorage.Packages.Loader)

return ByteNetMax.defineNamespace(script.Name, function()
	return {
		packets=Loader.LoadChildren(script.packets);
		queries=Loader.LoadChildren(script.queries);
	}
end)