local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local AllDestructionRewards = require(ReplicatedStorage.Common.Configuration.DestructionRewardConfiguration.AllDestructionRewards)
local PlayerProfile = require(ServerScriptService.Server.PlayerProfileSystem.PlayerProfile)
local DestructionDataContainer = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructionDataContainer)
local NPCManager = require(script.Parent.NPCManager)
local NPCEvents = require(ReplicatedStorage.Common.Game.NPCSystem.NPCEvents)
local NPCDataContainer = require(ReplicatedStorage.Common.Game.NPCSystem.NPCDataContainer)
local NPCDataTypes = require(ReplicatedStorage.Common.Game.NPCSystem.NPCDataTypes)
local PedestrianPathNetwork = require(ReplicatedStorage.Common.CurveNetworks.PedestrianPathNetwork)
local Startup = require(ReplicatedStorage.Common.Startup)
local StreamingLib = require(ReplicatedStorage.TLib.StreamingLib)
local TimeLib = require(ReplicatedStorage.TLib.TimeLib)
local BezierPath = require(ReplicatedStorage.CommonUtils.BezierPath)

local function getCurveConnections(curveID, pointID)
	local curveConnectionIDs = {}

	for id, curveConnection in PedestrianPathNetwork.curveConnections do
		if id == "position" then
			continue
		end
		local influence = curveConnection[1]

		if influence[1] == curveID and influence[2] > (pointID or 0) then
			table.insert(curveConnectionIDs, id)
		end
	end

	return curveConnectionIDs
end

local function getRandomCurveConnection(curveID, pointID)
	for id, curveConnection in PedestrianPathNetwork.curveConnections do
		if id == "position" then
			continue
		end
		local influence = curveConnection[1]

		if influence[1] == curveID and influence[2] > (pointID or 0) then
			local the_stars_align = math.random(1, 2) == 1 or #getCurveConnections(curveID, pointID) < 2

			if the_stars_align then
				return id
			end
		end
	end

	return nil
end

local function getNearestCurve(origin)
	local lowestDistance = math.huge
	local resultCurveID, resultPointID = nil, nil

	for curveID, curve in PedestrianPathNetwork.curves do
		for pointID, point in curve do
			local distance = (point - origin).Magnitude
			if distance < lowestDistance then
				lowestDistance = distance
				resultCurveID = curveID
				resultPointID = pointID
			end
		end
	end

	return resultCurveID, resultPointID
end

local function followPath(destructibleID : string, curveID : number, pointID : number)
	local path : BezierPath.Path = BezierPath.new(PedestrianPathNetwork.curves[curveID], 300)
	local curveConnectionId : number = getRandomCurveConnection(curveID, pointID)
	local curveConnectionCFrame : CFrame?, curveConnectionTime : number?;

	if curveConnectionId then
		local curveConnection = PedestrianPathNetwork.curveConnections[curveConnectionId]
		curveConnectionCFrame, curveConnectionTime = path:CalculateClosestPoint(curveConnection.position)
	end

	local pathData : NPCDataTypes.PathData = {
		CurveConnectionID = curveConnectionId,
		CurveConnectionTime = curveConnectionTime,
		CurveConnectionCFrame = curveConnectionCFrame,
		Path = path,
		Direction = 1,
	}
	
	NPCManager.createPathData(destructibleID, pathData)
end

local function updateNPC(destructibleID : string, npc : NPCDataTypes.NPC, dt : number)
	local npcInstance : PVInstance? = StreamingLib.getInstance(npc.InstanceStreamableID)
	
	if npcInstance == nil then
		return
	end
	
	local rootCFrame = npcInstance:GetPivot()
	local humanoid = npcInstance:FindFirstChildOfClass("Humanoid")
	
	if npc.PathData == nil then
		local curveID : number, pointID : number = getNearestCurve(npcInstance:GetPivot().Position)
		
		followPath(destructibleID, curveID, pointID)
	else
		local pathData : NPCDataTypes.PathData = npc.PathData
		local path : BezierPath.Path = pathData.Path
		local direction : number = pathData.Direction
		local curveConnectionID : number = pathData.CurveConnectionID
		local curveConnectionTime : number = pathData.CurveConnectionTime
		local _curveConnectionCFrame : CFrame = pathData.CurveConnectionCFrame
		local pathLength : number = path:GetPathLength()
		local _closestCFrame : CFrame, closestTime : number = path:CalculateClosestPoint(rootCFrame.Position)
		local nextCFrame : CFrame = path:CalculateUniformCFrame(math.clamp(closestTime+(60*direction)/pathLength,0,1))
		local xOffset : number = npc.Traits.OffsetFromPath and npc.Traits.OffsetFromPath.X or 0
		
		humanoid:MoveTo((nextCFrame*CFrame.new(xOffset,0,0)).Position)
		
		if npc.ScaredUntil and TimeLib.getTime() < npc.ScaredUntil then
			humanoid.WalkSpeed = npc.Traits.RunSpeed
		else
			humanoid.WalkSpeed = npc.Traits.WalkSpeed
		end
		
		if curveConnectionTime then
			if closestTime >= curveConnectionTime then
				local curveConnection = PedestrianPathNetwork.curveConnections[curveConnectionID]
				followPath(curveConnection[2][1], curveConnection[2][2])
			end
		else
			if direction > 0 then
				if (closestTime+60/pathLength) >= 1 then
					NPCManager.destroyNPC(destructibleID)
				end
			else						
				if (closestTime-15/pathLength) <= 0 then
					NPCManager.destroyNPC(destructibleID)
				end
			end
		end
	end
end

local function OnHeartbeat(dt)
	for destructibleID : string, npc : NPCDataTypes.NPC in NPCDataContainer.Data.NPCs do
		updateNPC(destructibleID, npc, dt)
	end
end

Startup.RegStart(function()
	RunService.Heartbeat:Connect(OnHeartbeat)
	NPCEvents.NPCDamaged:Connect(function(destructibleID : string, damage : number, metadata : { InflictorUserIDString : string? }?)
		local _npc : NPCDataTypes.NPC = NPCDataContainer.Data.NPCs[destructibleID]
		local destructible = DestructionDataContainer.Data.Destructibles[destructibleID]
		
		if destructible.CurrentHealth <= 0 then
			PlayerProfile:Dispatch("FillBackpack", metadata.InflictorUserIDString, AllDestructionRewards.NPCKill)
		end
	end)
end)

return nil
