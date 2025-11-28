local Client = game.ReplicatedStorage.Client

local Projectile = require(Client.World.Projectile)
local ToolComponent = require("../ToolComponent")

local ProjectilePooler = ToolComponent("ProjectilePooler")

function ProjectilePooler:Init(data)
	
end

function ProjectilePooler:GetFirstProjectileOnStandby()
	for _, projectileId in self.data.projectiles do
		local projectile = Projectile:GetInstance(projectileId)
		
		if projectile.standby then
			return projectile
		end
	end
end

function ProjectilePooler:LaunchProjectile(origin, force)
	local projectile = self:GetFirstProjectileOnStandby()
	
	if projectile then
		projectile:Launch(origin, force)
		
		return projectile
	end
end

function ProjectilePooler:OnDestroy()
end

return ProjectilePooler
