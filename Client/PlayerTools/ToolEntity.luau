local CommonUtils = game.ReplicatedStorage.CommonUtils
local CommonPackages = game.ReplicatedStorage.Packages
local LocalPlayer = game.Players.LocalPlayer

local ReplicaClass = require(CommonUtils.ReplicaClass)
local Loader = require(CommonPackages.Loader)

local ToolComponents = Loader.LoadChildren(script.Parent.ToolComponents)
local ToolEntity = ReplicaClass("ToolEntity")

function ToolEntity.getFromToolInstance(toolInstance)
	for id, toolEntity in ToolEntity:GetInstances() do
		if toolEntity.toolInstance == toolInstance then
			return toolEntity
		end
	end
end

function ToolEntity:IsOwned()
	return self.player == LocalPlayer
end

function ToolEntity:Init(data, constructArgs)
	local toolInstance = constructArgs.toolInstance
	local player = constructArgs.player

	self.equipped = toolInstance.Parent == player.Character
	self.toolInstance = toolInstance
	self.player = player

	self:_initComponents(data, constructArgs)
	self:_beginListening()
end

function ToolEntity:_initComponents(data, constructArgs)
	local componentsFolder = self.toolInstance:FindFirstChild("Components")

	self.components = {}

	if componentsFolder then
		for i, toolComponentInstance in componentsFolder:GetChildren() do
			local toolComponentType = toolComponentInstance:GetAttribute("ComponentType")

			if not toolComponentType then
				continue
			end

			local toolComponentClass = ToolComponents[toolComponentType]

			if not toolComponentClass then
				continue
			end

			local component = toolComponentClass:Instance(self, toolComponentInstance)
			local componentData = data.componentData[toolComponentInstance.Name] or {}

			component.id = toolComponentInstance.Name
			component:Init(componentData, data, constructArgs)
			component.data = componentData

			self.components[component.id] = component
		end
	end
end

function ToolEntity:_beginListening()
	self.toolInstance.Equipped:Connect(function()
		self.equipped = true
		self:_callComponentsAsync("_cleanTemp_")
		self:_callComponentsAsync("Equip")
	end)

	self.toolInstance.Unequipped:Connect(function()
		self.equipped = false
		self:_callComponentsAsync("_cleanTemp_")
		self:_callComponentsAsync("Unequip")
	end)
end

function ToolEntity:_callComponents(methodName, ...)
	for i, component in self.components do
		local componentMethod = component[methodName]
		if componentMethod then
			componentMethod(component, ...)
		end
	end
end

function ToolEntity:_callComponentsAsync(methodName, ...)
	for i, component in self.components do
		local componentMethod = component[methodName]
		if componentMethod then
			task.spawn(componentMethod, component, ...)
		end
	end
end

function ToolEntity:Start()
	self:_callComponentsAsync("Start")
end

function ToolEntity:OnDestroy()
	self:_callComponents("_onDestroy")
	self:_callComponents("OnDestroy")
end

return ToolEntity
