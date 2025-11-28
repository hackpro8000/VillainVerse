--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AllBackpacks = require(ReplicatedStorage.Common.Configuration.BackpackConfiguration.AllBackpacks)

export type PlayerBagBody = {
	Conf : {[string] : any},
	DisplayName : string,
	Category : string,
	CostsRobux : boolean,
	Cost : number,
	Description : string
}

local function toModel(input)
	local model = Instance.new("Model")
	
	input:Clone().Parent = model
	
	return model
end

function PlayerBagContext(bagType : string, bodyFunction : ({}) -> {}) : () -> PlayerBagBody	
	local backpackConf = AllBackpacks[bagType]
	
	assert(backpackConf, `Couldn't find backpack configuration for bag type: "{bagType}"!`)
	
	local body = {
		Conf = backpackConf,
		Name = bagType,
		BagType = bagType,
		DisplayName = bagType,
		Category = "",
		CostsRobux = false,
		Cost = 1,
		DisplayModel = toModel(ReplicatedStorage.CommonResources.Prefabs.PlaceholderModel),
		RebirthRequirement = 0,
		LevelRequirement = 0,
		Description = ""
	} :: PlayerBagBody
	
	local function description(text)
		body.Description = text
	end
	
	local function costs(amount)
		body.Cost = amount or body.Cost
	end
	
	local function category(name)
		body.Category = name or body.Category
	end
	
	local function displayName(name)
		body.DisplayName = name
	end
	
	local function displayModel(model)
		body.DisplayModel = toModel(model)
	end
	
	local function costsRobux()
		body.CostsRobux = true
	end
	
	local function rebirthRequirement(requirement)
		body.RebirthRequirement = requirement
	end
	
	local function levelRequirement(requirement)
		body.LevelRequirement = requirement
	end
	
	bodyFunction(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, description)
	
	return body :: PlayerBagBody
end

return PlayerBagContext