local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local CommonResources = game.ReplicatedStorage.CommonResources
local VehiclePrefabs = CommonResources.Prefabs.Vehicles

local BezierPath = require(game.ReplicatedStorage.CommonUtils.BezierPath)
local MainRoadNetwork = require(game.ReplicatedStorage.Common.CurveNetworks.MainRoadNetwork)
local Startup = require(game.ReplicatedStorage.Common.Startup)
local Vehicle = require(game.ServerScriptService.Server.Components.Vehicle)
local NPC = require(game.ServerScriptService.Server.Components.NPC)
local RandomUtil = require(game.ReplicatedStorage.CommonUtils.RandomUtil)
local CurveNetworkUtil = require(game.ReplicatedStorage.CommonUtils.CurveNetworkUtil)
local SpawningProbability = require(game.ReplicatedStorage.Common.Configuration.VehicleSpawningConfiguration.SpawningProbability)
local ColorProbability = require(game.ReplicatedStorage.Common.Configuration.VehicleSpawningConfiguration.ColorProbability)

local VEHICLE_MAX_SPAWN_DISTANCE = 512
local VEHICLE_MIN_SPAWN_DISTANCE = 256
local MAX_VEHICLES_PER_PLAYER = 25

--[[
	ONLY APPLICABLE IN STUDIO!
]]
if RunService:IsStudio() then
	MAX_VEHICLES_PER_PLAYER = 5
end

local VehicleSpawnhandler = {}
local PathMemory = {}
local SpawnPointMemory = {}
local ParkingSpotMemory = {}
local CoroutineMemory = {}

local function limitTable(t, limiter)
	local limiter = limiter or t
	
	for i, v in t do
		if not limiter[i] then
			t[i] = nil
		end
	end
	
	return t
end

local function GetCharacterPosition(player)
	local character = player.Character
	
	if character then
		return character:GetPivot().Position
	end
end

local function GetSpawnPointsWithinRadius(position, radius, minRadius, result)
	local result = result or {}
	
	for _, spawnPoint in SpawnPointMemory do
		if (spawnPoint.cframe.Position - position).Magnitude <= radius and (spawnPoint.cframe.Position - position).Magnitude > minRadius then
			table.insert(result, spawnPoint)
		end
	end
	
	return result
end

local function GetParkingSpotsWithinRadius(position, radius)
	local result = {}
	
	for _, parkingSpot in ParkingSpotMemory do
		if (parkingSpot.cframe.Position - position).Magnitude <= radius then
			table.insert(result, parkingSpot)
		end
	end
	
	return result
end

local function GetVehiclesWithinRadius(position, radius)
	local result = {}
	
	for _, vehicle in Vehicle.getAll() do
		if (vehicle:GetPivot().Position - position).Magnitude <= radius then
			table.insert(result, vehicle)
		end
	end
	
	return result
end

local function GetRandomColor()
	return RandomUtil.WeightedRandomIndex(ColorProbability)
end

local function GetFittingVehiclePrefabs(size)
	local result = {}
	
	for i, prefab in VehiclePrefabs:GetChildren() do
		local extentsSize = prefab:GetExtentsSize()
		
		if extentsSize.X <= size.X and extentsSize.Y <= size.Y and extentsSize.Z <= size.Z then
			table.insert(result, prefab)
		end
	end
	
	return result
end

local function GetFittingVehicleProbabilities(size)
	local result = {}
	
	for prefabName, probability in SpawningProbability do
		local prefab = VehiclePrefabs:FindFirstChild(prefabName)
		local extentsSize = prefab:GetExtentsSize()

		if extentsSize.X <= size.X and extentsSize.Y <= size.Y and extentsSize.Z <= size.Z then
			result[prefabName] = probability
		end
	end
	
	return result
end

local function GetRandomVehiclePrefab(limiter)
	local children = VehiclePrefabs:GetChildren()
	--return children[math.random(1, #children)]
	local name = RandomUtil.WeightedRandomIndex(limitTable(SpawningProbability, limiter))
	local prefab = VehiclePrefabs:FindFirstChild(name)
	
	return prefab or children[math.random(1, #children)]
end

local function CollectDespawnableVehicles(vehicles)
	local result = table.clone(vehicles)
	
	for _, player in Players:GetPlayers() do
		local position = GetCharacterPosition(player)
		
		if position then
			for __, vehicle in GetVehiclesWithinRadius(position, VEHICLE_MAX_SPAWN_DISTANCE) do
				result[vehicle.instance] = nil
			end
		end
	end
	
	return result
end

local function FindFirstAvailableSpawnPoint(spawnPoints, distanceBetweenVehicles)
	for _, spawnPoint in spawnPoints do
		if #GetVehiclesWithinRadius(spawnPoint.cframe.Position, distanceBetweenVehicles) == 0 then
			return spawnPoint
		end
	end
end

local function SpawnPointGenerationCoroutine()
	local s = os.clock()

	local exhaustionTimer = 0
	for curveId, curve in MainRoadNetwork.curves do
		if not CurveNetworkUtil.GetCurveAttribute(MainRoadNetwork, curveId, "SpawningEnabled") then
			continue
		end
		
		local spacing = CurveNetworkUtil.GetCurveAttribute(MainRoadNetwork, curveId, "SpawnPointSpacing") or 100
		
		local started = os.clock()
		local path = BezierPath.new(curve, 300)
		local interval = spacing/path:GetPathLength()
		local length = path:GetPathLength()

		for t = 0, 1, interval do
			local uniformCFrame = path:CalculateUniformCFrame(t)
			local spawnPoint = {
				cframe = uniformCFrame,
				curveId = curveId,
			}

			table.insert(SpawnPointMemory, spawnPoint)
		end

		exhaustionTimer += os.clock() - started

		if exhaustionTimer >= 0.999 then
			print("EXHAUSTED! Taking a break from generating AI vehicle spawn points.")
			exhaustionTimer = 0
			task.wait()
		end
	end
	
	print(`{#SpawnPointMemory} AI vehicle spawn points generated in {os.clock() - s}s.`)
	
	s = os.clock()
	
	for i, parkingSpotPart in CollectionService:GetTagged("ParkingSpot") do
		local cframe, size = parkingSpotPart.CFrame, parkingSpotPart.Size
		local parkingSpot = {
			cframe = cframe*CFrame.new(0,-size.Y/2,0),
			size = size,
			spawningProbabilities = GetFittingVehicleProbabilities(size)
		}
		
		table.insert(ParkingSpotMemory, parkingSpot)
	end

	print(`{#ParkingSpotMemory} AI vehicle parking spots generated in {os.clock() - s}s.`)
end

local function AddNPCs(vehicle)
	vehicle.linkedNPCs = {}
	local driverSeat = vehicle:FindFirstComponent("DriverSeat")
	local driverNPC = NPC.generate(vehicle:GetPivot(), "Casual")
	
	driverSeat.instance.Seat:Sit(driverNPC:GetHumanoid())
	table.insert(vehicle.linkedNPCs, driverNPC)
end

local function NormalSpawning(player)
	local position = GetCharacterPosition(player)

	if position then
		local spawnPoints = GetSpawnPointsWithinRadius(position, VEHICLE_MAX_SPAWN_DISTANCE, VEHICLE_MIN_SPAWN_DISTANCE)
		local spawnPoint = FindFirstAvailableSpawnPoint(spawnPoints, 20)

		if spawnPoint then
			if #GetVehiclesWithinRadius(position, VEHICLE_MAX_SPAWN_DISTANCE) < MAX_VEHICLES_PER_PLAYER then
				local vehiclePrefab = GetRandomVehiclePrefab()

				if vehiclePrefab then
					local vehicle = Vehicle.fromPrefab(vehiclePrefab)
					local color = GetRandomColor()

					AddNPCs(vehicle)
					vehicle:PivotTo(spawnPoint.cframe)
					vehicle:FindFirstComponent("AnimatedBody"):ApplyColor(color)
					vehicle:FindFirstComponentOfType("AIController"):FollowPath(spawnPoint.curveId, 1)
					vehicle.instance.Parent = workspace
				end
			end
		end
	end
end

local function ParkedSpawning(player)
	local position = GetCharacterPosition(player)

	if position then
		local spawnPoints = GetParkingSpotsWithinRadius(position, VEHICLE_MAX_SPAWN_DISTANCE)
		local spawnPoint = FindFirstAvailableSpawnPoint(spawnPoints, 30)

		if spawnPoint then
			if #GetVehiclesWithinRadius(position, VEHICLE_MAX_SPAWN_DISTANCE) < MAX_VEHICLES_PER_PLAYER then
				local vehiclePrefab = GetRandomVehiclePrefab()

				if vehiclePrefab then
					local vehicle = Vehicle.fromPrefab(vehiclePrefab)
					local color = GetRandomColor()

					vehicle:PivotTo(spawnPoint.cframe)
					vehicle:FindFirstComponent("AnimatedBody"):ApplyColor(color)
					vehicle:FindFirstComponentOfType("WheelController").started():andThen(function(wheelController)
						wheelController.brake = 1
					end)
					vehicle.instance.Parent = workspace
				end
			end
		end
	end
end

local function SpawningCoroutine(player)
	task.wait(5)
	
	while true do
		if workspace:GetAttribute("EnableAISpawning") then
			NormalSpawning(player)
			ParkedSpawning(player)
		end	
		
		task.wait()
	end
end

local function DespawningCoroutine()
	while true do
		workspace:SetAttribute("_vehicleCount", #Vehicle.getAll())
		for _, vehicle in CollectDespawnableVehicles(Vehicle.getAll()) do			
			if vehicle.linkedNPCs then
				for i, v in vehicle.linkedNPCs do
					v.instance:Destroy()
				end
			end
			vehicle.instance:Destroy()
		end
		
		task.wait(2)
	end
end

local function HandlePlayerAdded(player)
	CoroutineMemory[player] = task.spawn(SpawningCoroutine, player)
end

local function HandlePlayerRemoving(player)
	task.cancel(CoroutineMemory[player])
end

Startup.RegStart(function()
	for _, player in Players:GetPlayers() do
		HandlePlayerAdded(player)
	end
	Players.PlayerAdded:Connect(HandlePlayerAdded)
	Players.PlayerRemoving:Connect(HandlePlayerRemoving)

	task.spawn(SpawnPointGenerationCoroutine)
	task.spawn(DespawningCoroutine)
end)

return VehicleSpawnhandler