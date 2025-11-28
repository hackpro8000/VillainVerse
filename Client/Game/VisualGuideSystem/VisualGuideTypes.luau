local ReplicatedStorage = game:GetService("ReplicatedStorage")

export type Location = CFrame | PVInstance
export type VisualGuideInstance = typeof(ReplicatedStorage.CommonResources.Prefabs.Beams.VisualGuideBeam)

export type VisualGuide = {
	Visible : boolean,
	LocationA : Location,
	LocationB : Location,
	_instance : VisualGuideInstance
}

return nil
