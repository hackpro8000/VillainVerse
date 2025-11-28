local ReplicatedStorage = game:GetService("ReplicatedStorage")

export type PlayerToolBody = {
	DisplayName : string,
	Category : string,
	CostsRobux : boolean,
	Cost : number,
	Prefab : Tool,
	Details : {string}
}

local function toModel(input)
	local model = Instance.new("Model")
	
	input:Clone().Parent = model
	
	return model
end

function PlayerToolContext(toolName : string, bodyFunction : ({}) -> {}) : () -> PlayerToolBody
	local prefab = ReplicatedStorage.CommonResources.Prefabs.PlayerTools:FindFirstChild(toolName)
	
	assert(prefab, `Could not find tool prefab "{toolName}"!`)
	
	local body = {
		Name = toolName,
		ToolName = toolName,
		DisplayName = toolName,
		Category = "",
		CostsRobux = false,
		Cost = 1,
		Prefab = prefab,
		DisplayModel = toModel(prefab),
		RebirthRequirement = 0,
		LevelRequirement = 0,
		Details = {
			
		}
	} :: PlayerToolBody
	
	local function attribute(name)
		return prefab:GetAttribute(name)
	end
	
	local function detail(text)
		table.insert(body.Details, text)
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
	
	bodyFunction(costs, costsRobux, rebirthRequirement, levelRequirement, displayName, displayModel, category, attribute, detail)
	
	return body :: PlayerToolBody
end

return PlayerToolContext