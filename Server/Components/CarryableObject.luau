local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils
local Server = game.ServerScriptService.Server

local ReplicaComponent = require(CommonUtils.ReplicaComponent)
local ScareEvent = require(Server.AI.ScareEvent)
local Trove = require(CommonPackages.Trove)

local CommonResources = game.ReplicatedStorage.CommonResources
local InvisibleNoCollision = CommonResources.Prefabs.InvisibleParts.InvisibleNoCollision

local NPC = require(script.Parent.NPC)
local CarryableObject = ReplicaComponent {
	Tag = script.Name
}

CarryableObject:CreateEvent "PickedUp"
CarryableObject:CreateEvent "Thrown"

function CarryableObject:GetAttribute(name)
	return self.instance:GetAttribute(name)
end

function CarryableObject:CreateData(data)
	data.active = false
	data.thrown = false
	data.carrying = false
end

function CarryableObject:Construct()
	self.networkOwnerCleanup = Trove.new()
	self.networkOwnerTimer = 0
	
	self:CreateRootPart()
	self:WeldAllToRoot()
end

function CarryableObject:GetPivot()
	return self.instance:GetPivot()
end

function CarryableObject:Start()
	--self:SetNetworkOwner(game.Players:WaitForChild("mineblue5"))
end

function CarryableObject:HeartbeatUpdate(dt)
	if self.data.networkOwner then
		self.setValue("active", true)
		self:SetAnchored(false)
		
		if not self.rootPart:IsGrounded() then
			self.rootPart:SetNetworkOwner(self.data.networkOwner)
		end
		
		if self.rootPart.AssemblyLinearVelocity == Vector3.zero and not self.data.carrying then
			self.networkOwnerTimer += dt
			
			if self.networkOwnerTimer > 5 then
				self.networkOwnerTimer = 0
				self:SetNetworkOwner(nil)
			end
		else
			if not self.data.carrying then
				for instance, npc in NPC.getAll() do
					local distance = npc:GetDistanceFromPoint(self:GetPivot().Position)

					if distance <= self.rootPart.Size.Magnitude*2 then
						if npc.scaryObject ~= self then
							local scareEvent = ScareEvent.new()
								.setCFrame(self:GetPivot())
								.setDuration(math.random(3, 10))				

							npc:Scare(scareEvent)
						end
					end
				end
			end
		end
	else
		if self.data.active then
			self.setValue("active", false)
			self:SetAnchored(true)
			if not self.rootPart:IsGrounded() then
				self.rootPart:SetNetworkOwner(nil)
			end
		end
	end
end

function CarryableObject:SetNetworkOwner(player)
	if player == nil then
		self.networkOwnerCleanup:Clean()
		self.networkOwnerCleanup = Trove.new()
		return
	end
	
	if player ~= self.data.networkOwner then
		self.networkOwnerCleanup:Clean()
		self.networkOwnerCleanup = Trove.new()
	end
	
	self.networkOwnerCleanup:AttachToInstance(player)
	self.networkOwnerCleanup:AttachToInstance(player.Character or player.CharacterAdded:Wait())
	self.networkOwnerCleanup:Add(function()
		self.setValue("networkOwner", nil)
	end)
	self.setValue("networkOwner", player)
end

function CarryableObject:CreateRootPart()
	local bboxCFrame, bboxSize = self.instance:GetBoundingBox()
	local part = InvisibleNoCollision:Clone()
	part.Name = "RootPart"
	part.CFrame = bboxCFrame
	part.Size = bboxSize
	part.Anchored = false
	part.Parent = self.instance
	
	if not self.instance.PrimaryPart then
		self.instance.PrimaryPart = part
	end
	self.rootPart = part	
	return part
end

function CarryableObject:WeldAllToRoot()
	for i, v in self.instance:GetDescendants() do
		if v ~= self.rootPart and v:IsA("BasePart") then
			local weld = Instance.new("WeldConstraint", self.rootPart)
			weld.Part0 = self.rootPart
			weld.Part1 = v
		end
	end
end

function CarryableObject:SetAnchored(state)	
	for i, v in self.instance:GetDescendants() do
		if v:IsA("BasePart") then
			v.Anchored = state
		end
	end
end

function CarryableObject.client:Carry(player)
	if not self.data.networkOwner or self.data.networkOwner == player then
		self:SetNetworkOwner(player)
		self.setValue("carrying", true)
	end
end

function CarryableObject.client:Throw(player)
	if self.data.networkOwner == player then
		self.setValue("thrown", true)
		self.setValue("carrying", false)
	end
end

return CarryableObject:Init()