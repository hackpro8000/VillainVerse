local Modifier = {}
Modifier.__index = Modifier

function Modifier.new(modifierID)
	local self = setmetatable({}, Modifier)
	
	self.ID = modifierID
	self._priority = 0
	
	return self
end

function Modifier:SetPriority(priority)
	self._priority = priority
end

function Modifier:Update(dt)
	
end

return Modifier
