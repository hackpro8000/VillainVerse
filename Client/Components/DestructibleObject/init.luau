local Loader = require(game.ReplicatedStorage.Packages.Loader)
local ReplicaComponent = require(game.ReplicatedStorage.CommonUtils.ReplicaComponent)
local Trove = require(game.ReplicatedStorage.Packages.Trove)
local UserMouse = require(game.ReplicatedStorage.Client.User.UserMouse)

local DestructionRenderers = Loader.LoadChildren(script.DestructionRenderers)

local DestructibleObject = ReplicaComponent {
	Tag = script.Name,
	RequiresReplica = true,
}

function DestructibleObject.fromDescendant(descendant)
	for _, self in DestructibleObject.getAll() do
		if descendant:IsDescendantOf(self.instance) then
			return self
		end
	end
end

function DestructibleObject.fromMouseTarget()
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = DestructibleObject.getAll()
	params.FilterType = Enum.RaycastFilterType.Include
	
	local descendant = UserMouse.getMouseTarget()
	
	if descendant then
		for _, self in DestructibleObject.getAll() do
			if descendant:IsDescendantOf(self.instance) then
				return self
			end
		end
	end
end

function DestructibleObject.fromRadialIntersection(position, radius)
	local params = OverlapParams.new()
	params.FilterDescendantsInstances = {DestructibleObject.toInstances()}
	params.FilterType = Enum.RaycastFilterType.Include
	
	local result = workspace:GetPartBoundsInRadius(position, radius)
	
	if result then
		for _, part in result do
			for _, self in DestructibleObject.getAll() do
				if part:IsDescendantOf(self.instance) then
					return self
				end
			end
		end
	end
end

function DestructibleObject:GetAttribute(name)
	return self.instance:GetAttribute(name)
end

function DestructibleObject:InitRenderer()
	local rendererName = self:GetAttribute("DestructionRenderer")
	local rendererClass = rendererName and DestructionRenderers[rendererName]
	
	if rendererClass then
		local renderer = setmetatable({}, rendererClass)
		
		renderer.trove = Trove.new()
		renderer.object = self		
		self.renderer = renderer
		
		if renderer.Init then
			renderer:Init()
		end
		
		if renderer.HealthChanged then
			renderer.trove:Add(self.listenToChange({"health"}, function(newHealth, oldHealth)
				renderer:HealthChanged(newHealth, oldHealth)
			end))
		end
	end
end

function DestructibleObject.toInstances()
	local instances = {}
	
	for _, self in DestructibleObject.getAll() do
		table.insert(instances, self)
	end
	
	return instances
end

function DestructibleObject:DestroyRenderer()
	if self.renderer then
		if self.renderer.Destroy then
			self.renderer:Destroy()
		end
	end
end

function DestructibleObject:Construct()
	self:InitRenderer()
end

function DestructibleObject:PreDestruction()
	self:DestroyRenderer()
end

return DestructibleObject:Init()