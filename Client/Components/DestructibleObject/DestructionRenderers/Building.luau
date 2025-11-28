local Renderer = {}
Renderer.__index = Renderer

function Renderer:Init()
	local instance = self.object.instance
	
	self.origin = instance:GetPivot()
end

function Renderer:HealthChanged(new, old)
	local difference = old - new
	local max = self.object.data.maxHealth
	local size = self.object.instance:GetExtentsSize()
	
	self.object.instance:PivotTo(self.origin * CFrame.new(0,-(size.Y+1)*(1-new/max),0))
end

return Renderer
