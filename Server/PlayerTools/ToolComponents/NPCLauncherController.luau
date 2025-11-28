--?module-ancestors {game.ServerScriptService.Server, game.ReplicatedStorage.Common, game.ReplicatedStorage.Packages}
--[[
	NPCLauncherController
	- Server
]]

local CommonResources = game.ReplicatedStorage.CommonResources
local Server = game.ServerScriptService.Server

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ToolComponent = require("../ToolComponent")
local ScareEvent = require(Server.AI.ScareEvent)
local NPC = require(Server.Components.NPC)
local NPCManager = require(Server.Game.NPCSystem.NPCManager)
local NPCHelper = require(ReplicatedStorage.Common.Game.NPCSystem.NPCHelper)
local DestructibleHelper = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructibleHelper)

local NPCLauncherController = ToolComponent("NPCLauncherController")

function NPCLauncherController:Init(data)
	data.destructibleID = nil
	data.nextHitValid = false
end

function NPCLauncherController:Start()
	self.ammoController = self:GetSibling(self:GetAttribute("AmmoControllerId"))
end

function NPCLauncherController:Equip()
end

function NPCLauncherController:Unequip()
end

function NPCLauncherController:OnDestroy()
end

function NPCLauncherController.fromClient:ReleaseNPC()
	if self.data.destructibleID then
		local npcInstance = DestructibleHelper.getInstance(self.data.destructibleID)
		--local npc = NPC.getFromInstance(self.data.npcInstance)
		
		--self.data.npcInstance.Parent = workspace
		--self.ammoController:UseAmmo(1)
		--self:_setValue("npcInstance", nil)
		--self:_setValue("nextHitValid", true)
		--npc:Unborrow()
		--task.delay(3, function()			
		--	npc:SetNetworkOwner(nil)
		--	npc:Scare(
		--		ScareEvent.new()
		--			.setCFrame(self.toolEntity.toolInstance.Handle.CFrame)
		--			.setDuration(math.random(30, 60))
		--	)
		--end)
		
		npcInstance.Parent = workspace
		NPCManager.unborrowNPC(self.data.destructibleID)
		
		self.ammoController:UseAmmo(1)
		self:_setValue("destructibleID", nil)
		self:_setValue("nextHitValid", true)
	end
end

function NPCLauncherController.fromClient:VacuumNPC(destructibleID)
	if self.data.destructibleID then
		return
	end
	
	local npcInstance = DestructibleHelper.getInstance(destructibleID)
	
	NPCManager.borrowNPC(destructibleID)
	npcInstance.HumanoidRootPart:SetNetworkOwner(self.toolEntity.player)
	npcInstance.Parent = self.toolEntity.toolInstance
	

	self:_setValue("destructibleID", destructibleID)
	self.ammoController:SetAmmo(1)
	
	--local npc = NPC.getFromInstance(npcInstance)
	--npc:Borrow()
	--npc:SetNetworkOwner(self.toolEntity.player)
	--npcInstance.Parent = self.toolEntity.toolInstance
	--self:_setValue("npcInstance", npcInstance)
	--self.ammoController:SetAmmo(1)
	--print(`successfully vacuumed {npcInstance:GetFullName()}`)
end

return NPCLauncherController
