local CommonResources = game.ReplicatedStorage.CommonResources
local CommonPackages = game.ReplicatedStorage.Packages
local Client = game.ReplicatedStorage.Client
local LocalPlayer = game.Players.LocalPlayer

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local UserMouse = require(Client.User.UserMouse)
local UserActionManager = require(Client.User.UserActionManager)
local Signal = require(CommonPackages.Signal)
local ToolComponent = require("../ToolComponent")

local TheHumblerController = ToolComponent("TheHumblerController")

local function getPlayersWithinCursorFOV(cursorFOV)
	local result = {}
	local mouseLocation = UserInputService:GetMouseLocation()
	
	for _, player in Players:GetPlayers() do
		if player == LocalPlayer then
			continue
		end
		
		local character = player.Character
		
		if character then
			local positionOnScreen = workspace.CurrentCamera:WorldToViewportPoint(character:GetPivot().Position)
			local distanceFromMouse = (mouseLocation - Vector2.new(positionOnScreen.X, positionOnScreen.Y)).Magnitude
			
			if distanceFromMouse < cursorFOV then
				table.insert(result, player)
			end
		end
	end
	
	return result
end

local function getClosestToEuclideanDistance(players, position, distance)
	local nearestDistance = distance
	local nearestPlayer

	for _, player in players do
		local character = player.Character
		
		if character then
			local characterPosition = character:GetPivot().Position
			local distanceFromPosition = (position - characterPosition).Magnitude
			
			if distanceFromPosition <= distance then
				nearestPlayer = player
				nearestDistance = distance
			end
		end
	end

	return nearestPlayer, nearestDistance
end

local function getBestPlayer(cursorFOV, distance, position)
	return getClosestToEuclideanDistance(getPlayersWithinCursorFOV(cursorFOV), position, distance)
end

function TheHumblerController:TriggerPrimary(input : InputObject)
	if input.UserInputState == Enum.UserInputState.Begin then
		self.sendToServerAsync(self.id, "SetState", true)
	elseif input.UserInputState == Enum.UserInputState.End then
		self.sendToServerAsync(self.id, "SetState", false)	
	end	
end

function TheHumblerController:TargetPlayer()
	local bestPlayer = getBestPlayer(self.data.cursorFOV * workspace.CurrentCamera.ViewportSize.Y, self.data.euclideanRange, self.toolEntity.player.Character:GetPivot().Position)

	if bestPlayer ~= self.data.targetPlayer then
		self.sendToServerAsync(self.id, "TargetPlayer", bestPlayer)
	end
end

function TheHumblerController:Start()
	self.inputController = self:GetSibling(self:GetAttribute("InputControllerId"))
	self.chargeController = self:GetSibling(self:GetAttribute("ChargeControllerId"))
	self.beamPart = CommonResources.Prefabs.Beams.HumblerBeam:Clone()
	self.beamPart.Parent = self.toolEntity.toolInstance
	
	self.cleanup:Add(RunService.Heartbeat:Connect(function(dt)
		if self.toolEntity:IsOwned() then
			if self.chargeController.data.isUsing then
				self:TargetPlayer()
			end
		end
	end))
	
	self.cleanup:Add(RunService.RenderStepped:Connect(function(dt)		
		local cframe0, cframe1 = CFrame.new(Vector3.one * 10e9), CFrame.new(Vector3.one * 10e9)
		
		if self.data.targetPlayer then
			local character1 = self.data.targetPlayer.Character

			if not character1 then
				return
			end
			
			cframe0 = self.toolEntity.toolInstance.Handle.MuzzleAttachment.WorldCFrame
			cframe1 = CFrame.new(character1:GetPivot().Position) * cframe0.Rotation * CFrame.new(0,math.pi/2,0)
			
			self.beamPart.Beam.CurveSize0 = math.sin(os.clock()*math.pi/2) * self:GetAttribute("BeamOscillationRange")
		end

		self.beamPart.CFrame = cframe0
		self.beamPart.End.WorldCFrame = cframe1
	end))
end

function TheHumblerController:Equip()
	if not self.toolEntity:IsOwned() then
		return
	end
	
	self.inputController:BindPrimary(function(input : InputObject)
		self:TriggerPrimary(input)
	end)
end

function TheHumblerController:Unequip()
	
end

return TheHumblerController
