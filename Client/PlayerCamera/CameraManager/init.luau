local CurrentCamera = workspace.CurrentCamera

local RunService = game:GetService("RunService")

local CameraModifer = require(script.cameraModifier)

local CameraManager = {}
local _activeModifiers = {}
local _updateOrder = {}

local function GetHighestPriority()
	local highest = 0
	local highestModifier = nil
	for id, modifier in _activeModifiers do
		if modifier.priority > highest then
			highest = modifier.priority
			highestModifier = modifier
		end
	end
	return highest, highestModifier
end

local function ComputeUpdateOrder()
	local priorities = {}
	
	for id, modifier in _activeModifiers do
		if not priorities[modifier.priority] then
			priorities[modifier.priority] = {}
		end
		
		table.insert(priorities[modifier.priority], id)
	end
	
	for priority, ids in priorities do
		for _, id in ids do
			table.insert(_updateOrder, id)
		end
	end
end

local function AddModifier(modifier)
	return function()
		modifier:OnAdd()
		_activeModifiers[modifier.id] = modifier
		ComputeUpdateOrder()
	end
end

function CameraManager.addModifier(def : CameraModifer.CameraModifierDef)
	local modifier = CameraModifer.new(def)
	
	task.defer(AddModifier(modifier))
	
	return modifier
end

function CameraManager.removeModifier(id : string)
	local modifier = _activeModifiers[id]
	if modifier then
		modifier:OnRemove()
		_activeModifiers[id] = nil
		ComputeUpdateOrder()
	end
end

function CameraManager.scheduleModifierRemoval(id : string, delayTime : number)
	task.delay(delayTime, function()
		CameraManager.removeModifier(id)
	end)
end

RunService.RenderStepped:Connect(function(dt)
	local changes = {}
	
	for _, id in _updateOrder do
		local modifier = _activeModifiers[id]
		
		if modifier then
			modifier:OnUpdate(dt)
			
			if modifier._pushedChanges then
				for property, value in modifier._pushedChanges do
					changes[property] = value
				end
			end
		end
	end
	
	for property, value in changes do
		CurrentCamera[property] = value
	end
end)

return CameraManager
