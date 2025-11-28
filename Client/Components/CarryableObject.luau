--!nocheck
--?module-ancestors {game.ReplicatedStorage}
local CharacterManager = require(game.ReplicatedStorage.Client.Character.CharacterManager)
local ReplicaComponent = require(game.ReplicatedStorage.CommonUtils.ReplicaComponent)
local StrengthMapping = require(game.ReplicatedStorage.Common.Configuration.PlayerAbilityConfiguration.StrengthMapping)
local Trove = require(game.ReplicatedStorage.Packages.Trove)
local UserProfileManager = require(game.ReplicatedStorage.Client.User.UserProfileManager)

local Players = game:GetService("Players")

local CommonResources = game.ReplicatedStorage.CommonResources
local InvisibleNoCollision = CommonResources.Prefabs.InvisibleParts.InvisibleNoCollision
local LocalPlayer = Players.LocalPlayer

local CarryableObject = ReplicaComponent {
	Tag = script.Name,
	RequiresReplica = true
}

local function map(alpha, a, b, x, y)
	return x + (y-x) * ((alpha-a)/b)
end

function CarryableObject:GetClosestPointToCharacter(character)
	if not self.rootPart then
		return CFrame.new(10e9, 10e9, 10e9), 10e9
	end
	
	local characterCF = character:GetPivot()
	local boundsCF = self.rootPart.CFrame
	local boundsSize = self.rootPart.Size
	local relativeCFrame = characterCF:ToObjectSpace(boundsCF)
	local clampedCFrame = CFrame.new(relativeCFrame.Position:Max(-boundsSize/2):Min(boundsSize/2)) * boundsCF
	
	return clampedCFrame, (clampedCFrame.Position - characterCF.Position).Magnitude
end

function CarryableObject:GetAttribute(name)
	return self.instance:GetAttribute(name)
end

function CarryableObject:CreateData(data)
	data.active = false
end

function CarryableObject.getActive()
	for instance, carryableObject in CarryableObject.getAll() do
		if carryableObject.data and carryableObject.data.networkOwner == LocalPlayer then
			return carryableObject
		end
	end
end

function CarryableObject:Construct()
	self.networkOwnerCleanup = Trove.new()
	self.rootPart = self.instance:WaitForChild("RootPart")
	
	self:CreateMovers()
end

function CarryableObject:Start()
	self.listenToRaw(function()
		--self.carrying = self.data.carrying
	end)
end

function CarryableObject:HeartbeatUpdate(dt)
	if self.data.active then
		if self.carrying then
			CharacterManager.fetchCharacter(LocalPlayer):andThen(function(character)
				local cframe = character:GetPivot()
				local offset = CFrame.new(0, self.rootPart.Size.Y/2 + 2.5, 0)

				--self.bodyPosition.Position = (cframe * offset).Position
				self.bodyVelocity.MaxForce = Vector3.one *  math.huge
				self.bodyVelocity.Velocity = Vector3.zero
				self.instance:PivotTo((cframe * offset))
				self.rootPart.AssemblyLinearVelocity = Vector3.zero
			end)
		elseif self.thrown then
			self.thrown = false
			CharacterManager.fetchCharacter(LocalPlayer):andThen(function(character)
				UserProfileManager.fetch(LocalPlayer):andThen(function(profile)
					local cframe = character:GetPivot()
					local offset = CFrame.new(0, self.rootPart.Size.Y/2 + 2.5, 0)
					local extraSpin = CFrame.Angles(math.rad(15),0,0)

					self.bodyVelocity.MaxForce = Vector3.one *  math.huge
					self.bodyVelocity.Velocity = ((cframe*offset*extraSpin).LookVector) * map(
						profile.Data.ability_levels.strength,
						0, 100,
						StrengthMapping.MinThrowSpeed,
						StrengthMapping.MaxThrowSpeed
					) + character.PrimaryPart.AssemblyLinearVelocity
					task.wait(.2)
					self.bodyVelocity.MaxForce = Vector3.zero
				end)
			end)
		end
	end
	
	self:SetCanCollide(self.data.networkOwner ~= LocalPlayer or not self.carrying)
end

function CarryableObject:SetCanCollide(state)
	for i, v in self.instance:GetDescendants() do
		if v:IsA("BasePart") then
			v.CanCollide = state
		end
	end
end

function CarryableObject:CreateMovers()
	local bodyPosition = Instance.new("BodyPosition")
	bodyPosition.MaxForce = Vector3.one * 0
	bodyPosition.P = 1000
	bodyPosition.D = 100
	bodyPosition.Parent = self.rootPart
	
	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = Vector3.one * math.huge
	bodyVelocity.Velocity = Vector3.zero
	bodyVelocity.Parent = self.rootPart
	
	self.bodyVelocity = bodyVelocity
	self.bodyPosition = bodyPosition
end

function CarryableObject:Throw()	
	if self.carrying then
		CharacterManager.fetchCharacter(LocalPlayer):andThen(function(character)
			local cframe = character:GetPivot()
			local offset = CFrame.new(0, self.rootPart.Size.Y/2 + 2.5, 0)

			self.carrying = false
			self.thrown = true
			self.server:Throw()
		end)
	end
end

function CarryableObject:Carry()
	self.carrying = true
	self.server:Carry()
end

return CarryableObject:Init()