local Debris = game:GetService("Debris")

local AudioManager = {}

function AudioManager.playAtPosition(audioPrefab : Sound, position : Vector3, properties : {[string] : any})
    properties = properties or {}

    local adornee = Instance.new("Part")
    adornee.Position = position
    adornee.Transparency = 1
    adornee.CanCollide = false
    adornee.Anchored = true
    adornee.Parent = workspace

    properties.Parent = adornee

    local sound = AudioManager.play(audioPrefab, properties) 

    Debris:AddItem(adornee, sound.TimeLength)
    
    return sound
end

function AudioManager.play(audioPrefab : Sound, properties : {[string] : any})
    local sound = audioPrefab:Clone()
    
    properties = properties or {}

    for propertyName, propertyValue in properties do
        sound[propertyName] = propertyValue
    end

    sound:Play()
    Debris:AddItem(sound, sound.TimeLength)

    return sound
end

return AudioManager
