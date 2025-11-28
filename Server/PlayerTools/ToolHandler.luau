local Players = game:GetService("Players")

local ToolTracker = require("./ToolTracker")
local ToolEntity = require("./ToolEntity")

local ToolHandler = {}
local _activeToolTrackers : {[Player] : ToolTracker} = {} :: {[Player] : ToolTracker}

local function onPlayerAdded(player : Player)
	local toolTracker = ToolTracker.new(player)
	_activeToolTrackers[player] = toolTracker
	
	toolTracker:OnToolAdded(function(toolInstance)
		if toolInstance:GetAttribute("UseLegacy") then
			return
		end
		
		ToolEntity.new {
			toolInstance = toolInstance,
			player = player,
		}
	end)
	
	toolTracker:OnToolRemoved(function(toolInstance)
		local toolEntity = ToolEntity.getFromToolInstance(toolInstance)
		
		toolEntity:Destroy()
	end)
end

local function onPlayerRemoving(player : Player)
	local toolTracker = _activeToolTrackers[player]
	_activeToolTrackers[player] = nil
	
	if toolTracker then
		toolTracker:Destroy()
	end
end

for _, player in Players:GetPlayers() do task.spawn(onPlayerAdded, player) end
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

return ToolHandler
