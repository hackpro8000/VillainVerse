local ReplicaComponent = require(game.ReplicatedStorage.CommonUtils.ReplicaComponent)
local Signal = require(game.ReplicatedStorage.Packages.Signal)
local VehicleComponentLoader = require(script.VehicleComponentLoader)

local Vehicle = ReplicaComponent {
	Tag = script.Name,
	Ancestry = {
		workspace
	}
}

Vehicle:CreateEvent "vehicleComponentClientEvent"

function Vehicle:GetAttribute(name)
	return self.instance.Main:GetAttribute(name)
end

function Vehicle:WeldToRoot(part)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = self:GetRoot()
	weld.Part1 = part
	weld.Parent = part
end

function Vehicle:WeldModelToRoot(model)
	local root = self:GetRoot()

	for i, v in model:GetDescendants() do
		if v:IsA("BasePart") then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = root
			weld.Part1 = v
			weld.Parent = v
		end
	end

	return model
end

function Vehicle:PivotTo(...)
	self.instance:PivotTo(...)
end

function Vehicle:GetPivot()
	return self.instance:GetPivot()
end

function Vehicle:GetRoot()
	return self.instance.Root
end

function Vehicle:MakeMassless()
	for _, descendant in self.instance:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Massless = true
		end
	end
end

function Vehicle:SetAnchored(state)
	for _, descendant in self.instance:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = state
		end
	end
end

function Vehicle:MakeCenterOfGravityPart()
	local originCFrame = self.instance:GetPivot()
	local extentsSize = self.instance:GetExtentsSize()
	local volume = extentsSize.X * extentsSize.Y * extentsSize.Z
	local density = self:GetAttribute("Mass") / volume

	local part = Instance.new("Part")
	part.Name = "MassivePart"
	part.CFrame = originCFrame * CFrame.new(self:GetAttribute("CenterOfGravity"))
	part.Size = extentsSize
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.CustomPhysicalProperties = PhysicalProperties.new(density, 0, 0)
	part.Parent = self.instance
	
	local attachment = self:CreateRootAttachment("COGForceAttachment", CFrame.new(self:GetAttribute("CenterOfGravity")))
	local cogForce = Instance.new("VectorForce", attachment)
	cogForce.RelativeTo = Enum.ActuatorRelativeTo.World
	cogForce.Attachment0 = attachment
	cogForce.Force = Vector3.zero
	local cogTorque = Instance.new("Torque", attachment)
	cogTorque.RelativeTo = Enum.ActuatorRelativeTo.Attachment0
	cogTorque.Attachment0 = attachment
	cogTorque.Torque = Vector3.zero

	self:WeldToRoot(part)
	self.centerOfGravityPart = part
	self.cogForce = cogForce
	self.cogTorque = cogTorque
end

function Vehicle:CreateRootAttachment(name, offsetCFrame)
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.CFrame = offsetCFrame
	attachment.Parent = self:GetRoot()

	return attachment
end

function Vehicle:GetOtherVehicles()
	local result = Vehicle.getAll()
	
	for instance, vehicle in result do
		if vehicle == self then
			result[instance] = nil
		end
	end
	
	return result
end

function Vehicle:GetOtherVehicleInstances()
	local result = {}

	for instance, vehicle in Vehicle.getAll() do
		if vehicle ~= self then
			table.insert(result, instance)
		end
	end

	return result
end

function Vehicle:TellAllComponents(method, ...)
	for _, vehicleComponentObject in self.vehicleComponentObjects do
		vehicleComponentObject[method](vehicleComponentObject,...)
	end
end

function Vehicle:GetComponents()
	return self.vehicleComponentObjects
end

function Vehicle:GetComponentsOfType(componentType)
	local components = {}

	for componentId, component in self.vehicleComponentObjects do
		if component.componentType == componentType then
			table.insert(components, component)
		end
	end

	return components
end

function Vehicle:FindFirstComponentOfType(componentType)
	for _, vehicleComponentObject in self.vehicleComponentObjects do
		if vehicleComponentObject.componentType == componentType then
			return vehicleComponentObject
		end
	end
end

function Vehicle:FindFirstComponent(componentId)
	return self.vehicleComponentObjects[componentId]
end

function Vehicle:CreateData(data)
	self.vehicleComponentObjects = {}
	data.vehicleComponentData = {}
	--data.networkOwner = game.Players:WaitForChild("mineblue5")
	
	for _, vehicleComponentInstance in self.instance.VehicleComponents:GetChildren() do
		local attr = vehicleComponentInstance:GetAttributes()
		local vehicleComponentId = vehicleComponentInstance.Name
		local vehicleComponentType = attr.ComponentType
		local vehicleComponentClass = VehicleComponentLoader.get()[vehicleComponentType]

		if vehicleComponentClass then
			local vehicleComponentObject = vehicleComponentClass:_newObject(self, vehicleComponentInstance)
			local newData = vehicleComponentObject:CreateData({})

			self.vehicleComponentObjects[vehicleComponentId] = vehicleComponentObject
			data.vehicleComponentData[vehicleComponentId] = newData
		end
	end
end

function Vehicle:Construct()
	self:TellAllComponents("_construct")
end

function Vehicle:Start()
	self:MakeMassless()
	self:MakeCenterOfGravityPart()
	self:SetAnchored(false)
	self:TellAllComponents("_start")
end

function Vehicle:PreDestruction()
	self:TellAllComponents("PreDestruction")
end

function Vehicle:PostDestruction()
	self:TellAllComponents("PostDestruction")
end

function Vehicle:OverrideGravityForce(dt)
	local mass = self:GetAttribute("Mass")
	local localGravity = self:GetAttribute("LocalGravity")
	local diffGravity = workspace.Gravity - localGravity

	self.cogForce.Force = Vector3.yAxis * diffGravity * mass
end

function Vehicle:OverrideNetworkOwner()
	self:GetRoot():SetNetworkOwner(self.data.networkOwner)
end

function Vehicle:HeartbeatUpdate(dt)
	if not self.instance:IsDescendantOf(game) then
		return
	end
	
	self:TellAllComponents("HeartbeatUpdate", math.clamp(dt,0,1/60))

	self:OverrideNetworkOwner()

	if self.data.networkOwner == nil then
		self:OverrideGravityForce(dt)
		self:TellAllComponents("HeartbeatUpdateOwned", math.clamp(dt,0,1/60))
	end
end

function Vehicle.fromPrefab(prefab)
	assert(prefab, "Vehicle.fromPrefab requires a prefab!")
	
	local instance = prefab:Clone()
	instance.Parent = workspace
	
	return Vehicle.constructComponent(instance)
end

return Vehicle:Init()