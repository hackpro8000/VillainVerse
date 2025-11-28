--?module-ancestors {game.ServerScriptService.Server, game.ReplicatedStorage.Common, game.ReplicatedStorage.Packages}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local PlayerProfileHelper = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileHelper)

local CommonResources = ReplicatedStorage.CommonResources

local PlayerToolDistributionHandler = {}
local _perPlayerDistributedTools = {}

function PlayerToolDistributionHandler.distributeTools(player)
	return distributeTools(player)
end

function makeToolsFromEquipmentMap(equipmentMap, tools)
	for toolName, isEquipped in equipmentMap do
		if isEquipped then
			local toolPrefab = CommonResources.Prefabs.PlayerTools:FindFirstChild(toolName)
			local tool = toolPrefab and toolPrefab:Clone()
			
			if tool then
				table.insert(tools, tool)
			end
		end
	end
end

function distributeTools(player)
	PlayerProfileHelper.fetch(player):Then(function(profile)
		local tools = {}
		
		for _, tool in _perPlayerDistributedTools[player] do
			tool:Destroy()
		end
		
		makeToolsFromEquipmentMap(profile.equipped_weapons, tools)
		makeToolsFromEquipmentMap(profile.equipped_gadgets, tools)
		
		for _, tool in tools do
			tool.Parent = player.Backpack
		end
		
		_perPlayerDistributedTools[player] = tools
	end, warn)
end

local function onPlayerAdded(player)
	_perPlayerDistributedTools[player] = {}
	
	local function onCharacterAdded(character)
		distributeTools(player)
	end
	
	onCharacterAdded(player.Character or player.CharacterAdded:Wait())
	player.CharacterAdded:Connect(onCharacterAdded)
end

local function onPlayerRemoving(player)
	if _perPlayerDistributedTools[player] then
		_perPlayerDistributedTools[player] = nil
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

return PlayerToolDistributionHandler
