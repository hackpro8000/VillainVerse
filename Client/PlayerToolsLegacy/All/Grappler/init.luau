-- CLIENT!
local Client = game.ReplicatedStorage.Client
local LocalPlayer = game.Players.LocalPlayer

local RunService = game:GetService("RunService")

local CharacterManager = require(Client.Character.CharacterManager)
local DestructibleObject = require(Client.Components.DestructibleObject)
local GrappleHook = require("./Grappler/GrappleHook")
local ToolInput = require(Client.PlayerToolsLegacy.ToolInput)
local ToolRegistry = require(Client.PlayerToolsLegacy.ToolRegistry)
local UserMouse = require(Client.User.UserMouse)
local UserActionManager = require(Client.User.UserActionManager)

local Grappler = {
	ToolType = "Grappler"
}

UserActionManager.createAction {
	Name = "GrapplerCancel",
	Triggers = {
		Enum.KeyCode.Space
	}
}

function Grappler:GetAttribute(name)
	return self.toolInstance:GetAttribute(name)
end

function Grappler:Construct()
	self.grappleHook = GrappleHook.new()
		.setModel(self.toolInstance.Model.StaticHookMesh)
		.setBase(self.toolInstance.Model.StaticHookBase)
		.setForcePart(self.toolInstance.Model.StaticHookBase)
		.setHangFreeLength(self:GetAttribute("HangFreeLength"))
		.setTravelSpeed(self:GetAttribute("TravelSpeed"))
		.setPullSpeed(self:GetAttribute("PullSpeed"))
		.setPullPower(self:GetAttribute("PullPower"))
		.setReelSpeed(self:GetAttribute("ReelSpeed"))
end

function Grappler:Equipped()
	self.tempCleanup:Add(ToolInput.bindToPrimary(function(input : InputObject)
		if input.UserInputState.Name ~= "Begin" then
			return
		end
		
		local mousePosition = UserMouse.getMouseInfo()
		
		if not (self.grappleHook.isTravelling or self.grappleHook.isPulling or self.grappleHook.isRetracting) then
			CharacterManager.fetchCharacter(LocalPlayer):andThen(function(character)
				local characterCF = character:GetPivot()
				local rayCF = CFrame.new(characterCF.Position, mousePosition)
				local outOfRangePosition = (rayCF*CFrame.new(0,0,-self:GetAttribute("Range"))).Position
				
				local params = RaycastParams.new()
				params.FilterDescendantsInstances = {character}
				
				local result = workspace:Raycast(rayCF.Position, rayCF.LookVector * self:GetAttribute("Range"), params)
				
				if result then
					self.grappleHook.setGrounded(true).startTravel(result.Position)
				else
					self.grappleHook.setGrounded(false).startTravel(outOfRangePosition)
				end
				
				character:PivotTo(CFrame.new(characterCF.Position, characterCF.Position + rayCF.LookVector * Vector3.new(1,0,1)))
			end)
		end
	end))
	
	self.tempCleanup:Add(UserActionManager.bindTo("GrapplerCancel", function(input : InputObject)
		if input.UserInputState.Name ~= "Begin" then
			return
		end
		
		if self.grappleHook.isPulling then
			self.grappleHook.cancel()
			LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end))
	
	self.tempCleanup:Connect(RunService.Heartbeat, function()
		self.toolInstance.Model.StaticHookMesh.Transparency = self.grappleHook._isVisible and 1 or 0
	end)
end

function Grappler:Unequipped()
	self.grappleHook.cancel()
end

return ToolRegistry.registerToolClass(Grappler)