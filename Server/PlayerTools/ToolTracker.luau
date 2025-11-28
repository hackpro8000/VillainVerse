local CommonPackages = game.ReplicatedStorage.Packages

local Promise = require(CommonPackages.Promise)
local Signal = require(CommonPackages.Signal)
local Trove = require(CommonPackages.Trove)

local ToolTracker = {}
ToolTracker.__index = ToolTracker

function ToolTracker.new(player)
	local self = setmetatable({}, ToolTracker)
	
	self.player = player
	self._currentBackpack = nil
	self._knownTools = {}
	self._cleanup = Trove.new()
	self._onToolAdded = self._cleanup:Add(Signal.new())
	self._onToolRemoved = self._cleanup:Add(Signal.new())
	
	self:_beginTracking()
	
	return self
end

function ToolTracker:OnToolAdded(listener)
	return self._onToolAdded:Connect(listener)
end

function ToolTracker:OnToolRemoved(listener)
	return self._onToolRemoved:Connect(listener)
end

function ToolTracker:Destroy()
	self._cleanup:Clean()
end

function ToolTracker:_fetchBackpack()
	local backpack = self.player:FindFirstChildOfClass("Backpack")
	
	if backpack then
		return Promise.resolve(backpack)
	else
		return Promise.new(function(resolve, reject, onCancel)
			while not self.player:FindFirstChildOfClass("Backpack") and self.player:IsDescendantOf(game) do
				task.wait()
			end
			
			resolve(self.player:FindFirstChild("Backpack"))
		end)
	end
end

function ToolTracker:_addTool(tool)
	self._knownTools[tool] = true	
	self._onToolAdded:Fire(tool)
	
	tool.AncestryChanged:Connect(function()
		if not tool:IsDescendantOf(game) then
			self:_removeTool(tool)
		end
	end)
end

function ToolTracker:_removeTool(tool)
	self._knownTools[tool] = false
	self._onToolRemoved:Fire(tool)
end

function ToolTracker:_cleanKnownTools()
	self._knownTools = {}
end

function ToolTracker:_setBackpack(backpack)
	self:_cleanKnownTools()
	self._currentBackpack = backpack
	
	local function onToolAdded(tool)
		if not tool:IsA("Tool") then
			return
		end

		if not self._knownTools[tool] then
			self:_addTool(tool)				
		end
	end
	
	for _, tool in backpack:GetChildren() do task.spawn(onToolAdded, tool) end
	backpack.ChildAdded:Connect(onToolAdded)
end

function ToolTracker:_beginTracking()
	self:_setBackpack(self:_fetchBackpack():expect())
	
	self.player.ChildAdded:Connect(function(backpack)
		if backpack:IsA("Backpack") then
			self:_setBackpack(backpack)
		end
	end)
end

return ToolTracker
