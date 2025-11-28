--[[
	NPCLauncherController
	- Client
]]

local CommonUtils = game.ReplicatedStorage.CommonUtils
local CommonResources = game.ReplicatedStorage.CommonResources
local Client = game.ReplicatedStorage.Client
local LocalPlayer = game.Players.LocalPlayer

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CharacterManager = require(Client.Character.CharacterManager)
local DestructibleHelper = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructibleHelper)
local NPC = require(Client.Components.NPC)
local NPCHelper = require(ReplicatedStorage.Common.Game.NPCSystem.NPCHelper)
local PhysicsUtil = require(CommonUtils.PhysicsUtil)
local ToolComponent = require("../ToolComponent")
local UserMouse = require(Client.User.UserMouse)

local NPCLauncherController = ToolComponent("NPCLauncherController")

local function getMouseDirectionFromCharacter(character)
	local mousePosition = UserMouse.getMouseCFrame().Position
	
	return (mousePosition - character:GetPivot().Position).Unit
end

local function doMouseRaycastFromCharacter(character, filter : RaycastParams?, maxRange : number?)
	local maxRange = maxRange or 5000
	local targetPosition = UserMouse.getMouseCFrame().Position
	local transform = CFrame.new(character:GetPivot().Position, targetPosition)
	
	return workspace:Raycast(transform.Position, transform.LookVector * maxRange, filter)
end

function NPCLauncherController:Init(data)
end

function NPCLauncherController:Start()
	self.inputController = self:GetSibling(self:GetAttribute("InputControllerId"))
	self.ammoController = self:GetSibling(self:GetAttribute("AmmoControllerId"))
end

function NPCLauncherController:Equip()
	if not self.toolEntity:IsOwned() then
		return
	end
	
	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = {LocalPlayer.Character}
	
	self.inputController:BindPrimary(function(input : InputObject)
		if input.UserInputState ~= Enum.UserInputState.Begin then
			return
		end
		
		if self.ammoController.data.ammoCount < 1 then
			local raycast = doMouseRaycastFromCharacter(LocalPlayer.Character, raycastParams, 25)
			--local npc = raycast and NPC.fromDescendant(raycast.Instance)
			local destructibleID : string = raycast and NPCHelper.getFromDescendant(raycast.Instance)

			if destructibleID then
				self.sendToServerAsync(self.id, "VacuumNPC", destructibleID)
			end

			--if npc then
			--	self.sendToServerAsync(self.id, "VacuumNPC", npc.instance)
			--end
		else
			self:LaunchNPC()
		end		
	end)
	
	self:AddTemp(RunService.Heartbeat:Connect(function()
		--local npcInstance = self.data.npcInstance
		--if npcInstance then
		--	npcInstance.Humanoid.PlatformStand = true
		--end
		
		local npcInstance = self.data.destructibleID and DestructibleHelper.getInstance(self.data.destructibleID)
		
		if npcInstance then
			npcInstance.Humanoid.PlatformStand = true
		end
	end))
	
	self:AddTemp(self:_listenToChange("destructibleID", function(destructibleID)
		local npcInstance = self.data.destructibleID and DestructibleHelper.getInstance(self.data.destructibleID)
		
		if npcInstance then
			npcInstance.HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
			npcInstance.Humanoid.PlatformStand = true
			npcInstance:PivotTo(self.toolEntity.toolInstance.Handle.NPCStandbyAttachment.WorldCFrame)
			self.tempWeld = PhysicsUtil.createWeld(npcInstance.HumanoidRootPart, self.toolEntity.toolInstance.Handle, self.toolEntity.toolInstance)

			for _, descendant in npcInstance:GetDescendants() do
				if descendant:IsA("BasePart") then
					descendant.Massless = true
					if descendant.CanCollide then
						descendant:SetAttribute("OriginalCollisionState", descendant.CanCollide)
						descendant.CanCollide = false
					end

					if descendant ~= npcInstance.Head and descendant.Name ~= "Handle" and not descendant:GetAttribute("OriginalTransparency") then
						descendant:SetAttribute("OriginalTransparency", descendant.Transparency)
						descendant.Transparency = 1
					end
				end
			end
		end
	end))	
end

function NPCLauncherController:LaunchNPC()
	local npcInstance = self.data.destructibleID and DestructibleHelper.getInstance(self.data.destructibleID)
	
	if npcInstance then
		local mouseDirection = getMouseDirectionFromCharacter(LocalPlayer.Character)
		CharacterManager.faceLocalPlayerCharacterTowards(LocalPlayer.Character:GetPivot().Position + mouseDirection, true)
		
		self.sendToServerAsync(self.id, "ReleaseNPC"):andThen(function()
			if self.tempWeld then
				self.tempWeld:Destroy()
				self.tempWeld = nil
			end
			
			for _, descendant in npcInstance:GetDescendants() do
				if descendant:IsA("BasePart") then
					descendant.Massless = false
					descendant.CanCollide = descendant:GetAttribute("OriginalCollisionState") or false
					
					if descendant:GetAttribute("OriginalTransparency") then
						descendant.Transparency = descendant:GetAttribute("OriginalTransparency")
					end
					
					if descendant ~= npcInstance.Head then
						descendant.LocalTransparencyModifier = 0
					end
				end
			end
			
			npcInstance.HumanoidRootPart:ApplyImpulse(mouseDirection * self:GetAttribute("LaunchForce"))
		end)
	end
end

function NPCLauncherController:Unequip()
end

function NPCLauncherController:OnDestroy()
end

return NPCLauncherController
