local Client = game.ReplicatedStorage.Client
local CommonResources = game.ReplicatedStorage.CommonResources
local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils
local LocalPlayer = game.Players.LocalPlayer

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local XrayHighlight = CommonResources.Prefabs.Highlights.Xray

-- CLIENT!
local Iris = require(CommonUtils.Iris)
local ToolRegistry = require(Client.PlayerToolsLegacy.ToolRegistry)
local ToolInput = require(Client.PlayerToolsLegacy.ToolInput)
local Trove = require(CommonPackages.Trove)

local XrayGoggles = {
	ToolType = "XrayGoggles",
}

function XrayGoggles:_update(dt)
	
end

function XrayGoggles:Construct()
	self.equipped = false
	self.enabled = false
	
	self.trove:Connect(RunService.Heartbeat, function(dt)
		self:_update(dt)
	end)
end

function XrayGoggles:Equipped()
	self.equipped = true
	
	self.tempCleanup:Add(ToolInput.bindToPrimary(function(input : InputObject)
		if input.UserInputState ~= Enum.UserInputState.Begin then
			return
		end
		
		if not self.enabled then
			self.tempCleanup2 = self.trove:Add(Trove.new())
			
			for i, player in Players:GetPlayers() do
				if player == LocalPlayer then
					continue
				end
				
				local function addHighlight(character)
					if not character:GetAttribute("Invisible") then
						local highlight = XrayHighlight:Clone()
						highlight.Adornee = character
						highlight.Parent = character

						self.tempCleanup2:Add(highlight)
					end
				end

				task.spawn(function()
					addHighlight(player.Character or player.CharacterAdded:Wait())
					self.tempCleanup2:Add(player.CharacterAdded:Connect(addHighlight))
				end)
			end
		else
			self.trove:Remove(self.tempCleanup2)
			self.tempCleanup2 = nil
		end
		
		self.enabled = not self.enabled
		
		game.Lighting.ColorCorrection.TintColor = self.enabled and Color3.fromHex("#7ac87a") or
			Color3.fromHex("#FFFFFF")
	end))
end

function XrayGoggles:Unequipped()
	self.equipped = false
end

return ToolRegistry.registerToolClass(XrayGoggles)