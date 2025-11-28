local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local CurrentCamera = workspace.CurrentCamera

local StandardWidth = 1920
local UIStrokeAutoScale = {}
local AllUIStrokes = {}

CollectionService:GetInstanceAddedSignal("UIStrokeAutoScale"):Connect(function(uiStroke)
	uiStroke:SetAttribute("_originalThickness", uiStroke.Thickness)
	
	table.insert(AllUIStrokes, uiStroke)
end)

CollectionService:GetInstanceRemovedSignal("UIStrokeAutoScale"):Connect(function(uiStroke)
	local index = table.find(AllUIStrokes, uiStroke)
	
	if index then
		table.remove(AllUIStrokes, index)
	end
end)

for _, uiStroke in CollectionService:GetTagged("UIStrokeAutoScale") do
	uiStroke:SetAttribute("_originalThickness", uiStroke.Thickness)
	table.insert(AllUIStrokes, uiStroke)
end

RunService.RenderStepped:Connect(function()
	for _, uiStroke in AllUIStrokes do
		local ratio = uiStroke:GetAttribute("_originalThickness") / StandardWidth
		uiStroke.Thickness = CurrentCamera.ViewportSize.X * ratio
	end
end)

return UIStrokeAutoScale
