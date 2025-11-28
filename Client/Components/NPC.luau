local ReplicaComponent = require(game.ReplicatedStorage.CommonUtils.ReplicaComponent)

local CommonResources = game.ReplicatedStorage.CommonResources

local NPC = ReplicaComponent {
	Tag = script.Name,
	RequiresReplica = true
}

function NPC.fromDescendant(descendant)
	for _, self in NPC.getAll() do
		if descendant:IsDescendantOf(self.instance) then
			return self
		end
	end
end

function NPC.getFirstWithinRadius(position, radius, filterDead)
	return NPC.getAllWithinRadius(position, radius, filterDead)[1]
end

function NPC.getAllWithinRadius(position, radius, filterDead)
	local result = {}
	
	for _, self in NPC.getAll() do
		local distance = (self:GetPivot().Position - position).Magnitude
		if distance <= radius and (not filterDead or self:GetHumanoid().Health >= 0) then
			table.insert(result, self)
		end
	end
	
	return result
end

function NPC:GetPivot()
	return self.instance:GetPivot()
end

function NPC:GetHumanoid()
	return self.instance:FindFirstChildOfClass("Humanoid") or Instance.new("Humanoid")
end

function NPC:GetAttribute(name)
	return self.instance:GetAttribute(name)
end

return NPC:Init()