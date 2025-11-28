local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CommonResources = ReplicatedStorage.CommonResources
local TLib = ReplicatedStorage.TLib

local UILib = require(TLib.UILib)

local function addCommas(number)
	local result = tostring(number)
		:reverse()
		:gsub("(%d%d%d)", "%1,")
		:reverse()
		:gsub("^,", "")

	return result
end

local function CreateHealthBarViewer(adornee : PVInstance, health : number, fillCoeff : number)
	local viewer = UILib.Viewer()
	viewer:Hydrate(CommonResources.UIPrefabs.BillboardUIs.HealthBar:Clone())
	viewer:AutoParent()
	
	viewer.Tree.Adornee = adornee
	viewer:FromRef("Fill").Size = UDim2.fromScale(math.clamp(fillCoeff, 0, 1), 1)
	viewer:SetLabel("Health", `{addCommas(health)} HP`)
	
	return viewer
end

return CreateHealthBarViewer
