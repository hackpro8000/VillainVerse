local PlayerToolContext = require("./#PlayerToolContext")

return {
	-- For organization purposes, please keep each weapon category separated by a partitioning comment.

	-- # Melee
	PlayerToolContext("Baton", function(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, detail)
		detail(`Damage: {attribute("MaxDamage")}`)
		detail(`Swing Rate: {1//attribute("AttackCooldown")}`)
		detail(`Reach: {attribute("Range")}`)

		costs(100)
		
		category("Melee")
	end),
	
	PlayerToolContext("Knife", function(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, detail)
		detail(`Damage: {attribute("MaxDamage")}`)
		detail(`Swing Rate: {1//attribute("AttackCooldown")}`)
		detail(`Reach: {attribute("Range")}`)

		costs(400)

		category("Melee")
	end),
	
	PlayerToolContext("Cutlass", function(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, detail)
		detail(`Damage: {attribute("MaxDamage")}`)
		detail(`Swing Rate: {1//attribute("AttackCooldown")}`)
		detail(`Reach: {attribute("Range")}`)

		costs(800)

		category("Melee")
	end),
	
	
	-- # Ranged
	--PlayerToolContext("StandardPistol", function(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, detail)
	--	displayName("Standard Pistol")
		
	--	detail(`Damage: {attribute("DamageRange").Max}`)
	--	detail(`Fire Rate: {attribute("FireRate")}`)
	--	detail(`Range: {attribute("MaxRange")}`)

	--	costs(500)

	--	category("Ranged")
	--end),
	
	PlayerToolContext("CompactPistol", function(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, detail)
		displayName("Compact Pistol")

		detail(`Damage: {attribute("DamageRange").Max}`)
		detail(`Fire Rate: {attribute("FireRate")}`)
		detail(`Range: {attribute("MaxRange")}`)

		costs(800)

		category("Ranged")
	end),
	
	PlayerToolContext("CompactSMG", function(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, detail)
		displayName("Compact SMG")

		detail(`Damage: {attribute("DamageRange").Max}`)
		detail(`Fire Rate: {attribute("FireRate")}`)
		detail(`Range: {attribute("MaxRange")}`)

		costs(3000)

		category("Ranged")
	end),
	
	
	-- # Special	
	PlayerToolContext("Lightsaber", function(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, detail)
		displayName("Lightsaber")

		detail(`Disintegrate victims in one swing!`)
		detail(`From a galaxy not so far away.`)

		costsRobux()
		costs(99)

		category("Special")
	end),
	
	PlayerToolContext("TheHumbler", function(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, detail)
		displayName("The Humbler")

		detail(`Deprive rivals of their superpowers!`)
		detail(`You gotta humble ‘em sometimes.`)

		costsRobux()
		costs(299)

		category("Special")
	end),
	
	PlayerToolContext("PartyPooper", function(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, detail)
		displayName("Party Pooper")

		detail(`Shoot innocent civilians with pee and poo!`)
		detail(`Nothing says "party pooper" like this, huh?`)

		costsRobux()
		costs(399)

		category("Special")
	end),
	
	PlayerToolContext("NPCLauncher", function(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, detail)
		displayName("NPC Launcher")

		detail(`Suck people up and shoot them out!`)
		detail(`Works on everyone slim and healthy.`)

		costsRobux()
		costs(399)

		category("Special")
	end)
}