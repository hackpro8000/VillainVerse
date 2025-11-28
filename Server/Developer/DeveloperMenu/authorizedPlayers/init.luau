local Allow = require(script.allow)

--[[
	[\[AUTHORIZATION SCRIPT]\]
	
	This script is used to determine which players are authorized to use the Developer Menu.
	The Developer Menu can be opened by pressing ';' on the keyboard.
]]

--[[
	[\[USAGE]\]
	
	To authorize a player, call the Allow function and pass in the player's name.
	Authorization should work regardless if the player has changed their username
	or not.
	
	e.g:
	
	Allow "JeffNippard";
	Allow "NoelDeyzel";
]]

return
{
	Allow "FlameAndSlime";
	Allow "FlameAndSlimeYT";
	Allow "mineblue5";
	Allow "PiixelLate";
}