-- CLIENT!

-- TODO: TRISTEN, WRITE A NEW TOOL FRAMEWORK, I CAN'T BARE TO LOOK AT THIS ANYMORE. - Tristen

-- THANK YOU FOR WRITING A NEW TOOL FRAMEWORK. 14th of May, Year 25 of the 21st century.

local ContextActionService = game:GetService("ContextActionService")
local HttpService = game:GetService("HttpService")

local ReplicaClient = require(game.ReplicatedStorage.CommonUtils.ReplicaClient)
local Trove = require(game.ReplicatedStorage.Packages.Trove)

local ToolRegistry = {}
local _registeredTools = {}
local _toolObjects = {}
local _toolReplicas = {}

function ToolRegistry.registerToolClass(toolClass)
	assert(toolClass.ToolType, "ToolClass must specify ToolType!")
	
	_registeredTools[toolClass.ToolType] = toolClass
	toolClass.__index = toolClass
	
	function toolClass.getActive()
		return toolClass._active
	end
	
	return toolClass
end

local function fetchToolReplica(toolObjectId, shouldWait)
	if shouldWait then
		while not _toolReplicas[toolObjectId] do
			task.wait()
		end
	end
	
	return _toolReplicas[toolObjectId]
end

local function setActiveToolObject(tool, toolObject)
	local toolClass = _registeredTools[tool:GetAttribute("ToolType")]
	
	toolClass._active = toolObject
end

local function getOrCreateToolObject(tool)
	if not tool:GetAttribute("ToolType") then
		return
	end
	assert(_registeredTools[tool:GetAttribute("ToolType")], `No ToolClass exists for {tool:GetAttribute("ToolType")}`)
	
	local toolClass = _registeredTools[tool:GetAttribute("ToolType")]
	local toolObjectId = tool:GetAttribute("ToolObjectId") or HttpService:GenerateGUID(false)
	local toolObject = _toolObjects[toolObjectId]
	local isNew = false
	
	if not toolObject then
		toolObject = setmetatable({}, toolClass)
		local replica = fetchToolReplica(toolObjectId, toolClass.RequiresReplica)
		
		toolObject.replica = replica
		toolObject.data = replica and replica.Data or nil
		toolObject.trove = Trove.new()
		toolObject.tempCleanup = Trove.new()
		toolObject.toolObjectId = toolObjectId
		toolObject.toolInstance = tool
		
		if replica then
			local clientMethods = replica.Data.__clientMethods
			
			for _, methodName in clientMethods do
				toolObject[methodName] = function(_,...)
					replica:FireServer(methodName, ...)
				end
			end
		end

		toolObject.tempCleanup:AttachToInstance(tool)
		toolObject.trove:AttachToInstance(tool)
		toolObject.trove:Add(function()
			if toolObject.OnDestroy then
				toolObject:OnDestroy()
			end
			
			_toolObjects[toolObjectId] = nil
		end)
		
		_toolObjects[toolObjectId] = toolObject
		
		isNew = true
	end
	
	tool:SetAttribute("ToolObjectId", toolObjectId)
	
	if isNew then
		if toolObject.Construct then
			toolObject:Construct()
		end

		if toolObject.Start then
			toolObject:Start()
		end
	end
	
	return toolObject
end

ContextActionService.LocalToolEquipped:Connect(function(tool)
	local toolObject = getOrCreateToolObject(tool)
	
	if toolObject and toolObject.Equipped then
		toolObject.tempCleanup:Clean()
		toolObject:Equipped()
		setActiveToolObject(tool, toolObject)
	end
end)

ContextActionService.LocalToolUnequipped:Connect(function(tool)
	local toolObject = _toolObjects[tool:GetAttribute("ToolObjectId")]
	
	if toolObject and toolObject.Unequipped then
		toolObject:Unequipped()
		toolObject.tempCleanup:Clean()
		setActiveToolObject(tool)
	end
end)

ReplicaClient.ReplicaOfClassCreated("PlayerTool", function(replica)
	_toolReplicas[replica.Tags.toolObjectId] = replica
	
	replica:AddCleanupTask(function()
		_toolReplicas[replica.Tags.toolObjectId] = nil
	end)
end)

return ToolRegistry
