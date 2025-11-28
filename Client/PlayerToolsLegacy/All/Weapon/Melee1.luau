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

local Melee1 = {}

function PlayPunchAnimation(self)
	AnimationManager.playAnimation(CommonResources.Animations.PunchRight, 0, 1)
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

function Melee1:Construct()
end

function Melee1:Equipped()
	local attack = Debounce(function(input)
		Attack(self)
		PlayPunchAnimation(self)
	end).setDelay(self:GetAttribute("AttackCooldown"))

	self.tempCleanup:Add(ToolInput.bindToPrimary(function(input : InputObject)
		if input.UserInputState.Name ~= "Begin" then
			return
		end

		attack(input)
	end))
end

function Melee1:Unequipped()

end

return Melee1
