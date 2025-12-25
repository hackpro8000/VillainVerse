-- Simple Fall Damage Configuration
-- Defines basic parameters for fall damage calculation

local FallDamageConfig = {
	-- Minimum fall height before damage is applied (in studs)
	MinimumFallHeight = 25,
	
	-- Maximum fall height for damage calculation (in studs)
	MaximumFallHeight = 400,
	
	-- Damage per stud above minimum height (Damage/How many studs)
	DamagePerStud = 10/50,
	
	-- Whether fall damage can kill players
	AllowFallDeath = true,
	
	-- Whether gliding prevents fall damage
	GlidingPreventsDamage = true,
	
	-- Feedback settings
	Feedback = {
		-- Whether to play impact sound
		PlayImpactSound = true,
		
		-- Whether to show impact particles
		ShowImpactParticles = true,
		
		-- Whether to apply camera shake
		ApplyCameraShake = true,
	},
	
	-- Debug settings
	Debug = {
		-- Whether to print fall damage debug information
		EnableDebugPrints = false,
	},
}

return FallDamageConfig