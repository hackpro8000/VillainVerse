--?module-ancestors {game.ServerScriptService.Server, game.ReplicatedStorage.Common, game.ReplicatedStorage.Packages}

local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local LeaderstatsHandler = {}

local AllRanks = require(ReplicatedStorage.Common.Configuration.RankConfiguration.AllRanks)
local PlayerProfileHelper = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileHelper)

local function onPlayerAdded(player)
	local leaderstatsFolder = Instance.new("Folder", player)
	leaderstatsFolder.Name = "leaderstats"
	
	local moneyValue = Instance.new("IntValue", leaderstatsFolder)
	moneyValue.Name = "Money"
	
	local rankValue = Instance.new("StringValue", leaderstatsFolder)
	rankValue.Name = "Rank"

	task.spawn(function()
		while player.Parent == Players do
			local profile = PlayerProfileHelper.getPlayerProfile(player)

			if profile then
				moneyValue.Value = profile.money
				rankValue = AllRanks[tostring(profile.rebirths)].DisplayName
			end

			task.wait(1)
		end
	end)
end

for _, player in Players:GetPlayers() do task.spawn(onPlayerAdded) end
Players.PlayerAdded:Connect(onPlayerAdded)

return LeaderstatsHandler
