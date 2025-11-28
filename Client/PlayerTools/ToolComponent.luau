local CommonPackages = game.ReplicatedStorage.Packages

local Trove = require(CommonPackages.Trove)

local ToolComponent = {}
ToolComponent.__index = ToolComponent

local function NewToolComponent(componentType)
	local self = setmetatable({}, ToolComponent)
	self.__index = self

	self.componentType = componentType
	self._activeInstances = {}

	return self
end

function ToolComponent.Instance(parentClass, toolEntity, toolComponentInstance)
	local self = setmetatable({}, parentClass)

	self.toolEntity = toolEntity
	self.toolComponentInstance = toolComponentInstance
	self.temp = Trove.new()
	self.cleanup = Trove.new()

	function self.sendToServerAsync(...)
		return self.toolEntity.toServer:SendToComponentAsync(...)
	end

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

function ToolComponent:_listenToChange(path, ...)
	return self.toolEntity:_listenToChange(`componentData.{self.id}.{path}`, ...)
end

function ToolComponent:_listenToNewKey(path, ...)
	return self.toolEntity:_listenToNewKey(`componentData.{self.id}.{path}`,...)
end

function ToolComponent:_listenToArrayInsert(path, ...)
	return self.toolEntity:_listenToArrayInsert(`componentData.{self.id}.{path}`, ...)
end

function ToolComponent:_listenToArraySet(path, ...)
	return self.toolEntity:_listenToArraySet(`componentData.{self.id}.{path}`, ...)
end

function ToolComponent:_listenToArrayRemove(path, ...)
	return self.toolEntity:_listenToArrayRemove(`componentData.{self.id}.{path}`, ...)
end

function ToolComponent:GetAttribute(...)
	return self.toolComponentInstance:GetAttribute(...)
end

function ToolComponent:GetSibling(id)
	return self.toolEntity.components[id]
end

return NewToolComponent