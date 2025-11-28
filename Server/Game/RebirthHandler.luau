local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages
local Server = game.ServerScriptService.Server

local Comm = require(CommonPackages.Comm)
local PlayerProgressionConfiguration = require(Common.Configuration.PlayerProgressionConfiguration)
local UserProfileManager = require(Server.User.UserProfileManager)

local RebirthHandler = {}
local RebirthHandlerComm = Comm.ServerComm.new(
	Common.Commspace, 
	"RebirthHandler"
)

function getRequiredExp(currentLevel, rebirths)
	return (rebirths+1) * PlayerProgressionConfiguration.expMultPerRebirth * (currentLevel >= 2 and currentLevel < 1000
		and math.round(PlayerProgressionConfiguration.expHeight / (1 + math.exp(1) ^ (-PlayerProgressionConfiguration.expSteepness * (currentLevel - PlayerProgressionConfiguration.expMidpointX))) + 100)
		or currentLevel < 2 and 100
		or math.huge)
end

local function RebirthAsync(player)
	print(`{player} attempted rebirth!`)
	UserProfileManager.fetch(player):andThen(function(profile, profileReplica)
		local requiredXP = getRequiredExp(profileReplica.Data.level, profileReplica.Data.rebirths)
		
		if profileReplica.Data.level == 100 and profileReplica.Data.exp >= requiredXP then
			print("rebirth valid.")
			profileReplica:Write("Rebirth")
		end
	end)
end

RebirthHandlerComm:BindFunction("RebirthAsync", RebirthAsync)

return RebirthHandler
