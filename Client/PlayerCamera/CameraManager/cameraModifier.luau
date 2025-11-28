export type CameraModifierDef = {
	id : string,
	priority : number
}

local CameraModifier = {}
CameraModifier.__index = CameraModifier

function CameraModifier.new(def : CameraModifierDef)
	local self = setmetatable({}, CameraModifier)
	
	self.id = def.id
	self.priority = def.priority
	
	return self
end

function CameraModifier:PushChanges(properties)
	self._pushedChanges = properties
end

function CameraModifier:OnAdd()
	
end

function CameraModifier:OnUpdate(dt)
	
end

function CameraModifier:OnRemove()
	
end

return CameraModifier