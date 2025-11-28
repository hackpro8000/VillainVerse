local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages

local Players = game:GetService("Players")

local Comm = require(CommonPackages.Comm)

local PlaytimeRewardsComm = Comm.ClientComm.new(Common.Commspace, true, "PlaytimeRewards")
local PlaytimeRewardsHandler = PlaytimeRewardsComm:BuildObject()

return PlaytimeRewardsHandler
