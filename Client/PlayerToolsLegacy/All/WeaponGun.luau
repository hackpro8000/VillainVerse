--?module-ancestors {game.ReplicatedStorage}
-- CLIENT!
local Client = game.ReplicatedStorage.Client
local CommonUtils = game.ReplicatedStorage.CommonUtils
local CommonPackages = game.ReplicatedStorage.Packages
local LocalPlayer = game.Players.LocalPlayer

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local WeaponEvents = require(Client.Events.WeaponEvents)
local UserMouse = require(Client.User.UserMouse)
local UserActionManager = require(Client.User.UserActionManager)
local ToolRegistry = require("../ToolRegistry")
local ToolInput = require("../ToolInput")
local NPC = require(Client.Components.NPC)
local Loader = require(CommonPackages.Loader)
local HUD = require(Client.PlayerUI.Viewers.HUD)
local DestructibleHelper = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructibleHelper)
local DestructibleObject = require(Client.Components.DestructibleObject)
local Debounce = require(CommonUtils.Debounce)
local DamageHandler = require(Client.Game.DamageHandler)
local CharacterManager = require(Client.Character.CharacterManager)
local StreamingLib = require(ReplicatedStorage.TLib.StreamingLib)

local WeaponGun = {
	ToolType = "WeaponGun"
}

local ReloadAction = UserActionManager.createAction {
	Name = "WeaponGunReload",
	Triggers = {
		Enum.KeyCode.R
	},
	
}

local function getSubject(instance)
	local npc, destructibleObject, playerCharacter = 
		NPC.fromDescendant(instance),
		DestructibleObject.fromDescendant(instance),
		(function(otherCharacter) 
			if otherCharacter then
				return {instance=otherCharacter}
			end
		end)(CharacterManager.fromDescendant(instance))
		
	return npc or destructibleObject or playerCharacter
end

function WeaponGun:GetAttribute(...)
	return self.toolInstance:GetAttribute(...)
end

function WeaponGun:GetRaycastParams(extraExclusion)
	local character = LocalPlayer.Character
	local characterCFrame = character:GetPivot()
	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = {character, table.unpack(extraExclusion or {})}
	
	return raycastParams
end

function WeaponGun:GenerateInaccuracy()
	local inaccuracy = self:GetAttribute("Inaccuracy")
	
	if self.aiming then
		return Vector3.zero
	end
	
	return Vector3.new(math.random(),math.random(),math.random()) * inaccuracy
end

function WeaponGun:GetMousePosition()
	local character = LocalPlayer.Character
	local characterCFrame = character:GetPivot()
	local raycastParams = self:GetRaycastParams()
	local mouseRaycastResult = UserMouse.Raycast(raycastParams)
	local mousePos, mouseDirection = UserMouse.getMouseInfo()
	
	return mouseRaycastResult and mouseRaycastResult.Position
		or mousePos
end

function WeaponGun:Shoot()
	local spreadRadius = self:GetAttribute("SpreadRadius")
	local character = LocalPlayer.Character
	local characterCFrame = character:GetPivot()
	local raycastParams = self:GetRaycastParams()
	local inaccuracy = self:GenerateInaccuracy()
	local mousePosition = self:GetMousePosition()
	local direction = (mousePosition+inaccuracy) - (characterCFrame.Position)
	local results = {}

	self:FaceMousePosition()
	
	if spreadRadius <= 0 then
		table.insert(results, workspace:Raycast(characterCFrame.Position, direction.Unit * self:GetAttribute("MaxRange"), raycastParams))
	elseif spreadRadius > 0 then
		local excludedTargets = {}
		
		for iter = 1, 10 do
			local params = self:GetRaycastParams(excludedTargets)
			local result = workspace:Spherecast(characterCFrame.Position, spreadRadius, direction, params)
			
			if result then
				local destructibleID, destructible = DestructibleHelper.getFromDescendant(result.Instance)
				--local healthTracker = DamageHandler.getHealthTrackerFromDescendant(result.Instance)
				--local subject = getSubject(result.Instance)
				local instance = destructible and StreamingLib.getInstance(destructible.InstanceStreamableID)

				if instance then
					table.insert(excludedTargets, instance)
					table.insert(results, result)
				end
			end
		end
	end
	
	local hitParams = {}
	for _, result in results do
		local destructibleID, destructible = DestructibleHelper.getFromDescendant(result.Instance)
		--local healthTracker = DamageHandler.getHealthTrackerFromDescendant(result.Instance)
		--local subject = getSubject(result.Instance)
		local instance = destructible and StreamingLib.getInstance(destructible.InstanceStreamableID)
		
		table.insert(hitParams, {
			instance = instance,
			origin = characterCFrame.Position,
			position = result.Position,
		})
	end

	self:HandleShot(hitParams)
end

function WeaponGun:Construct()
	self.shoot = Debounce(function()
		if self.data.isReloading then
			return
		end

		if self.data.currentAmmo <= 0 then
			return
		end
		
		self:Shoot()
	end).setDelay(1/self:GetAttribute("FireRate"))
end

function WeaponGun:FaceMousePosition()
	CharacterManager.fetchCharacter(LocalPlayer):andThen(function(character)
		local humanoid : Humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			if humanoid.SeatPart then
				return
			end
			
			local mousePosition = self:GetMousePosition()

			CharacterManager.faceLocalPlayerCharacterTowards(mousePosition, true)
		end
	end)
end

function WeaponGun:Equipped()
	--HUD:ShowAmmoCounter(self.data.currentAmmo, self.data.limitedAmmo)
	WeaponEvents.AmmoUpdated:FireDeferred({
		AmmoCurrent = self.data.currentAmmo, 
		AmmoMax = self.data.limitedAmmo,
		ToolInstance = self.toolInstance,
	})
	
	WeaponEvents.RangedWeaponEquipped:FireDeferred({
		ToolInstance = self.toolInstance,
	})
	
	self.tempCleanup:Add(ToolInput.bindToPrimary(function(input : InputObject)
		if input.UserInputState == Enum.UserInputState.Begin then
			if self:GetAttribute("Mode") == "Semi" then
				self.shoot()
			end			
			self.firing = true
		elseif input.UserInputState == Enum.UserInputState.End then
			self.firing = false
		end
	end))
	
	self.tempCleanup:Add(ToolInput.bindToSecondary(function(input : InputObject)
		if input.UserInputState == Enum.UserInputState.Begin then
			self.aiming = true
		elseif input.UserInputState == Enum.UserInputState.End then
			self.aiming = false
		end
	end))

	self.tempCleanup:Add(UserActionManager.bindTo("MobileAimShoot", function(input : InputObject)
		if input.UserInputState == Enum.UserInputState.Begin then
			self.aiming = true

			if self:GetAttribute("Mode") == "Semi" then
				self.shoot()
			end

			self.firing = true
		elseif input.UserInputState == Enum.UserInputState.End then
			self.aiming = false
			self.firing = false
		end
	end))
	
	self.tempCleanup:Add(UserActionManager.bindTo("WeaponGunReload", function(input : InputObject)
		if input.UserInputState == Enum.UserInputState.Begin then
			self:Reload()
		end
	end))
	
	self.tempCleanup:Add(self.replica:ListenToChange("currentAmmo", function(currentAmmo)
		--HUD:ShowAmmoCounter(currentAmmo, self.data.limitedAmmo)
		WeaponEvents.AmmoUpdated:FireDeferred({
			AmmoCurrent = self.data.currentAmmo, 
			AmmoMax = self.data.limitedAmmo,
			ToolInstance = self.toolInstance,
		})
	end))
	
	self.tempCleanup:Add(self.replica:ListenToChange("isReloading", function(isReloading)
		if isReloading then
			--HUD:ShowAmmoCounter("...", self.data.limitedAmmo)
			WeaponEvents.ReloadStarted:FireDeferred({
				ToolInstance = self.toolInstance
			})
		else
			--HUD:ShowAmmoCounter(self.data.currentAmmo, self.data.limitedAmmo)
			WeaponEvents.ReloadEnded:FireDeferred({
				ToolInstance = self.toolInstance
			})
			
			WeaponEvents.AmmoUpdated:FireDeferred({
				AmmoCurrent = self.data.currentAmmo, 
				AmmoMax = self.data.limitedAmmo,
				ToolInstance = self.toolInstance
			})
		end
	end))
	
	self.tempCleanup:Connect(RunService.Heartbeat, function()
		self:_update()
	end)
	
	self.tempCleanup:Connect(RunService.RenderStepped, function()
		if self.aiming then
			self:FaceMousePosition()
		end
	end)
	
	-- Define the character modifier function (CineLib-style)
	local function weaponGunWeightModifier(characterChanges, character, dt)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		
		if humanoid then
			local weightFac = (1-self:GetAttribute("Weight"))
			
			-- Apply humanoid properties to the changes table
			if not characterChanges.HumanoidProperties then
				characterChanges.HumanoidProperties = {}
			end
			
			-- Multiply existing properties by weight factor (if they exist)
			if characterChanges.HumanoidProperties.WalkSpeed then
				characterChanges.HumanoidProperties.WalkSpeed *= weightFac
			end
			if characterChanges.HumanoidProperties.JumpHeight then
				characterChanges.HumanoidProperties.JumpHeight *= weightFac
			end
			
			characterChanges.HumanoidProperties.AutoRotate = not self.aiming
		end
	end
	
	-- Add the modifier using CineLib-style format "modifierID@priority"
	CharacterManager.addModifier("WeaponGunWeight@3", weaponGunWeightModifier)
end

function WeaponGun:_update()	
	if self:GetAttribute("Mode") == "Auto" then
		if self.firing then
			self.shoot()
		end
	end
end

function WeaponGun:Unequipped()
	--HUD:HideAmmoCounter()
	WeaponEvents.RangedWeaponUnequipped:FireDeferred({
		ToolInstance = self.toolInstance,
	})
	CharacterManager.removeModifier("WeaponGunWeight")
end

return ToolRegistry.registerToolClass(WeaponGun)