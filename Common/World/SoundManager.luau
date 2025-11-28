local SoundManager = {}

function SoundManager.playFromPrefab(prefab, properties)
	local sound = prefab:Clone()
	
	for i, v in properties do
		sound[i] = v
	end
	
	sound:Play()
	return sound
end

return SoundManager
