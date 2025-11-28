--?module-ancestors {game.ServerScriptService.Server, game.ReplicatedStorage.Common, game.ReplicatedStorage.Packages}

local ServerScriptService = game:GetService("ServerScriptService")

local ReplicaComponent = require(game.ReplicatedStorage.CommonUtils.ReplicaComponent)
local DamageHandler = require(ServerScriptService.Server.Game.DamageHandler)
local PlayerProfile = require(ServerScriptService.Server.PlayerProfileSystem.PlayerProfile)

local DestructibleObject = ReplicaComponent {
	Tag = script.Name
}

DestructibleObject:CreateEvent "DamageTaken"
DestructibleObject:CreateEvent "Died"

function DestructibleObject:GetAttribute(name)
	return self.instance:GetAttribute(name)
end

function DestructibleObject:CreateData(data)
	data.health = data.health or self:GetAttribute("MaxHealth") or 100
	data.maxHealth = data.health or self:GetAttribute("MaxHealth") or 100
end

function DestructibleObject:Construct()
	self.healthTracker = DamageHandler.addHealthTracker(self.instance, self:GetAttribute("MaxHealth"))
	
	self.healthTracker.WhenDamaged = function(_, damage, player, meta)
		self:TakeDamage(damage, player, meta)
		
		PlayerProfile:Dispatch(
			"FillBackpack", 
			tostring(player.UserId), 
			(damage/self:GetAttribute("MaxHealth")) * self:GetAttribute("Reward")
		)
	end
end

function DestructibleObject:TakeDamage(damage,...)
	print(`Took {damage} damage!`)
	self.setValue({"health"}, self.data.health - damage)
	print(self.data.health)
	self.clientEvents.DamageTaken:Fire(damage,...)
end

-- just an alias dw abt it
function DestructibleObject:DealDamage(damage)
	self:TakeDamage(damage)
end

function DestructibleObject:PostDestruction()
	
end

return DestructibleObject:Init()