local Players = game:GetService("Players")

--[[
	A simple function to retrieve a player's user ID from their username.
]]

return function(username)
	local userId
	
	pcall(function()
		userId = Players:GetUserIdFromNameAsync(username)
	end)
	
	return userId or 0
end