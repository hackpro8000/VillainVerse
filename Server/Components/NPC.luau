local ServerScriptService = game:GetService("ServerScriptService")
local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils
local Server = game.ServerScriptService.Server

local AllDestructionRewards = require(Common.Configuration.DestructionRewardConfiguration.AllDestructionRewards)
local BezierPath = require(CommonUtils.BezierPath)
local DamageHandler = require(Server.Game.DamageHandler)
local PlayerProfile = require(ServerScriptService.Server.PlayerProfileSystem.PlayerProfile)
local ReplicaComponent = require(CommonUtils.ReplicaComponent)
local PedestrianPathNetwork = require(Common.CurveNetworks.PedestrianPathNetwork)
local Trove = require(CommonPackages.Trove)
local RandomUtil = require(CommonUtils.RandomUtil)
local StyleDefinition = require(Common.Configuration.PedestrianSpawningConfiguration.StyleDefinition)
local BodyColorDefinition = require(Common.Configuration.PedestrianSpawningConfiguration.BodyColorDefinition)

local CommonResources = game.ReplicatedStorage.CommonResources

local NPC = ReplicaComponent {
	Tag = script.Name
}

local function unanchor(instance)
	for _, part in instance:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = false
		end
	end
end

local function applyBodyColor(instance, color)
	local bodyColor = instance:FindFirstChildOfClass("BodyColors") or Instance.new("BodyColors", instance)

	bodyColor.HeadColor3 = color
	bodyColor.LeftArmColor3 = color
	bodyColor.LeftLegColor3 = color
	bodyColor.RightArmColor3 = color
	bodyColor.RightLegColor3 = color
	bodyColor.TorsoColor3 = color
end

local function getRandomBodyColor()
	return BodyColorDefinition[RandomUtil.WeightedRandomIndex(BodyColorDefinition:GetWeights())]
end

local function getCurveConnections(curveId, pointId)
	local curveConnectionIds = {}

	for id, curveConnection in PedestrianPathNetwork.curveConnections do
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
	for id, curveConnection in PedestrianPathNetwork.curveConnections do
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

	for curveId, curve in PedestrianPathNetwork.curves do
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

function NPC:_addCoroutine(coroutineTask)
	self.cleanup:Add(coroutineTask)
end

function NPC:CreateData(data)
	data.offsetFromPath = data.offsetFromPath or CFrame.new(0,0,0)
end

function NPC:Construct()
	self.healthTracker = DamageHandler.addHealthTracker(self.instance, self:GetHumanoid().MaxHealth)
	self.reactionTime = NumberRange.new(0.07, 0.5)
	self.scaredWalkSpeed = 16
	self.scareEvent = nil
	self.scaredUntil = nil
	self.cleanup = Trove.new()
	self:StartPathingCoroutine()
	self:StartDespawningCoroutine()
	
	function self.healthTracker.WhenDamaged(_,damage, player, metadata)
		local metadata = metadata or {}
		
		self:DealDamage(damage)
		
		if metadata.knockbackPower and metadata.attackPosition then
			local attackPosition = metadata.attackPosition
			local direction = (self:GetDifferenceToPoint(attackPosition)*Vector3.new(1,0,1)+Vector3.new(0,2,0)).Unit
			
			self:ApplyKnockback(
				metadata.knockbackPower, 
				direction
			)
		end
		
		if metadata.scareEvent then
			self:Scare(metadata.scareEvent)
		end
	end
	
	function self.healthTracker.WhenHealed(_,heal)
		
	end
	
	function self.healthTracker.WhenKilled(_, player)
		PlayerProfile:Dispatch("FillBackpack", tostring(player.UserId), AllDestructionRewards.NPCKill)
	end
end

function NPC:SetNetworkOwner(player)
	self.setValue("networkOwner", player)
end

function NPC:Borrow()
	self.setValue("borrowed", true)
end

function NPC:Unborrow()
	self.setValue("borrowed", false)
	
	task.delay(4, function()
		self:GetHumanoid().PlatformStand = false
	end)
end

function NPC:GetReactionTime()
	return math.random(self.reactionTime.Min*100, self.reactionTime.Max*100)/100
end

function NPC:Scare(scareEvent)
	local rootCFrame = self:GetPivot()
	local scareEventCFrame = scareEvent.cframe

	task.wait(self:GetReactionTime())

	if self.path then
		local path = self.path
		local pathLength = path:GetPathLength()
		local closestCFrame, closestTime = path:CalculateClosestPoint(rootCFrame.Position)
		local closestCFrame1, closestTime1 = path:CalculateClosestPoint(scareEventCFrame.Position)
		
		self.direction = math.sign(closestTime-closestTime1)
	end
	
	self.scareEvent = scareEvent
	self.scaredUntil = os.time() + scareEvent.duration or 2
end

function NPC:Calm()
	self.scareEvent = nil
	self.scaredUntil = nil
end

function NPC:GetPivot()
	return self.instance:GetPivot()
end

function NPC:GetHumanoid()
	return self.instance:FindFirstChildOfClass("Humanoid")
end

function NPC:GetAttribute(name)
	return self.instance:GetAttribute(name)
end

function NPC:GetDifferenceToPoint(point)
	return (self:GetPivot().Position - point)
end

function NPC:GetDistanceFromPoint(point)
	return (self:GetPivot().Position - point).Magnitude
end

function NPC:PivotTo()
	self.instance:PivotTo()
end

function NPC:DealDamage(damage, metadata)
	self:GetHumanoid():TakeDamage(damage)
end

function NPC:ApplyKnockback(power, direction)
	local pulseDuration = 0.1
	local knockbackVelocity = Instance.new("BodyVelocity")
	knockbackVelocity.Velocity = direction * power
	knockbackVelocity.MaxForce = Vector3.one * math.huge
	knockbackVelocity.Parent = self:GetHumanoid().RootPart
	
	task.delay(pulseDuration, function()
		knockbackVelocity:Destroy()
	end)
end

function NPC:HeartbeatUpdate()
	local root = self.instance:FindFirstChild("HumanoidRootPart")
	
	if root and root:IsDescendantOf(workspace) then
		root:SetNetworkOwner(self.data.networkOwner)
	end
	
	if self.scareEvent then
		if os.time() >= (self.scaredUntil or 0) then
			self:Calm()
		end
	end
end

function NPC:StartDespawningCoroutine()
	self:_addCoroutine(task.spawn(function()
		local humanoid = self:GetHumanoid()
		
		humanoid.Died:Wait()
		
		task.wait(5)
		
		self.instance:Destroy()
	end))
end

function NPC:StartPathingCoroutine()
	local humanoid = self:GetHumanoid()
	
	local function followPath(curveId, pointId)
		local path = BezierPath.new(PedestrianPathNetwork.curves[curveId], 300)
		local curveConnectionId = getRandomCurveConnection(curveId, pointId)
		local curveConnectionCFrame, curveConnectionTime;
		
		if curveConnectionId then
			local curveConnection = PedestrianPathNetwork.curveConnections[curveConnectionId]
			curveConnectionCFrame, curveConnectionTime = path:CalculateClosestPoint(curveConnection.position)
		end
		
		self.curveConnectionId = curveConnectionId
		self.curveConnectionCFrame = curveConnectionCFrame
		self.curveConnectionTime = curveConnectionTime
		self.path = path
		self.direction = 1
	end
	
	self:_addCoroutine(task.spawn(function()
		while true do
			local dt = task.wait(0.25)
			
			if self.data.borrowed then
				continue
			end
			
			if humanoid.SeatPart then
				continue
			end
			
			if not self.instance:IsDescendantOf(workspace) then
				break
			end
			
			local rootCFrame = self.instance:GetPivot()
			
			if not self.path then
				local nearestCurveId, nearestPointId = getNearestCurve(self.instance.PrimaryPart.Position)
				
				followPath(nearestCurveId, nearestPointId)
			elseif self.path then
				local path = self.path
				local pathLength = path:GetPathLength()
				local closestCFrame, closestTime = path:CalculateClosestPoint(rootCFrame.Position)
				local nextCFrame = path:CalculateUniformCFrame(math.clamp(closestTime+(60*self.direction)/pathLength,0,1))
				
				if self.scareEvent then
					humanoid.WalkSpeed = 16
				else
					humanoid.WalkSpeed = 8
				end
				humanoid:MoveTo((nextCFrame*CFrame.new(self.data.offsetFromPath.X,0,0)).Position)
				
				if self.curveConnectionTime then
					if closestTime >= self.curveConnectionTime then
						local curveConnection = PedestrianPathNetwork.curveConnections[self.curveConnectionId]
						followPath(curveConnection[2][1], curveConnection[2][2])
					end
				else
					if self.direction > 0 then
						if (closestTime+60/pathLength) >= 1 then
							self.instance:Destroy()
						end
					else						
						if (closestTime-15/pathLength) <= 0 then
							self.instance:Destroy()
						end
					end
				end
			end
		end
	end))
end

function NPC:PreDestruction()
	self.cleanup:Clean()
end

function NPC.generate(cframe, style, data)
	local bodyColor = getRandomBodyColor()
	local instance = CommonResources.Prefabs.NPCs:FindFirstChild(RandomUtil.RandomValue(StyleDefinition[style])):Clone()
	
	applyBodyColor(instance, bodyColor.Color)
	unanchor(instance)
	
	instance.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
	instance.Humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.DisplayWhenDamaged
	instance:PivotTo(cframe)
	instance.Parent = workspace
	
	return NPC.constructComponent(instance, data)
end

return NPC:Init()