local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils

local TweenService = game:GetService("TweenService")

local HoverAnimation = require(script.HoverAnimation)
local PerFrame = require(CommonUtils.PerFrame)
local Trove = require(CommonPackages.Trove)
local Signal = require(CommonPackages.Signal)

local Randomizer = Random.new(math.random())

local Button3D = {}
Button3D.__index = Button3D

local function lerp(a, b, x)
	return a + (b-a) * x
end

local function randomAxis()
	local randomVector = Vector3.new(math.random(), math.random(), math.random())
	local randomDirection = randomVector.Unit
	return randomDirection
end

function Button3D.new(buttonInstance)
	local self = setmetatable({}, Button3D)

	self.instance = buttonInstance
	self._hoverAnimation = HoverAnimation(buttonInstance)
	self._cleanup = Trove.new()
	self._cleanup:AttachToInstance(buttonInstance)
	self._onInputLeft = self._cleanup:Construct(Signal)
	
	self:_initInput()
	
	return self
end

function Button3D:_spinningAnim()
	local axis = Randomizer:NextUnitVector()
	
	PerFrame.RenderStepped(2, function(dt, elapsed)
		local alpha = elapsed/2
		local modifiedAlpha = TweenService:GetValue(alpha, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		
		self.instance["3DIcon"].Subject:PivotTo(CFrame.fromAxisAngle(axis, math.pi*4*modifiedAlpha))
	end)
end

function Button3D:_initInput()
	self.instance.Button.MouseEnter:Connect(function()
		self._hoverAnimation:Play()
	end)
	
	self.instance.Button.MouseLeave:Connect(function()
		self._hoverAnimation:Stop()
	end)
	
	self.instance.Button.MouseButton1Down:Connect(function(x, y)
		self._onInputLeft:Fire(true, x, y)
	end)
	
	self.instance.Button.MouseButton1Down:Connect(function(x, y)
		self._onInputLeft:Fire(false, x, y)
	end)
end

function Button3D:OnInput(callback)
	return self._onInputLeft:Connect(callback)
end

return Button3D
