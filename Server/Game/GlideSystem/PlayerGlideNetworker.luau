-- Player Glide Networker
-- Handles server-side glide state and networking similar to FallDamageSystem

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local NetLibServer = require(ReplicatedStorage.TLib.NetLib.NetLibServer)
local GlideState = require(ReplicatedStorage.Common.Game.GlideSystem.GlideState)
local GlideConfig = require(ReplicatedStorage.Common.Configuration.GlideConfiguration.GlideConfig)

-- Remote events for glide state synchronization
local RE_StartGlide = NetLibServer.RemoteEvent("GlideSystem/StartGlide")
local RE_EndGlide = NetLibServer.RemoteEvent("GlideSystem/EndGlide")

local function onPlayerAdded(player: Player)
	-- Initialize a glider instance for the player
	local userIDString = player.UserId
	local gliderID = tostring(userIDString)
	
	-- Create default glider data
	local gliderData = {
		isGliding = false,
		isEnabled = true,
		descentSpeed = GlideConfig.MaxFallSpeed
	}
	
	-- Add glider to state
	GlideState:GetServer().addGlider(gliderID, gliderData)
	
	if GlideConfig.Debug.EnableDebugPrints then
		print(`Initialized glider for player {player.Name} (ID: {gliderID})`)
	end
end

-- Handle player leaving
local function onPlayerRemoving(player: Player)
	local userIDString = player.UserId
	local gliderID = tostring(userIDString)
	
	-- Remove glider from state
	GlideState:GetServer().removeGlider(gliderID)
	
	if GlideConfig.Debug.EnableDebugPrints then
		print(`Removed glider for player {player.Name} (ID: {gliderID})`)
	end
end

-- Connect player events
Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

RE_StartGlide.OnServerEvent:Connect(function(player : Player)
	local userIDString = tostring(player.UserId)

	GlideState:GetServer().startGlide.withMiddleware(function(player1: Player)
		return player1 ~= player
	end).proceed(userIDString)
end)

return nil