local Server = game.ServerScriptService.Server

local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local DestructionDataTypes = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructionDataTypes)
local StreamingLib = require(ReplicatedStorage.TLib.StreamingLib)
local DamageHandler = require(Server.Game.DamageHandler)
local DestructibleFactory = require(ServerScriptService.Server.Game.DestructionSystem.DestructibleFactory)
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

	local destructible : DestructionDataTypes.Destructible = {
		CashReward = 0,
		CurrentHealth = self.instance:GetAttribute("MaxHealth"),
		MaximumHealth = self.instance:GetAttribute("MaxHealth"),
		InstanceStreamableID = StreamingLib.getID(self.vehicle.instance)
	}
	self.destructibleID = DestructibleFactory.createDestructible(destructible)
end

function DamageController:Construct()
	self:_initHealthTracker()
end

function DamageController:PreDestruction()
	DestructibleFactory.destroyDestructible(self.destructibleID)
end

return DamageController
