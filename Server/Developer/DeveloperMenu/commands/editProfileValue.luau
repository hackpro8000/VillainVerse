local Server = game.ServerScriptService.Server
local UserProfileManager = require(Server.User.UserProfileManager)

return function(receivedData, sender)
	local targetPlayer = (receivedData.target or sender)
	
	UserProfileManager.fetch(targetPlayer):andThen(function(_,profile)
		profile:SetValue(receivedData.path, receivedData.newValue)
	end)
end