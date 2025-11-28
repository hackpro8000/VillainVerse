local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages
local Server = game.ServerScriptService.Server

local Loader = require(CommonPackages.Loader)
local Comm = require(CommonPackages.Comm)
local PlayerProgressionConfiguration = require(Common.Configuration.PlayerProgressionConfiguration)
local UserProfileManager = require(Server.User.UserProfileManager)

local AllCodes = Loader.LoadChildren(script.AllCodes)
local CodesHandler = {}
local CodesHandlerComm = Comm.ServerComm.new(
	Common.Commspace, 
	"CodesHandler"
)

local function isCodeValid(code)
	local timeStamp = DateTime.now().UnixTimestamp	
	local codeConf = AllCodes[code]
	
	if not codeConf then
		return false
	end
	
	if timeStamp > codeConf.Expiry then
		return false
	end
	
	return true
end

CodesHandlerComm:BindFunction("RedeemAsync", function(player, code)
	UserProfileManager.fetch(player):andThen(function(profile, profileReplica)
		if not isCodeValid(code) then
			print(`Code {code} expired!`)
			
			return false
		end
		
		if profile.Data.redeemed_codes[code] then
			print(`Code {code} was already redeemed!`)
			
			return false
		end
		
		local codeConf = AllCodes[code]
		
		for _, writeArgs in codeConf.Writes do
			profileReplica:Write(unpack(writeArgs))
		end
		
		profileReplica:SetValue({"redeemed_codes", code}, true)
	end)
end)

return CodesHandler
