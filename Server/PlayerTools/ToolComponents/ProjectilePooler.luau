local Server = game.ServerScriptService.Server

local Projectile = require(Server.World.Projectile)
local ToolComponent = require("../ToolComponent")

local ProjectilePooler = ToolComponent("ProjectilePooler")

function ProjectilePooler:Init(data)
	data.projectiles = {}
end

function ProjectilePooler:BeginPooling(prefab, count)
	for i = 1, count do
		local instance = prefab:Clone()
		local newProjectile = Projectile.new({ 
			networkOwner = self.toolEntity.player,
			instance = instance,
			standby = true,
		})
		
		self:_arrayInsert("projectiles", newProjectile.data.ReplicaClassID)
	end
end

function ProjectilePooler:ClearPool()
	for _, projectileId in self.data.projectiles do
		local projectile = Projectile:GetInstance(projectileId)
		
		if projectile then
			projectile:Destroy()
		end
	end
end

function ProjectilePooler:OnDestroy()
	self:ClearPool()
end

return ProjectilePooler
