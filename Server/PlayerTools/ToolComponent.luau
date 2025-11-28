local CommonPackages = game.ReplicatedStorage.Packages

local Trove = require(CommonPackages.Trove)

local ToolComponent = {}
ToolComponent.__index = ToolComponent

local function NewToolComponent(componentType)
	local self = setmetatable({}, ToolComponent)
	self.__index = self

	self.componentType = componentType
	self._activeInstances = {}
	self.fromClient = {}

	return self
end

function ToolComponent.Instance(parentClass, toolEntity, toolComponentInstance)
	local self = setmetatable({}, parentClass)
	
	self.toolEntity = toolEntity
	self.toolComponentInstance = toolComponentInstance
	self.cleanup = Trove.new()
	self.temp = Trove.new()
	
	return self
end

function ToolComponent:AddTemp(...)
	return self.temp:Add(...)
end

function ToolComponent:_cleanTemp_()
	self.temp:Clean()
end

function ToolComponent:Init(data, toolEntityData, constructArgs)
	
end

function ToolComponent:Start()
	
end

function ToolComponent:Equip()
	
end

function ToolComponent:Unequip()
	
end

function ToolComponent:_onDestroy()
	self.cleanup:Destroy()
end

function ToolComponent:OnDestroy()
	
end

function ToolComponent:_setValue(path, ...)
	return self.toolEntity:_setValue(`componentData.{self.id}.{path}`, ...)
end

function ToolComponent:_setValues(path, ...)
	return self.toolEntity:_setValues(`componentData.{self.id}.{path}`, ...)
end

function ToolComponent:_arrayInsert(path, ...)
	return self.toolEntity:_arrayInsert(`componentData.{self.id}.{path}`, ...)
end

function ToolComponent:_arraySet(path, ...)
	return self.toolEntity:_arraySet(`componentData.{self.id}.{path}`, ...)
end

function ToolComponent:_arrayRemove(path, ...)
	return self.toolEntity:_arrayRemove(`componentData.{self.id}.{path}`, ...)
end

function ToolComponent:GetAttribute(...)
	return self.toolComponentInstance:GetAttribute(...)
end

function ToolComponent:GetSibling(id)
	return self.toolEntity.components[id]
end

return NewToolComponent