-- Modifier.luau - Base modifier class (kept for backward compatibility)
-- New modifiers should use the functional approach like CineLib

local Modifier = {}
Modifier.__index = Modifier

function Modifier.new(modifierID, modifierFunction)
	local self = setmetatable({}, Modifier)
	
	self.ID = modifierID
	self._priority = 0
	self._modifierFunction = modifierFunction
	
	return self
end

function Modifier:SetPriority(priority)
	self._priority = priority
end

-- Backward compatibility: Update method that calls the functional modifier
function Modifier:Update(dt)
	if self._modifierFunction and self.character then
		local characterChanges = {}
		self._modifierFunction(characterChanges, self.character, dt)
	end
end

return Modifier
