local Server = game.ServerScriptService.Server

local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local DamageHandler = require(Server.Game.DamageHandler)
local PlayerProfile = require(ServerScriptService.Server.PlayerProfileSystem.PlayerProfile)
local VehicleComponentBase = require(script.Parent.Parent.VehicleComponentBase)
local DamageController = VehicleComponentBase(script.Name)

function DamageController:_initHealthTracker()
	local healthTracker = DamageHandler.addHealthTracker(
		self.vehicle.instance,
		self.instance:GetAttribute("MaxHealth")
	)
	
	function healthTracker.WhenDamaged(_,damage, player, metadata)
		if healthTracker.data.currentHealth <= 0 then
			return
		end

		PlayerProfile:Dispatch(
			"FillBackpack", 
			tostring(player.UserId), 
			math.floor(damage * (self.instance:GetAttribute("TotalReward")/self.instance:GetAttribute("MaxHealth")))
		)
	end
end

function DamageController:Construct()
	self:_initHealthTracker()
end

return DamageController
