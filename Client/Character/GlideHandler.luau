-- local Client = game.ReplicatedStorage.Client
-- local Common = game.ReplicatedStorage.Common

-- local AnimationManager = require(Client.Character.AnimationManager)
-- local CharacterManager = require(Client.Character.CharacterManager)
-- local CarryableObject = require(Client.Components.CarryableObject)
-- local GlideState = require(Common.Game.GlideSystem.GlideState)
-- local Grappler = require(Client.PlayerToolsLegacy.All.Grappler)
-- local PlayerProfileHelper = require(Common.PlayerProfileSystem.PlayerProfileHelper)
-- local Trove = require(game.ReplicatedStorage.Packages.Trove)

-- local Players = game:GetService("Players")
-- local RunService = game:GetService("RunService")

-- local LocalPlayer = Players.LocalPlayer
-- local CommonResources = game.ReplicatedStorage.CommonResources

-- local ActiveGlideHandler;
-- local GlideHandler = {}
-- GlideHandler.__index = GlideHandler

-- local function map(alpha, a, b, x, y)
-- 	return x + (y-x) * ((alpha-a)/b)
-- end

-- local function floorRaycastParams(character)
-- 	local raycastParams = RaycastParams.new()
	
-- 	raycastParams.FilterDescendantsInstances = {character}
	
-- 	return raycastParams
-- end

-- function GlideHandler.new(character)
-- 	local self = setmetatable({}, GlideHandler)
	
-- 	self.ableToGlide = false
-- 	self.fallSpeed = 0
-- 	self.character = character
-- 	self.humanoid = character:WaitForChild("Humanoid")
-- 	self.floorRaycastParams = floorRaycastParams(character)
	
-- 	self.__enabled = true
-- 	self.__cleanup = Trove.new()	
-- 	self.__cleanup:AttachToInstance(character)
-- 	self:__setupMovers()
-- 	self:__setupHeartbeat()
-- 	self:__listenToProfile()
	
-- 	return self
-- end

-- function GlideHandler:HeartbeatUpdate(dt)
-- 	if not self.__enabled then
-- 		return
-- 	end
	
-- 	local doAnimation = false
-- 	local canGlide = false
-- 	local grappler = Grappler.getActive()
-- 	local carryableObject = CarryableObject.getActive()
	
-- 	if self.humanoid:GetState() == Enum.HumanoidStateType.Freefall and self.ableToGlide then
-- 		--local characterCF = self.character:GetPivot()
-- 		--local floorRaycast = workspace:Raycast(characterCF.Position, -Vector3.yAxis*100, self.floorRaycastParams)
-- 		--local distanceFromFloor = floorRaycast and floorRaycast.Distance or 100
		
-- 		--if distanceFromFloor >= 30 and self.humanoid.RootPart.AssemblyLinearVelocity.Y < 0 then
-- 		--	doAnimation = true
-- 		--	canGlide = true
-- 		--end
-- 		if self.humanoid.RootPart.AssemblyLinearVelocity.Y < 0 then
-- 			doAnimation = true
-- 			canGlide = true
-- 		end
-- 	end
	
-- 	if grappler then
-- 		if (grappler.grappleHook.isPulling) then
-- 			canGlide = false
-- 			doAnimation = false
-- 		end
-- 	end
	
-- 	if carryableObject and carryableObject.carrying then
-- 		canGlide = false
-- 		doAnimation = false
-- 	end
	
-- 	if canGlide then
-- 		self.bodyVelocity.Velocity = Vector3.new(0,-self.fallSpeed,0)
-- 		self.bodyVelocity.MaxForce = Vector3.new(0,math.huge,0)
-- 	else
-- 		self.bodyVelocity.MaxForce = Vector3.zero
-- 	end
	
-- 	if doAnimation then
-- 		AnimationManager.loadAnimation(CommonResources.Animations.GlideLoop):andThen(function(track)
-- 			if not track.IsPlaying then
-- 				track:Play()
-- 			end
-- 		end)
-- 	else
-- 		AnimationManager.loadAnimation(CommonResources.Animations.GlideLoop):andThen(function(track)
-- 			if track.IsPlaying then
-- 				track:Stop()
-- 			end
-- 		end)
-- 	end
-- end

-- function GlideHandler:__listenToProfile()
-- 	UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
-- 		local function update()
-- 			local glideLevel = profile.Data.ability_levels.glide
			
-- 			self.ableToGlide = glideLevel >= GlideMapping.MinLevel
-- 			self.fallSpeed = map(
-- 				glideLevel,
-- 				0,
-- 				100,
-- 				GlideMapping.MinFallSpeed,
-- 				GlideMapping.MaxFallSpeed
-- 			)
-- 		end
		
-- 		update()
-- 		profile:ListenToRaw(update)
-- 	end)
-- end

-- function GlideHandler:__setupMovers()
-- 	local bodyVelocity = Instance.new("BodyVelocity")
-- 	bodyVelocity.MaxForce = Vector3.zero
-- 	bodyVelocity.Velocity = Vector3.zero
-- 	bodyVelocity.Parent = self.character:WaitForChild("HumanoidRootPart")
	
-- 	self.bodyVelocity = bodyVelocity
-- end

-- function GlideHandler:__setupHeartbeat()
-- 	self.__cleanup:Connect(RunService.Heartbeat, function(dt)
-- 		self:HeartbeatUpdate(dt)
-- 	end)
-- end

-- function GlideHandler:Enable()
-- 	self.__enabled = true
-- end

-- function GlideHandler:Disable()
-- 	self.__enabled = false
-- end

-- function GlideHandler:Destroy()
-- 	self.__cleanup:Destroy()
-- end

-- function GlideHandler:AddToCleanup(...)
-- 	self.__cleanup:Add(...)
-- end

-- function GlideHandler.fetchLocal()
-- 	if ActiveGlideHandler ~= nil then
-- 		return Promise.resolve(ActiveGlideHandler)
-- 	else
-- 		return Promise.new(function(resolve)
-- 			while not ActiveGlideHandler do
-- 				task.wait()
-- 			end
			
-- 			resolve(ActiveGlideHandler)
-- 		end)
-- 	end
-- end

-- CharacterManager.observeCharacterAdded(LocalPlayer, function(character)
-- 	ActiveGlideHandler = GlideHandler.new(character)
-- 	ActiveGlideHandler:AddToCleanup(function()
-- 		ActiveGlideHandler = nil
-- 	end)
-- end)

-- return GlideHandler

return nil
