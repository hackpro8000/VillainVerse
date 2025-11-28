local CommonUtils = game.ReplicatedStorage.CommonUtils

local RunService = game:GetService("RunService")

local TweenUtil = require(CommonUtils.TweenUtil)

return function(button)
	local rng = Random.new()
	local anim = TweenUtil.NewTweenObject()
		.setLoop(true)
		.setInstances {button=button, iconSubject=button["3DIcon"].Subject}
		.setDuration(2)
		.setUpdateSignal(RunService.RenderStepped)
	
	function anim:OnPlay()
		self._randomAxis = rng:NextUnitVector()
		self._randomAxis1 = rng:NextUnitVector()
	end
	
	function anim:OnLoop()
		self._randomAxis = self._randomAxis1
		self._randomAxis1 = rng:NextUnitVector()
	end
	
	function anim:UpdateAnimation(dt, alpha, absoluteAlpha, timeElapsed, totalTimeElapsed)
		self.instances.iconSubject:PivotTo(CFrame.fromAxisAngle(self._randomAxis:Lerp(self._randomAxis1, alpha), math.sin(alpha*math.pi*2)*math.rad(15)))
	end
	
	function anim:OnStop()
		self.instances.iconSubject:PivotTo(CFrame.identity)
	end
	
	return anim
end