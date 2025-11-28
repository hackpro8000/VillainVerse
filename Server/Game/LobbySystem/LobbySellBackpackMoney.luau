local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local PlayerProfile = require(ServerScriptService.Server.PlayerProfileSystem.PlayerProfile)
local NetLibServer = require(ReplicatedStorage.TLib.NetLib.NetLibServer)

local RE_SellBackpackMoney = NetLibServer.RemoteEvent("SellBackpackMoney")

RE_SellBackpackMoney.OnServerEvent:Connect(function(player : Player)
	PlayerProfile:Dispatch("SellBackpackMoney", tostring(player.UserId))
end)

return nil
