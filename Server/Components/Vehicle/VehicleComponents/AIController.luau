local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")

local VehicleComponentBase = require(script.Parent.Parent.VehicleComponentBase)
local CurveNetworkUtil = require(game.ReplicatedStorage.CommonUtils.CurveNetworkUtil)
local BezierPath = require(game.ReplicatedStorage.CommonUtils.BezierPath)
local UserActionManager = require(game.ReplicatedStorage.Client.User.UserActionManager)
local MainRoadNetwork = require(game.ReplicatedStorage.Common.CurveNetworks.MainRoadNetwork)
local TrafficLightGroups = require(game.ReplicatedStorage.Common.Configuration.AIConfiguration.TrafficLightGroups)

local AIController = VehicleComponentBase(script.Name)

local function getAllCharacters()
	local result = {}
	
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(result, player.Character)
		end
	end
	
	return result
end

local function safeNum(num)
	if num == num then
		return num
	else
		return 0
	end
end

local function pathWaypointsToVector3Table(waypoints : {PathWaypoint})
	local result = {}
	
	for _, waypoint in waypoints do
		table.insert(result, waypoint.Position)
	end
	
	return result
end

local function getCurvePointsAfter(curveId, pointId, result)
	local result = result or {}
	local curve = MainRoadNetwork.curves[curveId]
	
	for i = pointId, #curve do
		table.insert(result, curve[i])
	end
	
	return result
end

local function cutoffPointsAt(points, pointId)
	local result = {}
	
	for i = 1, pointId do
		table.insert(result, points[i])
	end
	
	return result
end

local function getCurveConnections(curveId, pointId)
	local curveConnectionIds = {}

	for id, curveConnection in MainRoadNetwork.curveConnections do
		if id == "position" then
			continue
		end
		local influence = curveConnection[1]

		if influence[1] == curveId and influence[2] > (pointId or 0) then
			table.insert(curveConnectionIds, id)
		end
	end

	return curveConnectionIds
end

local function getRandomCurveConnection(curveId, pointId)
	for id, curveConnection in MainRoadNetwork.curveConnections do
		if id == "position" then
			continue
		end
		local influence = curveConnection[1]

		if influence[1] == curveId and influence[2] > (pointId or 0) then
			local the_stars_align = math.random(1, 2) == 1 or #getCurveConnections(curveId, pointId) < 2
			
			if the_stars_align then
				return id
			end
		end
	end
end

local function getNearestCurve(origin)
	local lowestDistance = math.huge
	local resultCurveId, resultPointId = nil, nil
	
	for curveId, curve in MainRoadNetwork.curves do
		for pointId, point in curve do
			local distance = (point - origin).Magnitude
			if distance < lowestDistance then
				lowestDistance = distance
				resultCurveId = curveId
				resultPointId = pointId
			end
		end
	end
	
	return resultCurveId, resultPointId
end

function AIController:GetMainObstructionInstance(descendant)
	for _, vehicle in self.vehicle.getAll() do
		if descendant:IsDescendantOf(vehicle.instance) then
			return vehicle.instance
		end
	end

	for _, player in Players:GetPlayers() do
		if player.Character then
			if descendant:IsDescendantOf(player.Character) then
				return player.Character
			end
		end
	end
	
	return descendant
end

function AIController:GetObstructionType(descendant)
	local obstructionType = "Generic"
	
	for _, vehicle in self.vehicle.getAll() do
		if descendant:IsDescendantOf(vehicle.instance) then
			if vehicle.data.networkOwner then
				obstructionType = "PlayerVehicle"
			else
				obstructionType = "ServerVehicle"
			end
		end
	end
	
	for _, player in Players:GetPlayers() do
		if player.Character then
			if descendant:IsDescendantOf(player.Character) then
				obstructionType = "PlayerCharacter"
			end
		end
	end
	
	return obstructionType
end

function AIController:ShiftUp()
	if self:IsValidGear(self.transmission.currentGear + 1) then
		self.engine.throttle = 0
		self.isShifting = true
		self.transmission.clutchEngagement = 0
		self.transmission.currentGear += 1
		task.delay(self.attr["ShiftUpTime"], function()
			self.transmission.clutchEngagement = 1
			self.isShifting = false
		end)
	end
end

function AIController:ShiftDown()
	if self:IsValidGear(self.transmission.currentGear - 1) then
		self.engine.throttle = 1
		self.isShifting = true
		self.transmission.clutchEngagement = 0
		self.transmission.currentGear -= 1
		task.delay(self.attr["ShiftDnTime"], function()
			self.transmission.clutchEngagement = 1
			self.isShifting = false
		end)
	end
end

function AIController:StopPathfinding()
	self.pathfindingPath = nil
end

function AIController:PathfindTo(position)
	if self._generatingPath then
		return
	end
	
	self._generatingPath = true
	
	local rootCFrame = self.vehicle:GetRoot().CFrame
	local radius = math.max(self.extentsSize.X, self.extentsSize.Z)
	local path = PathfindingService:CreatePath{
		AgentRadius = radius,
		AgentHeight = self.extentsSize.Y,
		AgentCanJump = false,
		WaypointSpacing = 4,
		PathSettings = {
			SupportPartialPath = true
		}
	}
	
	path:ComputeAsync(rootCFrame.Position, position+Vector3.new(0,1,0))
	
	if path.Status == Enum.PathStatus.Success then
		print(path:GetWaypoints())
		self.pathfindingPath = BezierPath.new(pathWaypointsToVector3Table(path:GetWaypoints()), 25)
		--self.pathfindingPath:VisualizePath()
	end
	
	self._generatingPath = false
end

function AIController:StopFollowingPath()
	self.path = nil
	self.curveConnectionId = nil
	self.curveConnectionTime = nil
	self.curveId = nil
	self.pointId = nil
end

function AIController:FollowPath(curveId, pointId)
	local points = MainRoadNetwork.curves[curveId]
	local path = BezierPath.new(points, 300)
	local length = path:GetPathLength()
	local curveConnectionId = getRandomCurveConnection(curveId, pointId)
	local curveConnectionCFrame;
	local curveConnectionTime;
	local extraPoints;
	local extraPath;
	
	local stopTime = CurveNetworkUtil.GetCurveAttribute(MainRoadNetwork, curveId, "StopTime") or 0
	local stopLineInset = CurveNetworkUtil.GetCurveAttribute(MainRoadNetwork, curveId, "StopLineInset") or 0
	local stopLineTime;
	
	local trafficLightGroup = CurveNetworkUtil.GetCurveAttribute(MainRoadNetwork, curveId, "TrafficLightGroup")
	
	if curveConnectionId then
		local curveConnection = MainRoadNetwork.curveConnections[curveConnectionId]
		curveConnectionCFrame, curveConnectionTime = path:CalculateClosestPoint(curveConnection.position)
		extraPoints = getCurvePointsAfter(curveConnection[2][1], curveConnection[2][2], cutoffPointsAt(points, curveConnection[1][2]))
		extraPath = BezierPath.new(extraPoints, 300)
		--extraPath:VisualizePath()
	end
	
	if stopLineInset then
		stopLineTime = (length-stopLineInset)/length
	end
	
	self.speedLimit = CurveNetworkUtil.GetCurveAttribute(MainRoadNetwork, curveId, "SpeedLimit") or 200
	self.extraPath = extraPath
	self.path = path
	self.curveConnectionId = curveConnectionId
	self.curveConnectionTime = curveConnectionTime
	self.stopTime = stopTime
	self.stopLineTime = stopLineTime
	self.trafficLightGroup = trafficLightGroup
	self.curveId = curveId
	self.pointId = pointId
	
	--self.path:VisualizePath()
end

function AIController:Construct()
	self.vehicle:WeldToRoot(self.instance.RearPivot)
end

function AIController:Start()
	self.attr = self.instance:GetAttributes()
	self.horn = self.vehicle:FindFirstComponentOfType("Horn")
	self.engine = self.vehicle:FindFirstComponentOfType("Engine")
	self.wheelController = self.vehicle:FindFirstComponentOfType("WheelController")
	self.transmission = self.vehicle:FindFirstComponentOfType("Transmission")
	self.isShifting = false
	self.direction = 1
	self.shouldAccelerate = true
	self.stopFac = 0
	self.isObstructed = false
	self.extentsSize = self.vehicle.instance:GetExtentsSize()
	self:StartCheckingForObstructions()
	self:StartAI()
end

function AIController:IsValidGear(gear)
	return self.transmission.gearboxConfiguration[gear] ~= nil
end

function AIController:DriveToNormal(normal, speed, directionOverride)
	local rootCFrame = self.vehicle:GetRoot().CFrame
	local direction = -math.sign(normal.Z)
	local angle = -math.atan(normal.X/normal.Z)
	local oversteerFactor = math.clamp((math.abs(math.deg(angle))-self.attr["SlowDownForTurnsAngleMin"])/self.attr["SlowDownForTurnsAngleMax"], 0, 1)
	local speedlimit = math.huge
	
	if oversteerFactor ~= 0 then
		speedlimit = self.attr["SlowDownForTurnsSpeedMin"] + 
			(1-oversteerFactor) *
			(self.attr["SlowDownForTurnsSpeedMax"] - self.attr["SlowDownForTurnsSpeedMin"])
	end	
	
	local targetSpeed = math.clamp(speed or math.huge, 0, speedlimit)
	local speedDifference = targetSpeed-math.abs(self.relativeVelocity.Z)

	self.wheelController.steer = math.clamp(angle/math.rad(self.attr["TurningSensitivity"]), -1, 1) * direction * self.steerDecay
	self.direction = directionOverride or direction
	
	if not self.isShifting then
		local newThrottle = math.max(0, math.clamp(speedDifference/0.2, 0, 1))
		local newBrake = math.max(0, -math.clamp(speedDifference/5, 0, 1))
		
		if self.isObstructed then
			newThrottle = math.clamp(newThrottle - (1-self.obstructionFactor)*1.25, 0, 1)
			newBrake = math.clamp(newBrake + (1-self.obstructionFactor)*1.25, 0, 1)
		end
		
		if self.stopFac > 0 then
			newThrottle = math.clamp(1-self.stopFac*2, 0, 1)
			newBrake = math.clamp(self.stopFac, 0, 1)
		end
		
		self.engine.throttle = newThrottle
		self.wheelController.brake = newBrake
	end
end

function AIController:DriveTowardsPoint(point, speed, directionOverride)
	local rootCFrame = self.vehicle:GetRoot().CFrame
	local rearCFrame = self.instance.RearPivot.CFrame
	local normal = rearCFrame:PointToObjectSpace(point)
	
	self:DriveToNormal(normal, speed, directionOverride)
end

function AIController:ResetControls()
	self.engine.throttle = 0
	self.wheelController.steer = 0
	self.wheelController.brake = 1
	self.transmission.clutchEngagement = 0
end

function AIController:StartCheckingForObstructions()
	local extentsSize = self.vehicle.instance:GetExtentsSize()
	local params = RaycastParams.new()
	
	local function honkIfObstructed()
		if self.isObstructed then
			self.horn:Honk()
		end
	end
	
	self.obstructionDetectionCoroutine = task.spawn(function()
		while self.instance:IsDescendantOf(workspace) do
			local dt = task.wait(0.125)
			
			if self.vehicle.data.networkOwner then
				continue
			end
			
			if not self.path then
				continue
			end
			
			if not self.instance:IsDescendantOf(workspace) then
				break
			end
			
			debug.profilebegin("obstruction detection for AI")
			
			params.FilterDescendantsInstances = {self.vehicle:GetOtherVehicleInstances(), getAllCharacters()}
			params.FilterType = Enum.RaycastFilterType.Include
			params.RespectCanCollide = true
			
			local rootCFrame = self.vehicle:GetRoot().CFrame
			local steerAngle = CFrame.Angles(0, math.rad(self.wheelController.highestSteeringAngle), 0)
			local velocity = self.vehicle:GetRoot().AssemblyLinearVelocity
			local closestCFrame, closestTime = self.path:CalculateClosestPoint(rootCFrame.Position)
			local nextCFrame = self.path:CalculateUniformCFrame(closestTime+10/self.path:GetPathLength())
			local relativeVelocity = rootCFrame:VectorToObjectSpace(velocity)
			local lookDistance = velocity.Magnitude*5
			local lookDirection = ((nextCFrame.Position-closestCFrame.Position).Unit*math.max(lookDistance, 75))
			local result = workspace:Blockcast(rootCFrame:ToWorldSpace(CFrame.new(0,0,extentsSize.Z/2)), Vector3.new(extentsSize.X,1,1), lookDirection.Magnitude ~= math.huge and lookDirection or Vector3.yAxis, params)
			
			if result then
				local mainInstance = self:GetMainObstructionInstance(result.Instance)
				
				self.isObstructed = true
				self.obstructionFactor = result.Distance/lookDistance
				self.obstructionType = self:GetObstructionType(result.Instance)
				if self.obstructionInstance ~= mainInstance then
					self.obstructionInstance = mainInstance
					self.obstructionTimeStamp = os.clock()
					
					if self.obstructionType == "PlayerCharacter" or self.obstructionType == "PlayerVehicle" then
						if result.Distance <= 30 then
							task.delay(2, honkIfObstructed)
						end
					end
				end
				
				if result.Distance <= 30 then
					self.obstructionFactor = 0
				end
			else
				self.isObstructed = false
				self.obstructionFactor = 0
				self.obstructionInstance = nil
				self.obstructionType = nil
				self.obstructionTimeStamp = nil
			end
			
			debug.profileend()
		end
	end)
end

function AIController:StartAI()
	local driverSeat = self.vehicle:FindFirstComponent("DriverSeat")
	
	local function getCurviness(path, t0, t1)
		t1 = math.min(t1, 1)
		
		local length = path:GetPathLength()
		local totalAngle = 0
		local lastCFrame;
		
		for t = t0,t1,5/length do
			local cframe = path:CalculateUniformCFrame(t)
			
			if not lastCFrame then
				lastCFrame = cframe
				continue
			end
			
			local diff = lastCFrame:ToObjectSpace(cframe)
			local angle = math.atan(diff.X/diff.Z)
			
			totalAngle += math.abs(angle/diff.Z) * 2
			
			lastCFrame = cframe
		end
		
		return totalAngle
	end
	
	local function getStopLineFac(closestTime)
		if self.stopLineTime then
			return math.clamp((closestTime-self.stopLineTime)/(1-self.stopLineTime), 0, 1)
		end
		
		return 0
	end
	
	local function halt(duration)
		task.spawn(function()
			self.halted = true
			self.stopFac = 1
			
			task.wait(duration)
			
			self.stopFac = 0
			self.halted = false
		end)
	end
	
	self.AICoroutine = task.spawn(function()
		while self.instance:IsDescendantOf(game) do
			local dt = task.wait(1/30)
			
			debug.profilebegin("ai computations")
			
			if self.vehicle.data.networkOwner then
				self:ResetControls()
				
				continue
			end
			
			if not driverSeat.occupantCharacter then
				self:ResetControls()
				continue
			end
			
			if driverSeat.occupantIsPlayer then
				self:ResetControls()
				continue
			end
			
			if not self.instance:IsDescendantOf(workspace) then
				break
			end
			
			local extentsSize = self.vehicle.instance:GetExtentsSize()
			local rootCFrame = self.vehicle:GetRoot().CFrame
			local velocity = self.vehicle:GetRoot().AssemblyLinearVelocity
			local relativeVelocity = rootCFrame:VectorToObjectSpace(velocity)
			
			if not self.path and not self.pathfindingPath then
				local curveId, pointId = getNearestCurve(rootCFrame.Position)

				self:FollowPath(curveId, pointId)
			elseif self.pathfindingPath then
				local closestCFrame, closestTime = self.pathfindingPath:CalculateClosestPoint(rootCFrame.Position)
				local nextCFrame = self.pathfindingPath:CalculateUniformCFrame(closestTime + (10/self.pathfindingPath:GetPathLength()))
				local difference = closestCFrame:ToObjectSpace(nextCFrame)
				local angle = -math.atan(difference.X/difference.Z)
				local speedLimitFac = 1-math.clamp(math.abs(angle)/math.rad(4.5), 0, 1)

				self:DriveTowardsPoint(nextCFrame.Position, 30*speedLimitFac)

				if closestTime >= 1 then
					self:StopPathfinding()
				end
			elseif self.path then
				local pathLength = self.path:GetPathLength()
				local closestCFrame, closestTime = self.path:CalculateClosestPoint(rootCFrame.Position)
				local nextCFrame = self.path:CalculateUniformCFrame(closestTime + (self.direction*10/pathLength))
				local curviness = if self.extraPath then
					getCurviness(self.extraPath, closestTime - (10/pathLength), closestTime + 600/pathLength)
				else
					getCurviness(self.path, closestTime - (10/pathLength), closestTime + 600/pathLength)
				local difference = closestCFrame:ToObjectSpace(nextCFrame)
				local angle = -math.atan(difference.X/difference.Z)
				local speedLimitFac = 1-math.clamp(curviness/self.attr["PerceivedManeuverability"], 0, 0.9)
				local vehicleLengthTime = (self.attr["DistanceToFront"])/pathLength
				local stopLineFac = getStopLineFac(closestTime+vehicleLengthTime)
				
				self:DriveTowardsPoint(nextCFrame.Position, 150*speedLimitFac, 1)

				if not self.halted then
					self.stopFac = 0
				end

				if self.stopLineTime and self.stopTime > 0 then
					self.stopFac = stopLineFac
				end
				
				if self.trafficLightGroup then
					if TrafficLightGroups:GetColorAtTime(self.trafficLightGroup, os.time()) == "Red" then
						self.stopFac = stopLineFac
					else
						self.stopFac = 0
					end
				end
				
				if self.stopTime > 0 and stopLineFac >= 1 then
					self.stopLineTime = nil
					halt(self.stopTime)
				end

				if self.curveConnectionId then
					if closestTime >= self.curveConnectionTime then
						local curveConnection = MainRoadNetwork.curveConnections[self.curveConnectionId]

						self:FollowPath(curveConnection[2][1], curveConnection[2][2])
					end
				else
					if closestTime >= (pathLength-(25/pathLength))/pathLength then
						self.vehicle.instance:Destroy()
						
						if self.vehicle.linkedNPCs then
							for i, v in self.vehicle.linkedNPCs do
								v.instance:Destroy()
							end
						end	
					end
				end
			end
			
			debug.profileend()
		end
	end)
end

function AIController:PreDestruction()
	task.cancel(self.obstructionDetectionCoroutine)
	task.cancel(self.AICoroutine)
end

function AIController:HeartbeatUpdateOwned(dt)
	--if 1 then
	--	self.engine.throttle = math.max(0, getVertical())
	--	return
	--end

	local rootCFrame = self.vehicle:GetRoot().CFrame
	local velocity = self.vehicle:GetRoot().AssemblyLinearVelocity
	local relativeVelocity = rootCFrame:VectorToObjectSpace(velocity)
	local steerDecay = 1-math.clamp(math.abs(relativeVelocity.Z)/self.attr["TopTurningSpeed"], 0, 1-self.attr["MinTurning"])
	
	self.steerDecay = steerDecay
	self.relativeVelocity = relativeVelocity

	--if not self.path and not self.pathfindingPath then
	--	local curveId, pointId = getNearestCurve(rootCFrame.Position)
		
	--	self:FollowPath(curveId, pointId)
	--elseif self.pathfindingPath then
	--	local closestCFrame, closestTime = self.pathfindingPath:CalculateClosestPoint(rootCFrame.Position)
	--	local nextCFrame = self.pathfindingPath:CalculateUniformCFrame(closestTime + (10/self.pathfindingPath:GetPathLength()))
	--	local difference = closestCFrame:ToObjectSpace(nextCFrame)
	--	local angle = -math.atan(difference.X/difference.Z)
	--	local speedLimitFac = 1-math.clamp(math.abs(angle)/math.rad(4.5), 0, 1)

	--	self:DriveTowardsPoint(nextCFrame.Position, 30*speedLimitFac)
		
	--	if closestTime >= 1 then
	--		self:StopPathfinding()
	--	end
	--elseif self.path then
	--	local closestCFrame, closestTime = self.path:CalculateClosestPoint(rootCFrame.Position)
	--	local nextCFrame = self.path:CalculateUniformCFrame(closestTime + (self.direction*10/self.path:GetPathLength()))
	--	local difference = closestCFrame:ToObjectSpace(nextCFrame)
	--	local angle = -math.atan(difference.X/difference.Z)
	--	local speedLimitFac = 1-math.clamp(math.abs(angle)/math.rad(4.5), 0, 1)
		
	--	self:DriveTowardsPoint(nextCFrame.Position, 150*speedLimitFac, 1)
		
	--	if self.curveConnectionId then
	--		if closestTime >= self.curveConnectionTime then
	--			local curveConnection = MainRoadNetwork.curveConnections[self.curveConnectionId]
				
	--			self:FollowPath(curveConnection[2][1], curveConnection[2][2])
	--		end
	--	end
	--end

	if self.attr["TCSEnabled"] then
		for _, wheel in self.wheelController.wheels do
			if wheel.onGround then
				local brakeFac = math.clamp(wheel.wheelSlippage * self.attr["TCSSensitivity"], -1, 1)

				wheel.TCSBrakeTorque = -self.attr["TCSBrakeTorque"] * -brakeFac * dt
			end
		end
	end

	if not self.isShifting then
		--local clutchFac = math.abs((self.direction*-relativeVelocity.Z)/self.attr["ClutchEngagementSpeed"])
		--local halfClutchRevFac = math.clamp((self.engine.rpm-self.engine.attr["IdleRPM"])/(self.engine.attr["IdleRPM"]+3000), 0, 1)
		--local halfClutchFac = math.abs((self.direction*-relativeVelocity.Z)/(self.attr["ClutchEngagementSpeed"]/2)) * self.engine.throttle * 0.5

		--self.transmission.clutchEngagement = math.clamp(clutchFac + halfClutchFac + halfClutchRevFac, 0, 1)

		local baseClutchFac = math.clamp(self.transmission.feedbackRPM/self.engine.attr["IdleRPM"], 0, 1) * self.engine.throttle
		local halfClutchRevFac = math.clamp((self.engine.rpm-self.engine.attr["IdleRPM"])/(self.engine.attr["IdleRPM"]), 0, 1) * self.engine.throttle
		local halfClutchTorqueFac = math.clamp(1-safeNum((self.transmission.feedbackTorqueRaw-self.engine.outTorque)/5000), 0, 1)
		local halfClutchFac = math.abs((self.direction*-relativeVelocity.Z)/(self.attr["ClutchEngagementSpeed"]/2))
		
		self.transmission.clutchEngagement = math.clamp(baseClutchFac + halfClutchRevFac + halfClutchTorqueFac, 0, 1)

		if self.direction > 0 then
			if self.transmission.currentGear <= 0 then
				self.transmission.currentGear = 1
			end

			if self.transmission.clutchEngagement >= 0.9 then
				if self.engine.rpm >= self.attr["ShiftUpRPM"] and self.engine.throttle > 0 then
					self:ShiftUp()
				elseif self.engine.rpm <= self.attr["ShiftDnRPM"] then
					if self.transmission.currentGear > 1 then
						self:ShiftDown()
					end
				end
			end
		elseif self.direction < 0 then
			self.transmission.currentGear = -1
		end	
	end
end

return AIController
