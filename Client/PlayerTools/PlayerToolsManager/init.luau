--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local ToolEntity = require(ReplicatedStorage.Client.PlayerTools.ToolEntity)
local Loader = require(ReplicatedStorage.Packages.Loader)

local Rules = Loader.LoadChildren(script.Rules)

local PlayerToolsManager = {}
PlayerToolsManager.rules = table.freeze({
	allowEquipping = true
})

local function sendUpdates(old, new)
	for _, fn in Rules do
		fn(PlayerToolsManager.rules)
	end
end

function PlayerToolsManager.getEquippedTool()
	for i, toolEntity in ToolEntity:GetInstances() do
		if toolEntity:IsOwned() and toolEntity.equipped then
			return toolEntity
		end
	end
end

function PlayerToolsManager.equipTool(toolEntity)
	toolEntity.toolInstance.Parent = Players.LocalPlayer.Character
end

function PlayerToolsManager.unequipEquippedTools()
	local equippedTool = PlayerToolsManager.getEquippedTool()
	
	if equippedTool then
		equippedTool.toolInstance.Parent = Players.LocalPlayer.Backpack
	end
end

function PlayerToolsManager.setRule(rule, value)
	local oldRules = PlayerToolsManager.rules
	local newRules = table.clone(oldRules)
	
	newRules[rule] = value
	
	table.freeze(newRules)
	PlayerToolsManager.rules[rule] = newRules
	
	sendUpdates(newRules, oldRules)
end

sendUpdates(PlayerToolsManager.rules)

return PlayerToolsManager
