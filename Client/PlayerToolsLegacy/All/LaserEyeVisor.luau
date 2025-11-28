local Client = game.ReplicatedStorage.Client
local CommonResources = game.ReplicatedStorage.CommonResources
local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils
local LocalPlayer = game.Players.LocalPlayer

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local XrayHighlight = CommonResources.Prefabs.Highlights.Xray

-- CLIENT!
local AnimationManager = require(Client.Character.AnimationManager)
local CharacterManager = require(Client.Character.CharacterManager)
local Debounce = require(CommonUtils.Debounce)
local DestructibleObject = require(Client.Components.DestructibleObject)
local Iris = require(CommonUtils.Iris)
local NPC = require(Client.Components.NPC)
local ToolRegistry = require(Client.PlayerToolsLegacy.ToolRegistry)
local ToolInput = require(Client.PlayerToolsLegacy.ToolInput)
local Trove = require(CommonPackages.Trove)
local UserMouse = require(Client.User.UserMouse)

local LaserEyeVisor = {
	ToolType = "LaserEyeVisor",
}

function LaserEyeVisor:GetAttribute(...)
	return self.toolInstance:GetAttribute(...)
end

function LaserEyeVisor:_showBeams(position)
	local beamL, beamR = self.data.accessory.EyeL.Beam, 
		self.data.accessory.EyeR.Beam
		
	local attachmentL, attachmentR = self.data.accessory.EyeL.EndAttachment, 
		self.data.accessory.EyeR.EndAttachment
		
	beamL.Enabled = true
	beamR.Enabled = true
	
	attachmentL.WorldPosition = position
	attachmentR.WorldPosition = position
end

function LaserEyeVisor:_hideBeams()
	local beamL, beamR = self.data.accessory.EyeL.Beam, self.data.accessory.EyeR.Beam
	
	beamL.Enabled = false
	beamR.Enabled = false
end

function LaserEyeVisor:_update(dt)
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	
	if character and self.equipped and self.firing then
		--local raycast = UserMouse.Raycast(self.raycastParams, self:GetAttribute("Range"))
		
		--if raycast then
		--	CharacterManager.faceLocalPlayerCharacterTowards(raycast.Position, true)
		--	self:_showBeams(raycast.Position)
			
		--	local npc, destructibleObject = 
		--		NPC.fromDescendant(raycast.Instance),
		--		DestructibleObject.fromDescendant(raycast.Instance)
		--	local subject = (npc or destructibleObject)
		--	local instance = subject and subject.instance

		--	if instance then
		--		self.dealDamage(instance)
		--	end
		--else
		--	local mousePos, mouseLook = UserMouse.getMouseInfo()
			
		--	self:_showBeams()
		--end
		
		local mousePos, mouseLook = UserMouse.getMouseInfo()
		
		local lowerAngleLimit, upperAngleLimit = math.rad(self:GetAttribute("LowerAngleLimit")), 
			math.rad(self:GetAttribute("UpperAngleLimit"))

		local characterCF = character:GetPivot()
		local lookatCF = CFrame.new(characterCF.Position, mousePos)
		local lookRotation = Vector3.new(lookatCF:ToEulerAnglesYXZ())
		local rotationCF = CFrame.fromEulerAnglesYXZ(
			math.clamp(lookRotation.X, lowerAngleLimit, upperAngleLimit),
			lookRotation.Y,
			math.clamp(lookRotation.Z, lowerAngleLimit, upperAngleLimit)
		)

		local raycast = workspace:Raycast(characterCF.Position, rotationCF.LookVector * self:GetAttribute("Range"), self.raycastParams)

		if raycast then
			self:_showBeams(raycast.Position)

			local npc, destructibleObject = 
				NPC.fromDescendant(raycast.Instance),
				DestructibleObject.fromDescendant(raycast.Instance)
			local subject = (npc or destructibleObject)
			local instance = subject and subject.instance

			if instance then
				self.dealDamage(instance)
			end

			CharacterManager.faceLocalPlayerCharacterTowards(raycast.Position, true)
		else
			local position = characterCF.Position + rotationCF.LookVector * self:GetAttribute("Range")
			CharacterManager.faceLocalPlayerCharacterTowards(position, true)
			self:_showBeams(position)
		end
		
		AnimationManager.playAnimation(CommonResources.Animations.Headless)
		humanoid.AutoRotate = false
	elseif self.equipped and not self.firing then
		humanoid.AutoRotate = true
		AnimationManager.stopAnimation(CommonResources.Animations.Headless)
		self:_hideBeams()
	else
		AnimationManager.stopAnimation(CommonResources.Animations.Headless)
		self:_hideBeams()
	end
end

function LaserEyeVisor:GetRaycastParams()
	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = {LocalPlayer.Character}
	
	return raycastParams
end

function LaserEyeVisor:Construct()
	self.equipped = false
	self.raycastParams = self:GetRaycastParams()
	
	self.trove:Connect(RunService.RenderStepped, function(dt)
		self:_update(dt)
	end)
	
	self.dealDamage = Debounce(function(instance)
		self:DealDamage(instance)
	end).setDelay(1/self:GetAttribute("DamageRate"))
end

function LaserEyeVisor:Equipped()
	self.equipped = true
	self.firing = false
	
	self.tempCleanup:Add(ToolInput.bindToPrimary(function(input : InputObject)
		if input.UserInputState == Enum.UserInputState.Begin then
			self.firing = true
		elseif input.UserInputState == Enum.UserInputState.End then
			self.firing = false
		end
	end))
end

function LaserEyeVisor:Unequipped()
	self.equipped = false
	self.firing = false
end

return ToolRegistry.registerToolClass(LaserEyeVisor)