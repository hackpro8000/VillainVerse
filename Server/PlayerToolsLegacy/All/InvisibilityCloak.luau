local CommonResources = game.ReplicatedStorage.CommonResources
local Server = game.ServerScriptService.Server

local RunService = game:GetService("RunService")

local InvisibilityCloakAccessory = CommonResources.Prefabs.Accessories.InvisibilityCloak

-- SERVER!
local ToolRegistry = require(Server.PlayerToolsLegacy.ToolRegistry)
local WorldTick = require(Server.World.WorldTick)

local InvisibilityCloak = {
	ToolType = "InvisibilityCloak",
	Client = {}
}

function InvisibilityCloak:GetAttribute(...)
	return self.toolInstance:GetAttribute(...)
end

function InvisibilityCloak:CreateData(startingData)
	startingData.currentCharge = self:GetAttribute("ChargeLifeTime")
	startingData.startedRechargingOn = 0
end

function InvisibilityCloak:ApplyInvisibilityVisual(model)
	for i, v in model:GetDescendants() do
		if v:IsA("BasePart") and not v:IsDescendantOf(self.accessory) then
			if not self.transparencyData[v] then
				self.transparencyData[v] = v.Transparency
			end

			if v.Transparency ~= 1 then
				v.Transparency = self:GetAttribute("ActiveTransparency")
			end
		end
	end
end

function InvisibilityCloak:RemoveInvisibilityVisual(model)
	for i, v in model:GetDescendants() do
		if v:IsA("BasePart") then
			if self.transparencyData[v] then
				v.Transparency = self.transparencyData[v]
			end
		end
	end
end

function InvisibilityCloak:SetState(state)
	self.replica:SetValue("enabled", state)

	if self.data.enabled then
		self.player.Character:AddTag("Invisible")
	else
		self.player.Character:RemoveTag("Invisible")
		self:RemoveInvisibilityVisual(self.player.Character)
		--self:RemoveInvisibilityVisual(self.accessory)
	end
end

function InvisibilityCloak:_update(dt)
	local currentCharge = self.data.currentCharge
	
	if currentCharge <= 0 then
		if self.data.enabled then
			self:SetState(false)
			self.replica:SetValue("startedRechargingOn", WorldTick.get())
			
			task.delay(self:GetAttribute("ChargeTime"), function()
				self.replica:SetValue("currentCharge", self:GetAttribute("ChargeLifeTime"))
			end)
		end
	else
		if self.data.enabled then
			self:ApplyInvisibilityVisual(self.player.Character)
			--self:ApplyInvisibilityVisual(self.accessory)

			self.replica:SetValue("currentCharge", math.max(0, currentCharge - dt))
		else
			self.replica:SetValue("currentCharge", math.min(self:GetAttribute("ChargeLifeTime"), currentCharge + self:GetAttribute("PassiveRechargeRate") * dt))
		end
	end
end

function InvisibilityCloak:Construct()
	self.transparencyData = {}
	self.accessory = self.trove:Add((function()
		local accessory = InvisibilityCloakAccessory:Clone()
		accessory.Parent = self.player.Character
		
		return accessory
	end)())
	
	self.trove:Connect(RunService.Heartbeat, function(dt)
		self:_update(dt)
	end)
end

function InvisibilityCloak.Client:SetState(state)
	if WorldTick.get() - self.data.startedRechargingOn < self:GetAttribute("ChargeTime") and state == true then
		return
	end
	
	self:SetState(state)
end

return ToolRegistry.registerToolClass(InvisibilityCloak)