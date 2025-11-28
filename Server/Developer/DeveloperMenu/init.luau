local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages

local Players = game:GetService("Players")

local AuthorizedPlayers = require(script.authorizedPlayers)
local DeveloperMenuPackets = require(Common.Packets.DeveloperMenuPackets)
local DeveloperMenuCommandPackets = require(Common.Packets.DeveloperMenuCommandPackets)
local Loader = require(CommonPackages.Loader)

local Commands = Loader.LoadChildren(script.commands)
local DeveloperMenu = {}

function DeveloperMenu.HasCommandPermission(player)
	return table.find(AuthorizedPlayers, player.UserId) ~= nil
end

DeveloperMenuPackets.queries.hasPermission.listen(function(_, sender)
	return DeveloperMenu.HasCommandPermission(sender)
end)

for commandName, packet in DeveloperMenuCommandPackets.packets do
	if Commands[commandName] then
		packet.listen(function(receivedData, sender)
			if DeveloperMenu.HasCommandPermission(sender) then
				Commands[commandName](receivedData, sender)
			end
		end)
	end
end

return DeveloperMenu
