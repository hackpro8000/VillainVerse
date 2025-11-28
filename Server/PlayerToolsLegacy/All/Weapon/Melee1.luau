--local Server = game.ServerScriptService.Server
--local Common = game.ReplicatedStorage.Common
--local Configuration = Common.Configuration

--local DestructibleObject = require(Server.Components.DestructibleObject)
--local NPC = require(Server.Components.NPC)
--local StrengthMapping = require(Configuration.PlayerAbilityConfiguration.StrengthMapping)
--local ScareEvent = require(Server.AI.ScareEvent)
--local UserProfileManager = require(Server.User.UserProfileManager)

--local Melee1 = {}
--Melee1.Client = {}

--local function map(alpha, a, b, x, y)
--	return x + (y-x) * ((alpha-a)/b)
--end

--function Melee1:Equipped()
	
--end

--function Melee1:Unequipped()
	
--end

--function Melee1.Client:DealDamage(instance, attackPosition)
--	local npc, destructibleObject = 
--		NPC.getFromInstance(instance),
--		DestructibleObject.getFromInstance(instance)
		
--	if npc then
--		UserProfileManager.fetch(self.player):andThen(function(profile)
--			local strengthLevel = profile.Data.ability_levels.strength
--			local power = map(strengthLevel, 0, 100, StrengthMapping.MinKnockbackPower, StrengthMapping.MaxKnockbackPower)
			
--			npc:DealDamage(25)
--			npc:ApplyKnockback((npc:GetDifferenceToPoint(attackPosition)*Vector3.new(1,0,1)+Vector3.new(0,2,0)).Unit, power)
--			npc:Scare(ScareEvent.new().setCFrame(CFrame.new(attackPosition)).setDuration(math.random(10, 30)))
--		end)
--	elseif destructibleObject then
--		destructibleObject:DealDamage(25)
--	end
--end

--return Melee1

return require(script.Parent.Fists)