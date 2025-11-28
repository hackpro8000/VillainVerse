local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerBagContext = require("./#PlayerBagContext")

return {
	PlayerBagContext("SandwichBag", function(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, description)
		displayName("Sandwich Bag")
		displayModel(ReplicatedStorage.CommonResources.Prefabs.Bags.SandwichBag)
		description(`Criminals like putting various things in here.`)
		levelRequirement(0)

		costs(0)
		
		category("None")
	end),
	
	PlayerBagContext("PlasticBag", function(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, description)
		displayName("Plastic Bag")
		displayModel(ReplicatedStorage.CommonResources.Prefabs.Bags.PlasticBag)
		description(`A severed body part was probably just in this.`)
		levelRequirement(5)

		costs(100)

		category("None")
	end),
}