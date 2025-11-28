local Modifier = require(script.Modifier)
local Promise = require(game.ReplicatedStorage.Packages.Promise)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local CharacterManager = {}
local ActiveModifiers = {}

function CharacterManager.addModifier(modifierId, modifierFunction)
	if ActiveModifiers[modifierId] then
		return
	end
	
	local modifier = Modifier.new(modifierId, modifierFunction)
	
	ActiveModifiers[modifierId] = modifier
	
	return modifier
end

function CharacterManager.getModifier(modifierId)
	return ActiveModifiers[modifierId]
end

function CharacterManager.removeModifier(modifierId)
	if ActiveModifiers[modifierId] then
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
		local assortedModifiers = {}

		for modifierId, modifier in ActiveModifiers do
			assortedModifiers[modifier._priority] = modifier
		end

		for _, modifier in assortedModifiers do
			modifier.character = character
			modifier:Update(dt)
		end
	end
end)

return CharacterManager
