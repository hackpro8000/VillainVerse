local CharacterTypes = require(script.CharacterTypes)
local Promise = require(game.ReplicatedStorage.Packages.Promise)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local CharacterManager = {}
local ActiveModifiers = {}

function CharacterManager.addModifier(modifierInfo, modifierFunction)
	-- Parse modifierInfo in format "modifierID@priority"
	local parts = modifierInfo:split("@")
	local modifierId = parts[1]
	local priority = tonumber(parts[2]) or 0
	
	if ActiveModifiers[modifierId] then
		return
	end
	
	ActiveModifiers[modifierId] = {
		ID = modifierId,
		Priority = priority,
		Modifier = modifierFunction,
		Cleanup = nil
	}
	
	return ActiveModifiers[modifierId]
end

function CharacterManager.getModifier(modifierId)
	return ActiveModifiers[modifierId]
end

function CharacterManager.removeModifier(modifierId)
	if ActiveModifiers[modifierId] then
		local modifier = ActiveModifiers[modifierId]
		if modifier.Cleanup then
			modifier.Cleanup:Clean()
			modifier.Cleanup:Destroy()
		end
		ActiveModifiers[modifierId] = nil
	end
end

function CharacterManager.getModifierCleanupTask(modifierId)
	return function()
		CharacterManager.removeModifier(modifierId)
	end
end

function CharacterManager.faceLocalPlayerCharacterTowards(position, horizontalOnly)	
	local character = LocalPlayer.Character
	
	if character then
		local oldCFrame = character:GetPivot()
		local position = position

		if horizontalOnly then
			position = Vector3.new(position.X, oldCFrame.Y, position.Z)
		end

		local newCFrame = CFrame.new(oldCFrame.Position, position)

		character:PivotTo(newCFrame)
	end
end

function CharacterManager.observeCharacterAdded(player, listener)
	listener(player.Character or player.CharacterAdded:Wait())
	
	return player.CharacterAdded:Connect(listener)
end

do
	local transparencyMemory = {}
	
	function CharacterManager.hideCharacter(player)
		CharacterManager.fetchCharacter(player):andThen(function(character)
			for _, descendant : BasePart in character:GetDescendants() do
				if descendant:IsA("BasePart") then
					transparencyMemory[descendant] = descendant.Transparency
					descendant.Transparency = 1
					
					descendant.AncestryChanged:Connect(function(newParent)
						if newParent == nil then
							transparencyMemory[descendant] = nil
						end
					end)
				end
			end
		end)
	end
	
	function CharacterManager.showCharacter(player)
		CharacterManager.fetchCharacter(player):andThen(function(character)
			for _, descendant in character:GetDescendants() do
				if descendant:IsA("BasePart") then
					descendant.Transparency = transparencyMemory[descendant] or descendant.Transparency
				end
			end
		end)
	end
end

function CharacterManager.observeCharacterRemoving(player, listener)
	return player.CharacterRemoving:Connect(listener)
end

function CharacterManager.fetchCharacter(player)
	if player.Character then
		return Promise.resolve(player.Character)
	end
end

function CharacterManager.fromDescendant(descendant)
	for _, player in Players:GetPlayers() do
		if player.Character and descendant:IsDescendantOf(player.Character) then
			return player.Character, player
		end
	end
end

RunService.Heartbeat:Connect(function(dt)
    local character = LocalPlayer.Character
    
    if character then
        -- Create a fresh character changes table for this frame
        local characterChanges: CharacterTypes.CharacterChanges = {
            CFrame = nil,
            HumanoidProperties = {}
        }
        
        -- Group modifiers by priority
        local assortedModifiers = {}
        for modifierId, modifier in ActiveModifiers do
            if not assortedModifiers[modifier.Priority] then
                assortedModifiers[modifier.Priority] = {}
            end
            table.insert(assortedModifiers[modifier.Priority], modifier)
        end
        
        -- Execute modifiers in priority order
        for _, modifiers in assortedModifiers do
            for _, modifier in ipairs(modifiers) do
                modifier.Modifier(characterChanges, character, dt)
            end
        end
        
        -- Apply the collected changes to the actual character
        applyCharacterChanges(character, characterChanges)
    end
end)

function applyCharacterChanges(character: Model, changes: CharacterTypes.CharacterChanges)
    -- Apply CFrame changes
    if changes.CFrame then
        character:PivotTo(changes.CFrame)
    end
    
    -- Apply humanoid property changes
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid and changes.HumanoidProperties then
        for property, value in changes.HumanoidProperties do
            humanoid[property] = value
        end
    end
end

return CharacterManager
