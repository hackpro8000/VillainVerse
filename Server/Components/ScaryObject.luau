local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils
local Server = game.ServerScriptService.Server

local ReplicaComponent = require(CommonUtils.ReplicaComponent)
local ScareEvent = require(Server.AI.ScareEvent)
local Trove = require(CommonPackages.Trove)

local CommonResources = game.ReplicatedStorage.CommonResources
local InvisibleNoCollision = CommonResources.Prefabs.InvisibleParts.InvisibleNoCollision

local NPC = require(script.Parent.NPC)
local ScaryObject = ReplicaComponent {
	Tag = script.Name
}

function ScaryObject:GetAttribute(name)
	return self.instance:GetAttribute(name)
end

function ScaryObject:CreateData(data)
	data.scareRadius = 16
	data.scareTimeMin = 5
	data.scareTimeMax = 10
end

function ScaryObject:GetPivot()
	return self.instance:GetPivot()
end

function ScaryObject:Construct()
end

function ScaryObject:Start()
end

function ScaryObject:HeartbeatUpdate(dt)
	for instance, npc in NPC.getAll() do
		local distance = npc:GetDistanceFromPoint(self:GetPivot().Position)
		
		if distance <= self.data.scareRadius then
			if npc.scaryObject ~= self then
				local scareEvent = ScareEvent.new()
					.setCFrame(self:GetPivot())
					.setDuration(math.random(self.data.scareTimeMin*100, self.data.scareTimeMax*100)/100)				
				
				npc:Scare(scareEvent)
			end
		end
	end
end

return ScaryObject:Init()