local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages

local Comm = require(CommonPackages.Comm)

local RespawnHandlerComm = Comm.ClientComm.new(
	Common.Commspace, 
	true, 
	"RespawnHandler"
)
local RespawnHandler = RespawnHandlerComm:BuildObject()

return RespawnHandler
