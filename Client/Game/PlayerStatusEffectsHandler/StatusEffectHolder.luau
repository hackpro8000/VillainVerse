local CommonUtils = game.ReplicatedStorage.CommonUtils

local Matter = require(CommonUtils.Matter)

return Matter.component(script.Name, {
	player = Matter.None
})