local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils
local Common = game.ReplicatedStorage.Common
local Server = game.ServerScriptService.Server

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Comm = require(CommonPackages.Comm)
local Matter = require(CommonUtils.Matter)
local WorldMain = require("./World")

local ReplicatedComponents = require(script.ReplicatedComponents)
local ReplicationComm = Comm.ServerComm.new(Common.Commspace, "PlayerStatusEffectsHandler:Replication")
local _processPayload = ReplicationComm:CreateSignal("ProcessPayload")
local _requestPayload = ReplicationComm:CreateSignal("RequestPayload")
local Replication = {}
Replication.event = "Heartbeat"
Replication.priority = math.huge

function Replication.system()
	local changes = {}
	
	for component, path in ReplicatedComponents do
		for entID : number, record in WorldMain:queryChanged(component) do
			local entIDStr = tostring(entID)
			
			if not changes[entIDStr] then
				changes[entIDStr] = {}
			end
			
			changes[entIDStr][path] = {
				data = record.new
			}
		end
	end
	
	if next(changes) then
		_processPayload:FireAll(changes)
	end
end

_requestPayload:Connect(function(player)
	local payload = {}
	
	for component, path in ReplicatedComponents do
		for entID : number, componentInstance in WorldMain:query(component) do
			local entIDStr = tostring(entID)
			
			if not payload[entIDStr] then
				payload[entIDStr] = {}
			end
			
			if componentInstance then
				payload[entIDStr][path] = {
					data = componentInstance
				}
			end
		end
	end
	
	_processPayload:Fire(player, payload)
end)

return Replication
