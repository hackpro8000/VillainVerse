--[[
	[??] Script Description:
	
	This is the heart of the server.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local F = script.Parent

local Loader = require(ReplicatedStorage.Packages.Loader)
local LoadChildren = Loader.LoadChildren
local LoadDescendants = Loader.LoadDescendants
local Startup = require(ReplicatedStorage.Common.Startup)
local DataLib = require(ReplicatedStorage.TLib.DataLib)
local DataLibReplicator = require(ReplicatedStorage.TLib.DataLibReplicator)

-- [?] Load different directories
LoadChildren(F.Components)
LoadChildren(F.Game)
LoadChildren(F.PlayerProfileSystem)
LoadChildren(F.User)
LoadChildren(F.PlayerTools)
LoadChildren(F.PlayerToolsLegacy)
LoadChildren(F.AI)
LoadChildren(F.World)
LoadChildren(F.Developer)

-- [?] Start the boot cycle
Startup.init()
DataLibReplicator:Init()
DataLib.Networking:Start()
Startup.start()

-- [?] Wait for the game to close and end the boot cycle
game:BindToClose(Startup.close)
