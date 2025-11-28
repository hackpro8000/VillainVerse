local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CommonResources = game.ReplicatedStorage.CommonResources
local VehiclePrefabs = CommonResources.Prefabs.Vehicles

local BezierPath = require(game.ReplicatedStorage.CommonUtils.BezierPath)
local PedestrianPathNetwork = require(game.ReplicatedStorage.Common.CurveNetworks.PedestrianPathNetwork)
local Startup = require(game.ReplicatedStorage.Common.Startup)
local NPC = require(game.ServerScriptService.Server.Components.NPC)
local NPCManager = require(game.ServerScriptService.Server.Game.NPCSystem.NPCManager)
local NPCPedestrianManager = require(game.ServerScriptService.Server.Game.NPCSystem.NPCPedestrianManager)
local NPCDataContainer = require(ReplicatedStorage.Common.Game.NPCSystem.NPCDataContainer)
local NPCDataTypes = require(ReplicatedStorage.Common.Game.NPCSystem.NPCDataTypes)
local RandomUtil = require(game.ReplicatedStorage.CommonUtils.RandomUtil)
local CurveNetworkUtil = require(game.ReplicatedStorage.CommonUtils.CurveNetworkUtil)
local StreamingLib = require(ReplicatedStorage.TLib.StreamingLib)

local NPC_MIN_SPAWN_DISTANCE = 128
local NPC_MAX_SPAWN_DISTANCE = 256
local MAX_NPCS_PER_PLAYER = 15
local MAX_GROUP_SIZE = 2

local NPCPedestrianSpawner = {}
local PathMemory = {}
local SpawnPointMemory = {}
local CoroutineMemory = {}

function GetCharacterPosition(player)
	local character = player.Character

	if character then
		return character:GetPivot().Position
	end
end

function GetSpawnPointsWithinRadius(position, radius, minRadius, result)
	local result = result or {}

	for _, spawnPoint in SpawnPointMemory do
		local distance = (spawnPoint.cframe.Position - position).Magnitude
		
		if distance <= radius and distance > minRadius then
			table.insert(result, spawnPoint)
		end
	end

	return result
end

function GetNPCsWithinRadius(position, radius)
	local result = {}

	--for _, npc in NPC.getAll() do
	--	if (npc:GetPivot().Position - position).Magnitude <= radius then
	--		table.insert(result, npc)
	--	end
	--end
	
	for destructibleID : string, npc : NPCDataTypes.NPC in NPCDataContainer.Data.NPCs do
		local npcInstance = StreamingLib.getInstance(npc.InstanceStreamableID)
		
		if npcInstance == nil then
			continue
		end
		
		if (npcInstance:GetPivot().Position - position).Magnitude <= radius then
			table.insert(result, destructibleID)
		end
	end

	return result
end

function FindFirstAvailableSpawnPoint(spawnPoints, distanceBetween)
	for i, spawnPoint in spawnPoints do
		if #GetNPCsWithinRadius(spawnPoint.cframe.Position, distanceBetween) == 0 then
			return spawnPoint
		end
	end
end

function CollectDespawnableNPCs(npcs)
	local result = table.clone(npcs)

	for _, player in Players:GetPlayers() do
		local position = GetCharacterPosition(player)

		if position then
			for _, destructibleID : string in GetNPCsWithinRadius(position, NPC_MAX_SPAWN_DISTANCE + 15) do
				result[destructibleID] = nil
			end
		end
	end

	return result
end

function SpawnGroup(cframe, radius, amount, style)
	local seed = math.random()
	local amount = amount or 1
	
	for i = 1, amount do
		local randomOffset = CFrame.new(math.random()*radius*2,0,math.random()*radius*2)
		--local npc = NPC.generate(cframe * randomOffset, style, {
		--	offsetFromPath = randomOffset
		--})
		local destructibleID : string = NPCPedestrianManager.generateNPC(cframe * randomOffset, style, seed, randomOffset)
	end
end

function SpawnPointGenerationCoroutine()
	local s = os.clock()

	local exhaustionTimer = 0
	for curveId, curve in PedestrianPathNetwork.curves do
		if not CurveNetworkUtil.GetCurveAttribute(PedestrianPathNetwork, curveId, "SpawningEnabled") then
			continue
		end
		
		local started = os.clock()
		local path = BezierPath.new(curve, 300)
		local interval = 5/path:GetPathLength()

		for t = 0, 1-(20*interval), interval do
			local uniformCFrame = path:CalculateUniformCFrame(t)
			local spawnPoint = {
				cframe = uniformCFrame,
				curveId = curveId,
				style = CurveNetworkUtil.GetCurveAttribute(PedestrianPathNetwork, curveId, "Style"),
				spawnRadius = CurveNetworkUtil.GetCurveAttribute(PedestrianPathNetwork, curveId, "SpawnWidth")/2
			}

			table.insert(SpawnPointMemory, spawnPoint)
		end

		exhaustionTimer += os.clock() - started

		if exhaustionTimer >= 0.999 then
			print("EXHAUSTED! Taking a break from generating pedestrian spawn points.")
			exhaustionTimer = 0
			task.wait()
		end
	end

	print(`{#SpawnPointMemory} pedestrian spawn points generated in {os.clock() - s}s.`)
end

function SpawningCoroutine(player)
	while true do
		if not workspace:GetAttribute("EnableAISpawning") then
			local position = GetCharacterPosition(player)

			if position then
				local npcs = GetNPCsWithinRadius(position, NPC_MAX_SPAWN_DISTANCE)
				local spawnPoints = GetSpawnPointsWithinRadius(position, NPC_MAX_SPAWN_DISTANCE, NPC_MIN_SPAWN_DISTANCE)
				local spawnPoint = FindFirstAvailableSpawnPoint(spawnPoints, 30)

				if #npcs < MAX_NPCS_PER_PLAYER then
					if spawnPoint then
						SpawnGroup(spawnPoint.cframe, spawnPoint.spawnRadius, math.random(1, MAX_GROUP_SIZE), spawnPoint.style)
					end
				end
			end
		end

		task.wait(0.5)
	end
end

function DespawningCoroutine()
	workspace:SetAttribute("_npcCount", #NPC.getAll())
	while true do
		--for _, npc in CollectDespawnableNPCs(NPC.getAll()) do
		--	if not npc.associatedVehicle and not npc.data.borrowed then
		--		npc.instance:Destroy()
		--	end
		--end
		
		for destructibleID : string, npc : NPCDataTypes.NPC in CollectDespawnableNPCs(NPCDataContainer.Data.NPCs) do
			NPCManager.destroyNPC(destructibleID)
		end

		task.wait()
	end
end

function HandlePlayerAdded(player)
	CoroutineMemory[player] = task.spawn(SpawningCoroutine, player)
end

function HandlePlayerRemoving(player)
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

return NPCPedestrianSpawner