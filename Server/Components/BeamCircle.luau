local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils

local ReplicaComponent = require(CommonUtils.ReplicaComponent)
local Signal = require(CommonPackages.Signal)
local Trove = require(CommonPackages.Trove)

local BeamCircle = ReplicaComponent {
	Tag = script.Name
}

function BeamCircle:CreateData(data)
	data.players = {}
end

function BeamCircle:Construct()
	self.onPlayerEntered = Signal.new()
	self.onPlayerExit = Signal.new()
end

function BeamCircle.client:EnterAsync(player)
	if not table.find(self.data.players, player) then
		self.arrayInsert("players", player)
		self.onPlayerEntered:Fire(player)
	end
end

function BeamCircle.client:ExitAsync(player)
	local i = table.find(self.data.players, player)
	
	if i then
		self.onPlayerExit:Fire(player)
		self.arrayRemove("players", i)
	end
end

return BeamCircle:Init()