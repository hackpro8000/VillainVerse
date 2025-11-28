--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataLib = require(ReplicatedStorage.TLib.DataLib)

return DataLib.DefineAction("SetCurrentMenu", function(self, nextMenu : string)
	assert(nextMenu, "nextMenu parameter cannot be nil!")
	
	self:Set(
		DataLib.Path("CurrentMenu"),
		nextMenu
	)
end)