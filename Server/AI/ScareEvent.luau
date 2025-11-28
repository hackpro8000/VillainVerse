local ScareEvent = {}
ScareEvent.__index = ScareEvent

function ScareEvent.new()
	local self = setmetatable({}, ScareEvent)
	
	self.cframe = CFrame.new()
	self.duration = 1
	
	function self.setCFrame(cframe : CFrame)
		self.cframe = cframe
		
		return self
	end
	
	function self.setDuration(scareTime : number)
		self.duration = scareTime
		
		return self
	end
	
	return self
end

return ScareEvent
