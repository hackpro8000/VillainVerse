local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils
local Common = game.ReplicatedStorage.Common
local Client = game.ReplicatedStorage.Client

local RunService = game:GetService("RunService")

local Comm = require(CommonPackages.Comm)
local Loader = require(CommonPackages.Loader)
local Matter = require(CommonUtils.Matter)
local WorldMain = require("./World")

local ReplicationComm = Comm.ClientComm.new(Common.Commspace, true, "PlayerStatusEffectsHandler:Replication")
local Replication = {}
Replication.event = "Heartbeat"
Replication.priority = math.huge

local _componentPathMap = {}
local _entIDMap = {}
local _pendingPayloads = {}
local _processPayload = ReplicationComm:GetSignal("ProcessPayload")
local _requestPayload = ReplicationComm:GetSignal("RequestPayload")

local function processPayload(payload)
	for serverEntIDStr, componentMap in payload do
		local serverEntID = tonumber(serverEntIDStr)
		local clientEntID = _entIDMap[serverEntID]

		if clientEntID and next(componentMap) == nil then
			WorldMain:despawn(clientEntID)
			_entIDMap[serverEntID] = nil
		end

		local componentsToInsert, componentsToRemove = {}, {}

		for path, container in componentMap do
			local component = getComponent(path)

			if container.data then
				if clientEntID and WorldMain:contains(clientEntID) then
					local componentInstance = WorldMain:get(clientEntID, component)

					if componentInstance then
						table.insert(componentsToInsert, componentInstance:patch(container.data))
					else
						table.insert(componentsToInsert, component(container.data))
					end
				else
					table.insert(componentsToInsert, component(container.data))
				end
			else
				table.insert(componentsToRemove, component)
			end
		end

		if clientEntID == nil then
			clientEntID = WorldMain:spawn(unpack(componentsToInsert))

			_entIDMap[serverEntID] = clientEntID
		else
			if #componentsToInsert > 0 then
				WorldMain:insert(clientEntID, unpack(componentsToInsert))
			end

			if #componentsToRemove > 0 then
				WorldMain:remove(clientEntID, unpack(componentsToRemove))
			end
		end
	end
end

function Replication.system()
	for i, payload in _pendingPayloads do
		processPayload(payload)
		table.remove(_pendingPayloads, i)
	end
end

function getFromPath(cd : Instance, path : string)
	local cd = cd	
	local pathTbl = path:split(".")
	
	for _, name in pathTbl do
		cd = cd:FindFirstChild(name) or cd
	end
	
	return cd
end

function getComponent(path)
	if not _componentPathMap[path] then
		_componentPathMap[path] = require(getFromPath(Client, path))
	end
	
	local component = _componentPathMap[path]
	
	return component
end

_processPayload:Connect(processPayload)
_requestPayload:Fire()

return Replication
