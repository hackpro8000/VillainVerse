local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local CommonResources = ReplicatedStorage.CommonResources

local DestructibleFactory = require(ServerScriptService.Server.Game.DestructionSystem.DestructibleFactory)
local StyleDefinition = require(ReplicatedStorage.Common.Configuration.PedestrianSpawningConfiguration.StyleDefinition)
local BodyColorDefinition = require(ReplicatedStorage.Common.Configuration.PedestrianSpawningConfiguration.BodyColorDefinition)
local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local NPCDataTypes = require(ReplicatedStorage.Common.Game.NPCSystem.NPCDataTypes)
local NPCDataContainer = require(ReplicatedStorage.Common.Game.NPCSystem.NPCDataContainer)
local StreamingLib = require(ReplicatedStorage.TLib.StreamingLib)
local RandomUtil = require(ReplicatedStorage.CommonUtils.RandomUtil)

local NPCManager = {}

function NPCManager.borrowNPC(destructibleID : string)
	DataLibReplicator.dispatch(destructibleID)
	.action("BorrowNPC")
	.to("NPCDataContainer")
	.proceed()
end

function NPCManager.unborrowNPC(destructibleID : string)
	DataLibReplicator.dispatch(destructibleID)
	.action("UnborrowNPC")
	.to("NPCDataContainer")
	.proceed()
end

function NPCManager.moveNPCTo(destructibleID : string, position : Vector3)
	local npc = NPCDataContainer.Data.NPCs[destructibleID]
	local instance = StreamingLib.getInstance(npc.InstanceStreamableID)
	local humanoid = instance and instance:FindFirstChildOfClass("Humanoid")
	
	if humanoid ~= nil then
		humanoid:MoveTo(position)
	end
end

function NPCManager.generateTraits(seed : number) : NPCDataTypes.Traits
	local seed = seed or tick()
	local rng = Random.new(seed)
	
	return {
		WalkSpeed = rng:NextNumber(7, 9),
		RunSpeed = rng:NextNumber(14, 17),
		ReactionTime = rng:NextNumber(0, 0.350)
	}
end

function NPCManager.createPathData(destructibleID : string, pathData : NPCDataTypes.PathData)
	DataLibReplicator.dispatch(destructibleID, pathData)
	.action("CreatePathData")
	.to("NPCDataContainer")
	.proceed()
end

function NPCManager.destroyPathData(destructibleID : string, pathData : NPCDataTypes.PathData)
	DataLibReplicator.dispatch(destructibleID)
	.action("DestroyPathData")
	.to("NPCDataContainer")
	.proceed()
end

function NPCManager.generateNPC(cframe : CFrame, style : string, seed : number?) : string
	local instance = generateInstance(cframe, style, NPCManager.generateTraits(seed))
	
	instance.Parent = workspace
	
	return NPCManager.createNPC(instance)
end

function NPCManager.createNPC(instance : Instance, traits : NPCDataTypes.Traits?) : string
	local traits : NPCDataTypes.Traits = traits or NPCManager.generateTraits()
	local destructibleID : string = createDestructible(instance)
	local npc : NPCDataTypes.NPC = {
		DestructibleID = destructibleID,
		InstanceStreamableID = StreamingLib.getID(instance),
		Traits = NPCManager.generateTraits(),
		EmotionalState = "Normal",
		IsBorrowed = false
	}
	
	DataLibReplicator.dispatch(destructibleID, npc)
	.action("CreateNPC")
	.to("NPCDataContainer")
	.proceed()
	
	return destructibleID
end

function NPCManager.destroyNPC(destructibleID : string)
	local npc = NPCDataContainer.Data.NPCs[destructibleID]
	local instance = StreamingLib.getInstance(npc.InstanceStreamableID)
	
	if instance ~= nil then
		instance:Destroy()
	end
	
	DataLibReplicator.dispatch(destructibleID)
	.action("DestroyNPC")
	.to("NPCDataContainer")
	.proceed()

	DestructibleFactory.destroyDestructible(destructibleID)
end

function unanchor(instance)
	for _, part in instance:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = false
		end
	end
end

function applyBodyColor(instance, color)
	local bodyColor = instance:FindFirstChildOfClass("BodyColors") or Instance.new("BodyColors", instance)

	bodyColor.HeadColor3 = color
	bodyColor.LeftArmColor3 = color
	bodyColor.LeftLegColor3 = color
	bodyColor.RightArmColor3 = color
	bodyColor.RightLegColor3 = color
	bodyColor.TorsoColor3 = color
end

function getRandomBodyColor()
	return BodyColorDefinition[RandomUtil.WeightedRandomIndex(BodyColorDefinition:GetWeights())]
end

function generateInstance(cframe : CFrame, style : string) : Instance
	local instance = CommonResources.Prefabs.NPCs:FindFirstChild(RandomUtil.RandomValue(StyleDefinition[style])):Clone()

	applyBodyColor(instance, getRandomBodyColor().Color)
	unanchor(instance)
	instance:PivotTo(cframe)

	return instance
end

function createDestructible(instance : Instance)
	return DestructibleFactory.createDestructible({
		InstanceStreamableID = StreamingLib.getID(instance),
		CashReward = 0,
		CurrentHealth = 100,
		MaximumHealth = 100,
	})
end

return NPCManager
