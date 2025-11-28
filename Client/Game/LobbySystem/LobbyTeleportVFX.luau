local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CleanerLib = require(ReplicatedStorage.TLib.CleanerLib)

local CommonResources = ReplicatedStorage.CommonResources
local LobbyTeleportBeam = CommonResources.Prefabs.Beams.LobbyTeleportBeam

local function LobbyTeleportVFX(location : CFrame)
	local cleaner = CleanerLib.Cleaner()
	local vfxModel = LobbyTeleportBeam:Clone()
	vfxModel:PivotTo(location)
	vfxModel.Parent = workspace
	
	print(location)
	
	cleaner:Add(vfxModel)
	
	task.delay(0.5, function()
		cleaner:Clean()
		cleaner:Destroy()
		cleaner = nil
	end)	
end

return LobbyTeleportVFX
