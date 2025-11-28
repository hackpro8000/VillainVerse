local CommonResources = game.ReplicatedStorage.CommonResources
local Server = game.ServerScriptService.Server

local LaserEyeVisorAccessory = CommonResources.Prefabs.Accessories.LaserEyeVisor

-- SERVER!
local DestructibleObject = require(Server.Components.DestructibleObject)
local NPC = require(Server.Components.NPC)
local ToolRegistry = require(Server.PlayerToolsLegacy.ToolRegistry)


local LaserEyeVisor = {
	ToolType = "LaserEyeVisor",
	Client = {}
}

function LaserEyeVisor:GetAttribute(...)
	return self.toolInstance:GetAttribute(...)
end

function LaserEyeVisor:CreateData(data)
	data.accessory = self.trove:Add((function()
		local accessory = LaserEyeVisorAccessory:Clone()
		accessory.Parent = self.player.Character

		return accessory
	end)())
end

function LaserEyeVisor:Construct()
end

function LaserEyeVisor.Client:DealDamage(instance)
	local npc, destructibleObject = 
		NPC.getFromInstance(instance),
		DestructibleObject.getFromInstance(instance)

	if npc then
		npc:DealDamage(self:GetAttribute("Damage"))
	elseif destructibleObject then
		destructibleObject:DealDamage(self:GetAttribute("Damage"))
	end
end

return ToolRegistry.registerToolClass(LaserEyeVisor)