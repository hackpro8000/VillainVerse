--[[
	[??] Script Description:
	
	This is the heart of the client.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local F = script.Parent

local Loader = require(ReplicatedStorage.Packages.Loader)
local LoadChildren = Loader.LoadChildren
local Iris = require(game.ReplicatedStorage.CommonUtils.Iris)
local ReplicaClient = require(ReplicatedStorage.CommonUtils.ReplicaClient)
local Startup = require(ReplicatedStorage.Common.Startup)
local DataLib = require(ReplicatedStorage.TLib.DataLib)
local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)

if not game:IsLoaded() then
	game.Loaded:Wait()
end

-- [?] Initialize Iris
Iris.Init()

-- [?] Handle Replica Data
Startup.RegStart(function()
	ReplicaClient.RequestData()
	DataLibReplicator:Init()
	DataLib.Networking:Start()
end)

-- [?] Load different directories
LoadChildren(F.Components)
LoadChildren(F.PlayerProfileSystem)
LoadChildren(F.User)
LoadChildren(F.PlayerTools)
LoadChildren(F.PlayerToolsLegacy)
LoadChildren(F.Character)
LoadChildren(F.Developer)
LoadChildren(F.PlayerCamera)
LoadChildren(F.Game)
LoadChildren(F.World)
LoadChildren(F.EventDrivers)
LoadChildren(F.PlayerUI)
LoadChildren(F.UI)

-- [?] Start the boot cycle
Startup.init()
Startup.start()