local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages
local Server = game.ServerScriptService.Server

local CollectionService = game:GetService("CollectionService")

local Loader = require(CommonPackages.Loader)
local Comm = require(CommonPackages.Comm)
local PlayerProgressionConfiguration = require(Common.Configuration.PlayerProgressionConfiguration)
local UserProfileManager = require(Server.User.UserProfileManager)

local HealHandler = {}

for _, healPrompt in CollectionService:GetTagged("HealPrompt") do
	healPrompt.Triggered:Connect(function(player)
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		
		if character and humanoid then
			humanoid.Health += healPrompt:GetAttribute("HealthBoost") or 25
		end
	end)
end

return HealHandler
