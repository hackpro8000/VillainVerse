local Debris = game:GetService("Debris")

-- SERVER!
type Hit = {
	instance : Instance,
	origin : Vector3,
	position : Vector3,
}

type WeaponGunHitParams = {
	Hit
}

local Server = game.ServerScriptService.Server
local Common = game.ReplicatedStorage.Common
local CommonPackages = game.ReplicatedStorage.Packages
local CommonResources = game.ReplicatedStorage.CommonResources

local ToolRegistry = require(Server.PlayerToolsLegacy.ToolRegistry)
local SoundManager = require(Common.World.SoundManager)
local ScareEvent = require(Server.AI.ScareEvent)
local NPC = require(Server.Components.NPC)
local NPCPedestrianManager = require(Server.Game.NPCSystem.NPCPedestrianManager)
local Loader = require(CommonPackages.Loader)
local DestructibleObject = require(Server.Components.DestructibleObject)
local DestructibleManager = require(Server.Game.DestructionSystem.DestructibleManager)
local DestructibleHelper = require(Common.Game.DestructionSystem.DestructibleHelper)
local DamageHandler = require(Server.Game.DamageHandler)

local WeaponGun = {
	ToolType = "WeaponGun",
	Client = {}
}

local function lerp(a, b, x)
	return a + (b-a) * x
end

local function evalNS(sequence: NumberSequence, time: number)
	-- If time is 0 or 1, return the first or last value respectively
	if time == 0 then
		return sequence.Keypoints[1].Value
	elseif time == 1 then
		return sequence.Keypoints[#sequence.Keypoints].Value
	end

	-- Otherwise, step through each sequential pair of keypoints
	for i = 1, #sequence.Keypoints - 1 do
		local currKeypoint = sequence.Keypoints[i]
		local nextKeypoint = sequence.Keypoints[i + 1]
		if time >= currKeypoint.Time and time < nextKeypoint.Time then
			-- Calculate how far alpha lies between the points
			local alpha = (time - currKeypoint.Time) / (nextKeypoint.Time - currKeypoint.Time)
			-- Return the value between the points using alpha
			return currKeypoint.Value + (nextKeypoint.Value - currKeypoint.Value) * alpha
		end
	end
end

function WeaponGun:CreateData(startingData)
	startingData.isReloading = false
	startingData.currentAmmo = self:GetAttribute("MagSize")
	startingData.limitedAmmo = math.huge
end

function WeaponGun:GetAttribute(...)
	return self.toolInstance:GetAttribute(...)
end

function WeaponGun:Equipped()
	
end

function WeaponGun:Unequipped()
	
end

function WeaponGun:PlayGunshotSound()
	SoundManager.playFromPrefab(CommonResources.Audio.Gunshots.Gunshot1, {
		Parent = self.toolInstance.Handle
	})
end

function WeaponGun:PlayMuzzleFlashEffect()
	local muzzleFlash = CommonResources.Prefabs.ParticleEmitters.MuzzleFlash:Clone()
	
	muzzleFlash.Parent = self.toolInstance.Handle.Muzzle
	muzzleFlash:Emit(1)
	
	Debris:AddItem(muzzleFlash, 0.1)
end

function WeaponGun.Client:Reload()
	if self.data.isReloading then
		return
	end
	
	if self.data.currentAmmo == self:GetAttribute("MagSize") then
		return
	end
	
	if self.data.limitedAmmo <= 0 then
		return
	end
	
	print("Reloading...")
	
	local ammoFromReload = math.clamp(self:GetAttribute("MagSize")::number, 0, self.data.limitedAmmo)
	
	self.replica:SetValue("isReloading", true)
	task.wait(self:GetAttribute("ReloadTime"))
	self.replica:SetValue("currentAmmo", ammoFromReload)
	self.replica:SetValue("limitedAmmo", math.max(self.data.limitedAmmo-self:GetAttribute("MagSize")))
	self.replica:SetValue("isReloading", false)
	
	print(`Finished Reloading. \n Remaining Limited Ammo: {self.data.limitedAmmo}`)
end

function WeaponGun.Client:HandleShot(hitParams : WeaponGunHitParams)
	task.defer(function()
		print(`Current Ammo -> {self.data.currentAmmo}`)
	end)
	
	if self.data.isReloading then
		return
	end
	
	if self.data.currentAmmo <= 0 then
		return
	end	
	
	self:PlayMuzzleFlashEffect()
	self:PlayGunshotSound()
	self.replica:SetValue("currentAmmo", self.data.currentAmmo - self:GetAttribute("AmmoPerShot"))
	
	for _, hit in hitParams do
		if not hit.instance then
			continue
		end
		
		local instance = hit.instance
		local distance = (hit.position - hit.origin).Magnitude
		local damageRange = self:GetAttribute("DamageRange")
		local damageRangeFactor = evalNS(self:GetAttribute("DamageRangeGraph"), math.clamp(distance/self:GetAttribute("MaxDamageRange"), 0, 1))
		local computedDamage = lerp(damageRange.Min, damageRange.Max, damageRangeFactor)

		--[v3]
		local destructibleID = DestructibleHelper.getFromInstance(instance)
		
		if destructibleID then
			DestructibleManager.dealDamageTo(destructibleID, computedDamage, {
				InflictorUserIDString = tostring(self.player.UserId)
			})
		end
		
		NPCPedestrianManager.scarePedestriansInRadius(hit.origin, 20, 5, 10)
		NPCPedestrianManager.scarePedestriansInRadius(hit.position, 20, 5, 10)

		--[v2]
		--local healthTracker = DamageHandler.getHealthTracker(instance)
	
		--if healthTracker then
		--	healthTracker:Damage(computedDamage, self.player, {
		--		scareEvent = ScareEvent.new().setCFrame(CFrame.new(hit.origin)).setDuration(math.random(10, 30))
		--	})
		--end	
		
		--[v1]
		--local npc, destructibleObject = 
		--	NPC.getFromInstance(instance),
		--	DestructibleObject.getFromInstance(instance)

		--if npc then
		--	npc:DealDamage(computedDamage)
		--elseif destructibleObject then
		--	destructibleObject:DealDamage(computedDamage)
		--end
	end
end

return ToolRegistry.registerToolClass(WeaponGun)