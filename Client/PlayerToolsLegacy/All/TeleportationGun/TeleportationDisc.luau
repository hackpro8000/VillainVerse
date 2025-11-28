local Client = game.ReplicatedStorage.Client
local CommonResources = game.ReplicatedStorage.CommonResources
local CommonPackages = game.ReplicatedStorage.Packages

local RunService = game:GetService("RunService")

local CharacterManager = require(Client.Character.CharacterManager)
local Promise = require(CommonPackages.Promise)
local Signal = require(CommonPackages.Signal)
local Trove = require(CommonPackages.Trove)

local TeleportationDiscPrefab = CommonResources.Prefabs.Projectiles.TeleportationDisc

local TeleportationDisc = {}
TeleportationDisc.__index = TeleportationDisc

function TeleportationDisc.new()
	local self = setmetatable({}, TeleportationDisc)

	self._trove = Trove.new()
	self.instance = self._trove:Add(TeleportationDiscPrefab:Clone())
	self.travelSpeed = 100
	self.hasFinishedTravelling = false
	self.hasStartedTravelling = false
	
	self.onTravelFinished = self._trove:Add(Signal.new())
	
	function self.setTravelSpeed(speed)
		self.travelSpeed = speed
		
		return self
	end
	
	function self.setTrajectory(origin, destination)
		self.origin = origin
		self.destination = destination
		
		return self
	end
	
	function self.startTravel()
		self.startedTravelOn = os.clock()
		self.hasStartedTravelling = true
		self.instance.Parent = workspace
		
		return self
	end
	
	function self.travelFinished()
		if self.hasFinishedTravelling then
			return Promise.resolve()
		end
		
		return Promise.fromEvent(self.onTravelFinished)
	end
	
	self._trove:Connect(RunService.Heartbeat, function(dt)
		self:_physicsUpdate(dt)
	end)
	
	return self
end

function TeleportationDisc:_physicsUpdate(dt)
	if self.hasStartedTravelling and not self.hasFinishedTravelling then
		local totalTravelDistance = (self.origin - self.destination).Magnitude
		local totalTravelTime = totalTravelDistance / self.travelSpeed
		local currentTravelTime = os.clock() - self.startedTravelOn
		local alpha = math.clamp(currentTravelTime / totalTravelTime, 0, 1)
		local startingCFrame = CFrame.new(self.origin, self.destination)
		local currentCFrame = startingCFrame * CFrame.new(0,0,-totalTravelDistance * alpha)

		self.instance:PivotTo(currentCFrame)
		
		if alpha == 1 then
			self.hasFinishedTravelling = true
			self.onTravelFinished:Fire()
		end
	end
end

function TeleportationDisc:Destroy()
	task.defer(function()
		self._trove:Destroy()
	end)
end

return TeleportationDisc
