local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VisualGuideDataContainer = require(ReplicatedStorage.Client.Game.VisualGuideSystem.VisualGuideDataContainer)
local VisualGuideTypes = require(ReplicatedStorage.Client.Game.VisualGuideSystem.VisualGuideTypes)

local function OnHeartbeat(dt)
	for visualGuideID : string, visualGuide : VisualGuideTypes.VisualGuide in VisualGuideDataContainer.Data.VisualGuides do
		local locationA : VisualGuideTypes.Location = visualGuide.LocationA
		local locationB : VisualGuideTypes.Location = visualGuide.LocationB
		local instance : VisualGuideTypes.VisualGuideInstance = visualGuide._instance
		
		if locationA and locationB then
			local cframeA = (typeof(locationA) == "Instance" and locationA:IsA("PVInstance")) and locationA:GetPivot() or locationA
			local cframeB = (typeof(locationB) == "Instance" and locationB:IsA("PVInstance")) and locationB:GetPivot() or locationB
			
			instance.PA.CFrame = cframeA
			instance.PB.CFrame = cframeB
		end
		
		if instance.Parent ~= workspace then
			instance.Parent = workspace
		end

		instance.Beam.Enabled = visualGuide.Visible
	end
end

RunService.Heartbeat:Connect(OnHeartbeat)

return nil
