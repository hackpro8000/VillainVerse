local CommonResources = game.ReplicatedStorage.CommonResources
local Server = game.ServerScriptService.Server

local DamageHandler = require(Server.Game.DamageHandler)
local ToolComponent = require("../ToolComponent")

local PartyPooperController = ToolComponent("PartyPooperController")

function PartyPooperController:Init(data)
	data.validPoopHits = 0
	data.validPeeHits = 0
end

function PartyPooperController:Start()
	self.ammoController = self:GetSibling(self:GetAttribute("AmmoControllerId"))
	self.poopProjectilePooler = self:GetSibling(self:GetAttribute("PoopProjectilePoolerId"))
	self.peeProjectilePooler = self:GetSibling(self:GetAttribute("PeeProjectilePoolerId"))
end

function PartyPooperController:Equip()
	self.poopProjectilePooler:BeginPooling(CommonResources.Prefabs.Projectiles.Poop, 10)
	self.peeProjectilePooler:BeginPooling(CommonResources.Prefabs.Projectiles.Pee, 25)
end

function PartyPooperController:Unequip()
end

function PartyPooperController.fromClient:Pee()
	if self.ammoController:CanUseAmmo() then
		self.ammoController:UseAmmo(self:GetAttribute("PeeAmmoCost"))
		self:_setValue("validPeeHits", self.data.validPeeHits + 1)
	end
end

function PartyPooperController.fromClient:Poop()
	if self.ammoController:CanUseAmmo() then
		self.ammoController:UseAmmo(self:GetAttribute("PoopAmmoCost"))
		self:_setValue("validPoopHits", self.data.validPoopHits + 1)
	end
end

function PartyPooperController.fromClient:PeeHit(instance)
	if self.data.validPeeHits > 0 then
		self:_setValue("validPoopHits", self.data.validPeeHits - 1)

		local healthTracker = DamageHandler.getHealthTracker(instance)

		if healthTracker then
			local damage = self:GetAttribute("PeeDamage")
			
			healthTracker:Damage(damage, self.toolEntity.player)
		end
	end
end

function PartyPooperController.fromClient:PoopHit(position, instances)
	if self.data.validPoopHits > 0 then
		self:_setValue("validPoopHits", self.data.validPoopHits - 1)
		
		for i, instance in instances do
			local healthTracker = DamageHandler.getHealthTracker(instance)
			
			if healthTracker then
				local distance = (position - instance:GetPivot().Position).Magnitude
				local damage = (1-distance/self:GetAttribute("PoopBlastRadius")) * self:GetAttribute("PoopMaxDamage")
				
				healthTracker:Damage(damage, self.toolEntity.player)
			end
		end
	end
end

function PartyPooperController:OnDestroy()
	--task.cancel(self.firingCoroutine)
end

return PartyPooperController
