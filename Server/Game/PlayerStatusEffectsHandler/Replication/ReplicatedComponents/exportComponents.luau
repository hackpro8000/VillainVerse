local Server = game.ServerScriptService.Server

local function getPathRelativeToServer(module : ModuleScript)
	local fullName = module:GetFullName()
	local str = ""
	
	for i = 28, #fullName do
		str ..= fullName:sub(i, i)
	end
	
	return str
end

return function(components)
	local result = {}
	
	for _, module in components do
		result[require(module)] = getPathRelativeToServer(module)
	end
	
	return result
end