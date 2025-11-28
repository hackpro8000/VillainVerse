local ReplicaComponent = require(game.ReplicatedStorage.CommonUtils.ReplicaComponent)
local Signal = require(game.ReplicatedStorage.Packages.Signal)
local VehicleComponentLoader = require(script.VehicleComponentLoader)

local TweenService = game:GetService("TweenService")

local Vehicle = ReplicaComponent {
	Tag = script.Name,
	RequiresReplica = true
}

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

function Vehicle:GetRoot()
	return self.instance:WaitForChild("Root")
end

function Vehicle:GetPivot()
	return self.instance:GetPivot()
end

function Vehicle:PivotTo(...)
	self.instance:PivotTo(...)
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
	self.centerOfGravityPart = self.instance:WaitForChild("MassivePart")
	self.cogForce = self:GetRoot():WaitForChild("COGForceAttachment"):WaitForChild("VectorForce")
	self.cogTorque = self:GetRoot():WaitForChild("COGForceAttachment"):WaitForChild("Torque")
end

function Vehicle:CreateRootAttachment(name, offsetCFrame)
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.CFrame = offsetCFrame
	attachment.Parent = self:GetRoot()

	return attachment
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

function Vehicle:CreateComponents()
	for _, vehicleComponentInstance in self.instance.VehicleComponents:GetChildren() do
		local attr = vehicleComponentInstance:GetAttributes()
		local vehicleComponentId = vehicleComponentInstance.Name
		local vehicleComponentType = attr.ComponentType
		local vehicleComponentClass = VehicleComponentLoader.get()[vehicleComponentType]

		if vehicleComponentClass then
			local vehicleComponentObject = vehicleComponentClass:_newObject(self, vehicleComponentInstance)

			self.vehicleComponentObjects[vehicleComponentId] = vehicleComponentObject
		end
	end
end

function Vehicle:CreateTransparencyData()
	self.transparencyData = {}
	
	for i, v in self.instance:GetDescendants() do
		if v:IsA("BasePart") then
			self.transparencyData[v] = v.Transparency
		end
	end
end

function Vehicle:DoFadeInEffect()
	for i, v in self.instance:GetDescendants() do
		if v:IsA("BasePart") then
			v.Transparency = 1
			
			local tween = TweenService:Create(v, TweenInfo.new(2), {
				Transparency = self.transparencyData[v]
			})
			
			tween:Play()
		end
	end
end

function Vehicle:Construct()
	self.vehicleComponentObjects = {}
	
	self:CreateComponents()
	self:MakeCenterOfGravityPart()
	self:TellAllComponents("Construct")
	self:CreateTransparencyData()
	self:DoFadeInEffect()
	
	self.serverEvents.vehicleComponentClientEvent:Connect(function(componentId, method, ...)
		local component = self:FindFirstComponent(componentId)
		
		component[method](component, ...)
	end)
end

function Vehicle:Start()
	self:TellAllComponents("Start")
end

function Vehicle:PreDestruction()
	self:TellAllComponents("PreDestruction")
end

function Vehicle:PostDestruction()
	self:TellAllComponents("PostDestruction")
end

function Vehicle:OverrideGravityForce(dt)
	local rootCFrame = self:GetPivot()
	local root = self:GetRoot()
	local mass = self:GetAttribute("Mass")
	local localGravity = self:GetAttribute("LocalGravity")
	local diffGravity = workspace.Gravity - localGravity
	local relativeAngularVelocity = root.AssemblyAngularVelocity * rootCFrame:VectorToObjectSpace(root.CFrame.UpVector)
	
	self.cogTorque.Torque = relativeAngularVelocity * self:GetAttribute("AntiRotationTorque") * mass / dt
	self.cogForce.Force = Vector3.yAxis * diffGravity * mass
end

function Vehicle:HeartbeatUpdate(dt)
	self:TellAllComponents("HeartbeatUpdate", math.clamp(dt,0,1/60))

	if self.data.networkOwner == game.Players.LocalPlayer then
		self:TellAllComponents("HeartbeatUpdateOwned", math.clamp(dt,0,1/60))
	end
end

function Vehicle:PreSimulationUpdate(dt)
	self:TellAllComponents("PreSimulationUpdate", math.clamp(dt,0,1/60))

	if self.data.networkOwner == game.Players.LocalPlayer then
		self:OverrideGravityForce(dt)
		self:TellAllComponents("PreSimulationUpdateOwned", math.clamp(dt,0,1/60))
	end
end

return Vehicle:Init()