--?module-ancestors {game.ReplicatedStorage}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Common = game.ReplicatedStorage.Common
local CommonUtils = game.ReplicatedStorage.CommonUtils
local CommonResources = game.ReplicatedStorage.CommonResources
local CommonPackages = game.ReplicatedStorage.Packages
local Client = game.ReplicatedStorage.Client
local LocalPlayer = game.Players.LocalPlayer


local WorldTick = require(Client.World.WorldTick)
local UserProfileManager = require(Client.User.UserProfileManager)
local Trove = require(ReplicatedStorage.Packages.Trove)
local PlayerUI = require(Client.PlayerUI.PlayerUI)
local PlayerProgressionConfiguration = require(Common.Configuration.PlayerProgressionConfiguration)
local PhysicalUpgradeMap = require(Common.Configuration.PowerUpgradesConfiguration.PhysicalUpgradeMap)
local CharacterManager = require(Client.Character.CharacterManager)
local CameraManager = require(ReplicatedStorage.Client.PlayerCamera.CameraManager)
local PlayerProfileDataContainer = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileDataContainer)
local PlayerProfileHelper = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileHelper)
local PlayerProfileAbilityLevels = require(ReplicatedStorage.Common.PlayerProfileSystem.PlayerProfileStateContainers.PlayerProfileAbilityLevels)


local PowerStation = PlayerUI()
PowerStation.setName(script.Name)
PowerStation.setScreenPrefabName(script.Name)
PowerStation.visibleStats = {}


local currentViewCleanup = nil

local function toDisplayName(str : string)
	local result = ""
	local oldChar
	
	for i = 1, #str do
		local char = str:sub(i, i)
		
		if char == "_" then
			char = " "
		elseif i == 1 and char ~= "_" then
			char = char:upper()
		elseif oldChar == " " then
			char = char:upper()			
		end
		
		oldChar = char
		result ..= char
	end
	
	return result
end

local function getAvatarMarkerPosition()
	local avatarMarker = PowerStation.root.AvatarMarker

	return avatarMarker.AbsolutePosition
end

local function getStatClone(profile, upgradeMap, statName, statDisplayName)
	local clone = PowerStation.root.Stats.StatTemplate:Clone()
	local statLevel = profile.ability_levels[statName]
	local upgradeCost = PhysicalUpgradeMap:ComputeMoneyRequired(statName, statLevel, profile.rebirths)
	
	clone.StatName.Text = statDisplayName
	clone.StatLevel.Text = statLevel
	clone.BuyButton.Info.PriceLabel.Text = `${upgradeCost//1}`
	clone.Visible = true
	
	return clone
end

local function renderStats(upgradeMap, profile)
	local PowerStationHandler = require(Client.Game.PowerStationHandler)
	
	for i, statClone in PowerStation.visibleStats do
		statClone:Destroy()
	end

	table.clear(PowerStation.visibleStats)

	for statName in upgradeMap do
		local displayName = toDisplayName(statName)
		local statClone = getStatClone(profile, upgradeMap, statName, displayName)

		statClone.Parent = PowerStation.root.Stats
		statClone.BuyButton.MouseButton1Down:Connect(function()
			PowerStationHandler:UpgradeAsync(statName)
		end)		
		
		table.insert(PowerStation.visibleStats, statClone)
	end
end

function PowerStationCamera(powerStation)
	local mod = CameraManager.addModifier {
		id = "PowerStationCamera",
		priority = 2,
	}
	
	local cameraVelX = 2
	local cameraVelY = 10
	local oldDifference = Vector2.zero
	
	function mod.OnUpdate(_, dt)
		CharacterManager.fetchCharacter(LocalPlayer):andThen(function(character)
			local characterCFrame = character:GetPivot()
			local currentCamCFrame = workspace.CurrentCamera.CFrame
			local currentCamEuler = Vector3.new(currentCamCFrame:ToEulerAnglesYXZ())
			local characterPositionOnViewport = workspace.CurrentCamera:WorldToViewportPoint(characterCFrame.Position)
			local avatarMarkerPosition = getAvatarMarkerPosition()
			local difference = (avatarMarkerPosition - Vector2.new(characterPositionOnViewport.X,characterPositionOnViewport.Y)) * math.sign(characterPositionOnViewport.Z)				
			local speed = (difference - oldDifference) / dt
			local stiffness = 0.3 * difference
			local damping = 0.01 * speed
			local velocity = stiffness + damping
			
			oldDifference = difference
			
			
			CharacterManager.faceLocalPlayerCharacterTowards(currentCamCFrame.Position, true)

			mod:PushChanges {
				CameraType = Enum.CameraType.Scriptable,
				CFrame = CFrame.new(powerStation.CameraSpot.Position) *
					CFrame.fromEulerAnglesYXZ(currentCamEuler.X + math.rad(velocity.Y * dt), currentCamEuler.Y + math.rad(velocity.X * dt), 0)
			}
		end)
	end
	
	return function()
		CameraManager.removeModifier("PowerStationCamera")
	end
end

function PowerStation:SetVisible(visible)
	self.root.Visible = visible
end

function PowerStation:IsVisible()
	return self.root.Visible
end

function PowerStation:Hide()
	self:SetVisible(false)
end

function PowerStation:ViewPowerStation(powerStation)
	self:Unview()	
	
	local cameraCleanupFunction = PowerStationCamera(powerStation)
	currentViewCleanup = Trove.new()
	currentViewCleanup:Add(cameraCleanupFunction)

	PlayerProfileHelper.fetch(LocalPlayer):Then(function(profile)
		renderStats(PhysicalUpgradeMap, profile)
	end)

	PlayerProfileAbilityLevels.addLevel.listen(function(userIDString: string)
		if userIDString ~= `{LocalPlayer.UserId}` then
			return
		end

		renderStats(PhysicalUpgradeMap, PlayerProfileHelper.getPlayerProfile(LocalPlayer))
	end)

	PlayerProfileAbilityLevels.subLevel.listen(function(userIDString: string)
		if userIDString ~= `{LocalPlayer.UserId}` then
			return
		end

		renderStats(PhysicalUpgradeMap, PlayerProfileHelper.getPlayerProfile(LocalPlayer))
	end)
	
	self:SetVisible(true)
end

function PowerStation:Unview()
	if currentViewCleanup then
		currentViewCleanup:Clean()
		currentViewCleanup = nil
	end
	
	self:SetVisible(false)
end

function PowerStation:UIAwake()
	self.root = self.screenGui.Root
	self.root.Visible = false
end


return PowerStation
