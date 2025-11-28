-- CLIENT!
local Client = game.ReplicatedStorage.Client
local CommonUtils = game.ReplicatedStorage.CommonUtils
local LocalPlayer = game.Players.LocalPlayer

local RunService = game:GetService("RunService")

local Cooldown = require(CommonUtils.Cooldown)
local CharacterManager = require(Client.Character.CharacterManager)
local DestructibleObject = require(Client.Components.DestructibleObject)
local ToolInput = require(Client.PlayerToolsLegacy.ToolInput)
local ToolRegistry = require(Client.PlayerToolsLegacy.ToolRegistry)
local TeleportationDisc = require(script.TeleportationDisc)
local UserMouse = require(Client.User.UserMouse)
local UserActionManager = require(Client.User.UserActionManager)

local TeleportationGun = {
	ToolType = "TeleportationGun"
}

function TeleportationGun:GetAttribute(name)
	return self.toolInstance:GetAttribute(name)
end

function TeleportationGun:Construct()
	self.muzzleAttachment = self.toolInstance.Handle.Muzzle
	self.cooldown = Cooldown.new()
end

function TeleportationGun:Equipped()
	self.tempCleanup:Add(ToolInput.bindToPrimary(function(input : InputObject)
		if input.UserInputState.Name ~= "Begin" then
			return
		end
		
		if self.teleportationDisc then
			return
		end
		
		if self.cooldown:IsActive() then
			return
		end
		
		local mousePosition = UserMouse.getMouseInfo()
		
		CharacterManager.fetchCharacter(LocalPlayer):andThen(function(character)
			local characterCF = character:GetPivot()
			local rayCF = CFrame.new(characterCF.Position, mousePosition)
			local outOfRangePosition = (rayCF*CFrame.new(0,0,-self:GetAttribute("Range"))).Position

			local params = RaycastParams.new()
			params.FilterDescendantsInstances = {character}

			local result = workspace:Raycast(rayCF.Position, rayCF.LookVector * self:GetAttribute("Range"), params)
			local teleportationDisc = TeleportationDisc.new()
			
			if result then
				teleportationDisc
					.setTravelSpeed(self:GetAttribute("DiscSpeed"))
					.setTrajectory(self.muzzleAttachment.WorldPosition, result.Position)
					
				teleportationDisc.travelFinished():andThen(function()
					print("TRAVEL FINISHED!")
					
					character:PivotTo(CFrame.new(result.Position))
				end)				
			else
				teleportationDisc
					.setTravelSpeed(self:GetAttribute("DiscSpeed"))
					.setTrajectory(self.muzzleAttachment.WorldPosition, outOfRangePosition)
			end

			self.teleportationDisc = teleportationDisc

			teleportationDisc.startTravel()
			teleportationDisc.travelFinished():andThen(function()
				teleportationDisc:Destroy()
				self.teleportationDisc = nil
				self.cooldown:Activate(self:GetAttribute("Cooldown"))
			end)

			character:PivotTo(CFrame.new(characterCF.Position, characterCF.Position + rayCF.LookVector * Vector3.new(1,0,1)))
		end)
	end))
	
	self.tempCleanup:Connect(RunService.Heartbeat, function()
		
	end)
end

function TeleportationGun:Unequipped()
	
end

return ToolRegistry.registerToolClass(TeleportationGun)