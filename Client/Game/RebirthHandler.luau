local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages

local Comm = require(CommonPackages.Comm)

local RebirthHandlerComm = Comm.ClientComm.new(
	Common.Commspace, 
	true, 
	"RebirthHandler"
)
local RebirthHandler = RebirthHandlerComm:BuildObject()

return RebirthHandler
