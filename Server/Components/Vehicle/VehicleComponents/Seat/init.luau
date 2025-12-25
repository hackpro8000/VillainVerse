local Players = game:GetService("Players")

local VehicleComponentBase = require(script.Parent.Parent.VehicleComponentBase)
local NPC = require(script.Parent.Parent.Parent.NPC)
local SeatPrompt = require(script.SeatPrompt)

local Seat = VehicleComponentBase(script.Name)

function Seat:SetAssociation(character, state)
	if character then
		local npc = NPC.getFromInstance(character)

		if npc then
			npc.associatedVehicle = state and self or nil
		end
	end
end

function Seat:EjectOccupant()
	local occupantCharacter = self.occupantCharacter
	local seatWeld = self.instance.Seat:FindFirstChild("SeatWeld")
	
	if seatWeld then
		seatWeld:Destroy()
	end
	
	if occupantCharacter then
		local humanoid = occupantCharacter:FindFirstChildOfClass("Humanoid")
		
		occupantCharacter:PivotTo(self.instance.Seat.EnterExitAttachment.WorldCFrame)

		if humanoid then
			humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end

function Seat:SitPlayer(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	
	if humanoid then
		self.instance.Seat:Sit(humanoid)
		
		return true
	else
		return false
	end
end

function Seat:CreatePrompt()
	local proximityPrompt = Instance.fromExisting(SeatPrompt)
	proximityPrompt.Parent = self.instance.Seat:FindFirstChild("PromptAttachment") or self.instance.Seat
	proximityPrompt.Triggered:Connect(function(player)
		self:EjectOccupant()
		if self.driverSeat ~= self then
			self.driverSeat:EjectOccupant()
			self.driverSeat:SitPlayer(player)
		else
			self:SitPlayer(player)
		end
	end)
	self.prompt = proximityPrompt
end

function Seat:Construct()
	self:CreatePrompt()
	self.occupantIsPlayer = false
	self.vehicle:WeldToRoot(self.instance.Seat)
	self.driverSeat = self.vehicle:FindFirstComponent("DriverSeat")
	self.instance.Seat.Disabled = false
	self.instance.Seat.HeadsUpDisplay = false
	self.instance.Seat.Transparency = 1
	self.instance.Seat.CanCollide = false
	self.instance.Seat.CanQuery = false
	self.instance.Seat.CanTouch = false
	self.instance.Seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		if not self.vehicle.instance:IsDescendantOf(game) then
			return
		end
		
		local occupant = self.instance.Seat.Occupant
		local oldOccupantCharacter = self.occupantCharacter
		
		self.occupantCharacter = occupant and occupant.Parent

		self:SetAssociation(oldOccupantCharacter, false)
		self:SetAssociation(self.occupantCharacter, true)
		if occupant and occupant.Parent then
			self.occupantIsPlayer = Players:GetPlayerFromCharacter(occupant.Parent) ~= nil
		end
	end)
end

function Seat:HeartbeatUpdate()
	if self.instance.Seat.Occupant and self.occupantIsPlayer then
		self.prompt.Enabled = false
	else
		self.prompt.Enabled = true
	end
end

return Seat
