local Client = game.ReplicatedStorage.Client
local LocalPlayer = game.Players.LocalPlayer

local CharacterManager = require(Client.Character.CharacterManager)
local DamageHandler = require(Client.Game.DamageHandler)
local UserActionManager = require(Client.User.UserActionManager)
local UserMouse = require(Client.User.UserMouse)
local ToolComponent = require("../ToolComponent")

local PartyPooperController = ToolComponent("PartyPooperController")

function FaceCharacterCoroutine(self)
	while true do
		if self.action == 1 then
			local mousePos, mouseDirection = UserMouse.getMouseInfo()
			CharacterManager.faceLocalPlayerCharacterTowards(mousePos, true)
		end
		
		task.wait()
	end
end

function FiringCoroutine1(self)
	while true do
		repeat task.wait() until self.action == 1 and self.ammoController:CanUseAmmo() and self.toolEntity.equipped
		
		local mouseRaycastResult = UserMouse.Raycast(raycastParams)
		local mousePos, mouseDirection = UserMouse.getMouseInfo()
		local origin = CFrame.new(self.toolEntity.toolInstance.Model.Muzzle.Position, mousePos)
		local projectile = self.peeProjectilePooler:GetFirstProjectileOnStandby()

		if projectile then
			self.sendToServerAsync(self.id, "Pee"):andThen(function()
				projectile:Launch(origin, self:GetAttribute("PeeLaunchForce"))
				projectile:OnHit{LocalPlayer.Character}:andThen(function(descendant)
					local healthTracker = DamageHandler.getHealthTrackerFromDescendant(descendant)
					
					if healthTracker then
						self.sendToServerAsync(self.id, "PeeHit", healthTracker._instance)
					end
				end)
			end)
		end

		task.wait(1/self:GetAttribute("PeeRate"))
	end
end

function FiringCoroutine2(self)
	local downPressedOn = os.clock()
	while true do
		repeat task.wait() until self.ammoController:CanUseAmmo() and self.toolEntity.equipped
		local input : InputObject = UserActionManager.getAction("ToolSecondary").OnTrigger:Wait()
		
		if input.UserInputState == Enum.UserInputState.Begin then
			downPressedOn = os.clock()
			continue
		elseif input.UserInputState == Enum.UserInputState.End then
			if os.clock() - downPressedOn > 0.2 then
				continue
			end
		end

		local mouseRaycastResult = UserMouse.Raycast(raycastParams)
		local mousePos, mouseDirection = UserMouse.getMouseInfo()
		local origin = CFrame.new(self.toolEntity.toolInstance.Model.Muzzle.Position, mousePos)
		local projectile = self.poopProjectilePooler:GetFirstProjectileOnStandby()
		
		if projectile then
			self.sendToServerAsync(self.id, "Poop"):andThen(function()
				CharacterManager.faceLocalPlayerCharacterTowards(mousePos, true)
				projectile:Launch(origin, self:GetAttribute("PoopLaunchForce"))
				projectile:OnHit{LocalPlayer.Character}:andThen(function()
					local position = projectile.instance.Position
					local instances = {}

					for _, healthTracker in DamageHandler.getHealthTrackersWithinRadius(position, self:GetAttribute("PoopBlastRadius")) do
						table.insert(instances, healthTracker._instance)
					end
					
					self.sendToServerAsync(self.id, "PoopHit", position, instances)
				end)
			end)
		end

		task.wait(1/self:GetAttribute("PoopRate"))
	end
end

function PartyPooperController:Init()
	self.action = 0
end

function PartyPooperController:Start()
	self.ammoController = self:GetSibling(self:GetAttribute("AmmoControllerId"))
	self.inputController = self:GetSibling(self:GetAttribute("InputControllerId"))
	self.poopProjectilePooler = self:GetSibling(self:GetAttribute("PoopProjectilePoolerId"))
	self.peeProjectilePooler = self:GetSibling(self:GetAttribute("PeeProjectilePoolerId"))
	
	if not self.toolEntity:IsOwned() then
		return
	end
	
	self.faceCharacterCoroutine = task.spawn(FaceCharacterCoroutine, self)
	self.firingCoroutine1 = task.spawn(FiringCoroutine1, self)
	self.firingCoroutine2 = task.spawn(FiringCoroutine2, self)
end

function PartyPooperController:Equip()
	if not self.toolEntity:IsOwned() then
		return
	end
	
	self.inputController:BindPrimary(function(input : InputObject)
		if input.UserInputState == Enum.UserInputState.Begin then
			self.action = 1
		else
			if self.action == 1 then
				self.action = 0
			end
		end
	end)
	
	self.inputController:BindSecondary(function(input : InputObject)
		if input.UserInputState == Enum.UserInputState.Begin then
			self.action = 2
		else
			if self.action == 2 then
				self.action = 0
			end
		end
	end)
end

function PartyPooperController:Unequip()
	
end

function PartyPooperController:OnDestroy()
	task.cancel(self.firingCoroutine1)
	task.cancel(self.firingCoroutine2)
	task.cancel(self.faceCharacterCoroutine)
end

return PartyPooperController
