local Client = game.ReplicatedStorage.Client
local CommonResources = game.ReplicatedStorage.CommonResources
local CommonUtils = game.ReplicatedStorage.CommonUtils
local LocalPlayer = game.Players.LocalPlayer

local AnimationManager = require(Client.Character.AnimationManager)
local CharacterManager = require(Client.Character.CharacterManager)
local DestructibleObject = require(Client.Components.DestructibleObject)
local Debounce = require(CommonUtils.Debounce)
local NPC = require(Client.Components.NPC)
local ToolInput = require(Client.PlayerToolsLegacy.ToolInput)

local Fists = {}

function PlayPunchAnimation(self)
	if self.animationData.isLeftSide then
		AnimationManager.playAnimation(CommonResources.Animations.PunchLeft, 0, 1)
		AnimationManager.stopAnimation(CommonResources.Animations.PunchRight, 0)
	else
		AnimationManager.playAnimation(CommonResources.Animations.PunchRight, 0, 1)
		AnimationManager.stopAnimation(CommonResources.Animations.PunchLeft, 0)
	end
	
	self.animationData.isLeftSide = not self.animationData.isLeftSide
end

function Attack(self)
	CharacterManager.fetchCharacter(LocalPlayer):andThen(function(character)
		local cframe = character:GetPivot()
		local range = self:GetAttribute("Range")
		
		local npc, destructibleObject = 
			NPC.getFirstWithinRadius(cframe.Position, range, true),
			DestructibleObject.fromRadialIntersection(cframe.Position, range)
		local subject = (npc or destructibleObject)			
		local instance = subject and subject.instance

		if instance then
			self:CallServerMethod("DealDamage", instance, cframe.Position)
		end
	end)
end

function Fists:Construct()
	self.animationData = {
		isLeftSide = false
	}
end

function Fists:Equipped()
	local attack = Debounce(function(input)
		PlayPunchAnimation(self)
		Attack(self)
	end).setDelay(self:GetAttribute("AttackCooldown"))
	
	self.tempCleanup:Add(ToolInput.bindToPrimary(function(input : InputObject)
		if input.UserInputState.Name ~= "Begin" then
			return
		end
		
		attack(input)
	end))
end

function Fists:Unequipped()
	
end

return Fists
