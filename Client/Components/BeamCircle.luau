--!nocheck
local BEAM_CIRCLE_RADIUS = 4
local BEAM_CIRCLE_HEIGHT = 7

local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils
local Client = game.ReplicatedStorage.Client
local LocalPlayer = game.Players.LocalPlayer

local CharacterManager = require(Client.Character.CharacterManager)
local ReplicaComponent = require(CommonUtils.ReplicaComponent)
local Signal = require(CommonPackages.Signal)
local Trove = require(CommonPackages.Trove)

local BeamCircle = ReplicaComponent {
	Tag = script.Name,
	RequiresReplica = true,
}

function BeamCircle:Construct()
	self.onPlayerEntered = Signal.new()
	self.onPlayerExit = Signal.new()
	
	self.onLocalPlayerEntered = Signal.new()
	self.onLocalPlayerExit = Signal.new()
	self.hasLocalPlayerEntered = false
end

function BeamCircle:HeartbeatUpdate(dt)
	CharacterManager.fetchCharacter(LocalPlayer):andThen(function(character)
		local characterCF = character:GetPivot()
		local difference = self.instance.Position - characterCF.Position
		local horizontalDistance = (difference * Vector3.new(1,0,1)).Magnitude
		local verticalDistance = math.abs(difference.Y)
		
		if horizontalDistance <= BEAM_CIRCLE_RADIUS and 
			verticalDistance <= BEAM_CIRCLE_HEIGHT then
			
			if not self.hasLocalPlayerEntered then
				self.hasLocalPlayerEntered = true
				self.onLocalPlayerEntered:Fire()
				self.server:EnterAsync()
			end
		else
			if self.hasLocalPlayerEntered then
				self.hasLocalPlayerEntered = false
				self.onLocalPlayerExit:Fire()
				self.server:ExitAsync()
			end
		end
	end)
end

return BeamCircle:Init()