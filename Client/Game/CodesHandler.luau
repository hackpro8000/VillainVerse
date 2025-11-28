local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages

local Comm = require(CommonPackages.Comm)

local CodesHandlerComm = Comm.ClientComm.new(
	Common.Commspace, 
	true, 
	"CodesHandler"
)
local CodesHandler = CodesHandlerComm:BuildObject()

return CodesHandler
