local CommonPackages = game.ReplicatedStorage.Packages

local Signal = require(CommonPackages.Signal)
local Trove = require(CommonPackages.Trove)

local Button = {}
Button.__index = Button

function Button.new(guiButton : GuiButton)
	local self = setmetatable({}, Button)
	
	self.instance = guiButton
	self._cleanup = Trove.new()
	self._onLeft = Signal.new()
	self._onRight = Signal.new()
	
	self:_startInputDetection()
	
	return self
end

function Button:_newTask(taskFunc)
	return self._cleanup:Add(task.spawn(taskFunc))
end

function Button:_startInputDetection()
	local function detectLeftDown()
		while true do			
			self.instance.MouseButton1Down:Wait()
			
			self._onLeft:Fire(true)
			self:LeftDown()
		end
	end
	
	local function detectLeftUp()
		while true do
			self.instance.MouseButton1Up:Wait()
			
			self._onLeft:Fire(false)
			self:LeftUp()
		end
	end	
	
	local function detectRightDown()
		while true do
			self.instance.MouseButton2Down:Wait()
			
			self._onRight:Fire(true)
			self:RightDown()
		end
	end
	
	local function detectRightUp()
		while true do
			self.instance.MouseButton2Up:Wait()
			
			self._onRight:Fire(false)
			self:RightUp()
		end
	end
	
	self:_newTask(detectLeftDown)
	self:_newTask(detectLeftUp)
	self:_newTask(detectRightDown)
	self:_newTask(detectRightUp)
end

function Button:LeftDown() end
function Button:LeftUp() end
function Button:RightDown() end
function Button:RightUp() end

function Button:OnLeft(callback)
	return self._onLeft:Connect(callback)
end

function Button:OnRight(callback)
	return self._onRight:Connect(callback)
end

return Button
