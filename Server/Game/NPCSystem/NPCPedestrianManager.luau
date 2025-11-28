local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local CommonResources = ReplicatedStorage.CommonResources

local DestructibleFactory = require(ServerScriptService.Server.Game.DestructionSystem.DestructibleFactory)
local StyleDefinition = require(ReplicatedStorage.Common.Configuration.PedestrianSpawningConfiguration.StyleDefinition)
local BodyColorDefinition = require(ReplicatedStorage.Common.Configuration.PedestrianSpawningConfiguration.BodyColorDefinition)
local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)
local NPCDataTypes = require(ReplicatedStorage.Common.Game.NPCSystem.NPCDataTypes)
local NPCDataContainer = require(ReplicatedStorage.Common.Game.NPCSystem.NPCDataContainer)
local NPCManager = require(script.Parent.NPCManager)
local StreamingLib = require(ReplicatedStorage.TLib.StreamingLib)
local TimeLib = require(ReplicatedStorage.TLib.TimeLib)
local RandomUtil = require(ReplicatedStorage.CommonUtils.RandomUtil)

local NPCPedestrianManager = {}

function NPCPedestrianManager.generateNPC(cframe : CFrame, style : string, seed : number?, offsetFromPath : CFrame) : string
	local instance = generateInstance(cframe, style)
	
	instance.Parent = workspace
	
	return NPCPedestrianManager.createNPC(instance, NPCManager.generateTraits(seed), offsetFromPath)
end

function NPCPedestrianManager.createNPC(instance : Instance, traits : NPCDataTypes.Traits?, offsetFromPath : CFrame) : string
	local traits : NPCDataTypes.Traits = traits or NPCManager.generateTraits()
	local destructibleID : string = createDestructible(instance)
	local npc : NPCDataTypes.NPC = {
		DestructibleID = destructibleID,
		InstanceStreamableID = StreamingLib.getID(instance),
		Traits = traits,
		EmotionalState = "Normal",
		IsBorrowed = false
	}
	
	traits.OffsetFromPath = offsetFromPath
	
	DataLibReplicator.dispatch(destructibleID, npc)
	.action("CreateNPC")
	.to("NPCDataContainer")
	.proceed()
	
	return destructibleID
end

function NPCPedestrianManager.scarePedestriansInRadius(position : Vector3, radius : number, scareTimeMin : number, scareTimeMax : number)
	for destructibleID : string, npc : NPCDataTypes.NPC in NPCDataContainer.Data.NPCs do
		local instance : PVInstance = StreamingLib.getInstance(npc.InstanceStreamableID)
		local npcCFrame : CFrame = instance:GetPivot()
		local distance : number = (position - npcCFrame.Position).Magnitude
		local scareTime = math.random(scareTimeMin*1000, scareTimeMax*1000)/1000
		local scaredUntil = TimeLib.getTime() + scareTime
		
		if distance < radius then
			DataLibReplicator.dispatch(destructibleID, scaredUntil)
			.action("ScareNPC")
			.to("NPCDataContainer")
			.proceed()
		end
	end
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

return NPCPedestrianManager
