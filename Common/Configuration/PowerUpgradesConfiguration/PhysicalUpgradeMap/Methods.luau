local Methods = {}
Methods.__index = Methods

function Methods.ComputeMoneyRequired(PhysicalUpgradeMap, statName : string, currentLevel : number, rebirths : number)
	local upgradeMapping : {[string] : number} = PhysicalUpgradeMap[statName]
	
	return math.max(1, rebirths * upgradeMapping.multPerRebirth) * (currentLevel >= 2 and currentLevel < 1000
		and math.round(upgradeMapping.height / (1 + math.exp(1) ^ (-upgradeMapping.steepness * (currentLevel - upgradeMapping.midpointX))) + 100)
		or currentLevel < 2 and upgradeMapping.minRequirement
		or math.huge)
end

return Methods
