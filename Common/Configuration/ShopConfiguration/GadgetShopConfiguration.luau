local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerToolContext = require("./#PlayerToolContext")

return {
	PlayerToolContext("Grappler", function(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, detail)
		displayName("Grappler")
		detail(`Grapples and swings you across the city!`)

		rebirthRequirement(1)
		costs(10000)
		
		category("None")
	end),
	
	PlayerToolContext("XrayGoggles", function(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, detail)
		displayName("X-Ray Vision Goggles")
		detail(`Spots rival villains through solid objects!`)

		displayModel(ReplicatedStorage.CommonResources.Prefabs.Accessories.XrayGoggles)

		rebirthRequirement(2)
		costs(25000)

		category("None")
	end),
	
	PlayerToolContext("InvisibilityCloak", function(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, detail)
		displayName("Invisibility Cloak")
		detail(`Hides you from rivals and aggressors!`)

		displayModel(ReplicatedStorage.CommonResources.Prefabs.Accessories.InvisibilityCloak)

		rebirthRequirement(3)
		costs(50000)

		category("None")
	end),
	
	PlayerToolContext("TeleportationGun", function(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, detail)
		displayName("Teleportation Gun")
		detail(`Shoots out a disc that can teleport you!`)

		rebirthRequirement(4)
		costs(100000)

		category("None")
	end),
	
	PlayerToolContext("LaserEyeVisor", function(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, detail)
		displayName("Laser Eye Visor")
		detail(`Shoots out lasers of ultimate destruction!`)
		
		displayModel(ReplicatedStorage.CommonResources.Prefabs.Accessories.LaserEyeVisor)

		rebirthRequirement(5)
		costs(150000)

		category("None")
	end),
}