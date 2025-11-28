--[[
	[??] Module Description:
	
	This module introduces a boot cycle into the codebase which allows different scripts
	to initialize before opening up to communication, which  in  turn  mitigates  yielding
	between scripts and maintaining a smooth boot cycle for both the client and the server.
]]

local Promise = require(game.ReplicatedStorage.Packages.Promise)

local Startup = {}
local __initRegistry__ = {}
local __startRegistry__ = {}
local __closeRegistry__ =  {}
local __initFinished__ = false
local __startFinished__ = false

-- [?] Inserts (method) into the init registry.
function Startup.RegInit(method)
	table.insert(__initRegistry__, method)
	return method
end

-- [?] Inserts (method) into the start registry.
function Startup.RegStart(method)
	table.insert(__startRegistry__, method)
	return method
end

-- [?] Inserts (method) into the close registry.
function Startup.RegClose(method)
	table.insert(__closeRegistry__, method)
	return method
end

-- [?] Calls all methods in the init registry.
function Startup.init()
	for _, method in (__initRegistry__) do
		local OK, message = pcall(method)
		
		if not OK then
			warn(`[STARTUP]: Error caught during initialization. 😵 \n Stack trace: {debug.traceback(message, 100)}`)
		end
	end
	
	__initFinished__ = true
end

-- [?] Calls all methods in the start registry.
function Startup.start()
	if not __initFinished__ then
		warn(`[STARTUP]: Skipping initialization, this may break the program!`)
	end
	
	for _, method in (__startRegistry__) do
		task.spawn(method)
	end
	
	__startFinished__ = true
end

-- [?] Calls all methods in the close registry.
function Startup.close()
	for _, method in (__closeRegistry__) do
		task.spawn(method)
	end
end

return Startup
