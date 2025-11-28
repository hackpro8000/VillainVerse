-- SERVER!

-- TODO: WRITE A NEW TOOL FRAMEWORK! THIS IS ACTUAL GARBAGE, TRISTEN. -Tristen

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local ReplicaServer = require(game.ReplicatedStorage.CommonUtils.ReplicaServer)
local Trove = require(game.ReplicatedStorage.Packages.Trove)

local ToolClassToken = ReplicaServer.NewClassToken("PlayerTool")

local ToolRegistry = {}
local _registeredTools = {}
local _toolObjects = {}

function keysOnly(tbl)
	local new = {}
	for key, _ in pairs(tbl) do
		table.insert(new, key)
	end
	return new
end

function ToolRegistry.registerToolClass(toolClass)
	assert(toolClass.ToolType, "ToolClass must specify ToolType!")
	
	_registeredTools[toolClass.ToolType] = toolClass
	toolClass.__index = toolClass
	toolClass.Client = toolClass.Client or {}
	
	return toolClass
end

local function getOrCreateToolObject(tool, player)
	assert(tool:GetAttribute("ToolType"), `{tool} has no ToolType attribute!`)
	assert(_registeredTools[tool:GetAttribute("ToolType")], `No ToolClass exists for {tool:GetAttribute("ToolType")}`)
	
	local toolClass = _registeredTools[tool:GetAttribute("ToolType")]
	local toolObjectId = tool:GetAttribute("ToolObjectId") or HttpService:GenerateGUID(false)
	local toolObject = _toolObjects[toolObjectId]
	local isNew = false
	
	if not toolObject then
		isNew = true
		toolObject = setmetatable({}, toolClass)
		
		toolObject.trove = Trove.new()
		toolObject.tempCleanup = Trove.new()
		toolObject.toolObjectId = toolObjectId
		toolObject.toolInstance = tool
		toolObject.player = player
		
		local startingData = {}

		if toolObject.CreateData then
			toolObject:CreateData(startingData)
		end

		startingData.__clientMethods = keysOnly(toolClass.Client)

		local replica = ReplicaServer.NewReplica({
			ClassToken = ToolClassToken,
			Tags = {toolObjectId=toolObjectId},
			Data = startingData,
			Replication = "All",
		})
		
		toolObject.replica = replica
		toolObject.data = replica.Data
		
		replica:ConnectOnServerEvent(function(caller, methodName, ...)
			if caller == player then
				if toolClass.Client[methodName] then
					toolClass.Client[methodName](toolObject, ...)
				end
			end
		end)
		
		toolObject.tempCleanup:AttachToInstance(tool)
		toolObject.trove:AttachToInstance(tool)
		toolObject.trove:Add(function()
			if toolObject.OnDestroy then
				toolObject:OnDestroy()
			end
			
			_toolObjects[toolObjectId] = nil
		end)
		toolObject.trove:Add(replica)
		
		_toolObjects[toolObjectId] = toolObject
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
	
	return toolObject, isNew
end

local function handlePlayerAdded(player)
	local function handleNewBackpack(backpack)
		local function handleNewTool(tool)
			if not tool:GetAttribute("UseLegacy") then
				return
			end
			
			local toolObject, isNew = getOrCreateToolObject(tool, player)
			
			if isNew then
				toolObject.trove:Connect(tool.Equipped, function()
					toolObject.tempCleanup:Clean()
					if toolObject.Equipped then
						toolObject:Equipped()
					end
				end)
				toolObject.trove:Connect(tool.Unequipped, function()
					if toolObject.Unequipped then
						toolObject:Unequipped()
					end
					toolObject.tempCleanup:Clean()
				end)
			end
		end
		
		for _, tool in backpack:GetChildren() do
			task.spawn(handleNewTool, tool)
		end
		backpack.ChildAdded:Connect(handleNewTool)
	end
	
	handleNewBackpack(player:WaitForChild("Backpack"))
	player.ChildAdded:Connect(function(child)
		if child:IsA("Backpack") then
			handleNewBackpack(child)
		end
	end)
end

local function handlePlayerRemoving(player)
	
end

Players.PlayerAdded:Connect(handlePlayerAdded)
Players.PlayerRemoving:Connect(handlePlayerRemoving)

return ToolRegistry
