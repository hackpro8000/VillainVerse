-- Local Player Glide Detection
-- Detects when player enters/exits freefall and updates glide state

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Grappler = require(ReplicatedStorage.Client.PlayerToolsLegacy.All.Grappler)
local GlideState = require(ReplicatedStorage.Common.Game.GlideSystem.GlideState)
local NetLibClient = require(ReplicatedStorage.TLib.NetLib.NetLibClient)

local RE_StartGlide = NetLibClient.RemoteEvent("GlideSystem/StartGlide")
local RE_EndGlide = NetLibClient.RemoteEvent("GlideSystem/EndGlide")

local LocalPlayer = Players.LocalPlayer
local LocalUserIDString = `{LocalPlayer.UserId}`

local function raycastToGround(character : Model, distance : number)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = {character}
	
	return workspace:Raycast(character:GetPivot().Position, Vector3.yAxis * distance, raycastParams)
end

local function Update(dt : number, character : Model, humanoid : Humanoid)
	local glider = GlideState.Data.Gliders[LocalUserIDString]
	local grappler = Grappler.getActive()
	local raycast = raycastToGround(character, -30)
	local canGlide = true

	if glider == nil then
		return
	end

	if raycast and raycast.Instance then
		canGlide = false
	end

	if humanoid.RootPart.AssemblyLinearVelocity.Y >= 0 then
		canGlide = false
	end

	if grappler and grappler.grappleHook.isPulling then
		canGlide = false
	end

	if canGlide and glider.isEnabled then
		if glider.isGliding == false then
			GlideState.startGlide(LocalUserIDString)
		end
	elseif canGlide == false then
		if glider.isGliding == true then
			GlideState.endGlide(LocalUserIDString)
		end
	end
end

RunService.Heartbeat:Connect(function(dt: number)
	local character = LocalPlayer.Character

	if character == nil then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if humanoid == nil then
		return
	end

	Update(dt, character, humanoid)
end)

return nil
