--?module-ancestors {game.ReplicatedStorage}
--!nocheck

-- [[How long the wheel spins]]
local WHEEL_SPIN_TIME = 7

-- [[How many times the wheel spins]]
local WHEEL_REV_COUNT = 10

-- [[This must match how many rewards there are.]]
local WHEEL_SIDE_COUNT = 16

-- [[Cooldown for spinning. Must include wheel spin time.]]
local SPIN_COOLDOWN = WHEEL_SPIN_TIME + 3

local CommonResources = game.ReplicatedStorage.CommonResources
local CommonPackages = game.ReplicatedStorage.Packages
local CommonUtils = game.ReplicatedStorage.CommonUtils
local Common = game.ReplicatedStorage.Common
local Client = game.ReplicatedStorage.Client
local CurrentCamera = workspace.CurrentCamera
local LocalPlayer = game.Players.LocalPlayer

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local BeamCircle = require("./BeamCircle")
local Cooldown = require(CommonUtils.Cooldown)
local CameraManager = require(Client.PlayerCamera.CameraManager)
local CharacterManager = require(Client.Character.CharacterManager)
local CharacterMovementAbilityHandler = require(Client.Character.CharacterMovementAbilityHandler)
local HUD = require(Client.PlayerUI.Viewers.HUD)
local HUDUIHelper = require(Client.UI.HUDUI.HUDUIHelper)
local LuckySpinRewards = require(Common.Configuration.LuckySpinConfiguration.LuckySpinRewards)
local ReplicaComponent = require(CommonUtils.ReplicaComponent)
local Signal = require(CommonPackages.Signal)
local Trove = require(CommonPackages.Trove)
local UserProfileManager = require(Client.User.UserProfileManager)

local SpinningWheel = ReplicaComponent {
	Tag = script.Name,
	RequiresReplica = true,
}

local spinCooldown = Cooldown.new()
local activeSpinningWheel = nil

local function hasDailySpin(timeStamp)
	local currentTime = DateTime.now().UnixTimestamp

	return currentTime - timeStamp > 86400
end

local function formatTime(totalTimeSeconds)
	local seconds = math.floor(totalTimeSeconds % 60)
	local minutes = math.floor((totalTimeSeconds / 60) % 60)
	local hours = math.floor((totalTimeSeconds / 3600) % 24)
	--local days = math.floor((totalTimeSeconds / 86400) % 365)
	
	return string.format("%02d:%02d:%02d", hours, minutes, seconds)
end

local function ShowWoMUI(rewardIndex)
	local WheelOfMisfortuneUI = require(Client.PlayerUI.Viewers.WheelOfMisfortune)
local HUDUIHelper = require(Client.UI.HUDUI.HUDUIHelper)
local HUDUIHelper = require(Client.UI.HUDUI.HUDUIHelper)
local HUDUIHelper = require(Client.UI.HUDUI.HUDUIHelper)
	
	WheelOfMisfortuneUI:Show(rewardIndex)
end

function SpinningWheel.getActive()
	return activeSpinningWheel
end

function SpinningWheel:DoSpinningAnimation(rewardIndex)
	local reward = LuckySpinRewards[rewardIndex]
	local sideIndex = reward.DisplayData.WheelPosition	
	local animCleanup = Trove.new()
	local currentTime = 0
	local currentAngle = 0
	local randomAngleOffset = (math.random(-400, 400)/400) * ((math.pi)/WHEEL_SIDE_COUNT)
	local stoppingAngle = math.pi * 2 * WHEEL_REV_COUNT + ((math.pi*2)-((math.pi*2) * ((sideIndex-1)/WHEEL_SIDE_COUNT))) + randomAngleOffset

	CharacterMovementAbilityHandler.immobile = true
	CharacterMovementAbilityHandler.invisible = true	
	HUD:SetVisible(false)
	
	local mod = CameraManager.addModifier {
		id = "SpinningWheelCamera",
		priority = 2,
	}
	
	function mod.OnUpdate(_, dt)
		mod:PushChanges {
			CameraType = Enum.CameraType.Scriptable,
			CFrame = CurrentCamera.CFrame:Lerp(self.instance.CameraSpot.CFrame, 4 * dt)
		}
	end
	
	animCleanup:Connect(RunService.RenderStepped, function(dt)
		local alpha = math.clamp(currentTime/WHEEL_SPIN_TIME, 0, 1)
		currentTime += dt
		currentAngle = stoppingAngle * TweenService:GetValue(alpha, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
		
		self.instance.Wheel:PivotTo(self.wheelRestCFrame * CFrame.Angles(currentAngle,0,0))
		
		if alpha >= 1 then
			animCleanup:Clean()
		end
	end)
	
	animCleanup:Add(function()
		ShowWoMUI(rewardIndex)
		task.wait(1)
		CameraManager.removeModifier(mod.id)
		CharacterMovementAbilityHandler.immobile = false
		CharacterMovementAbilityHandler.invisible = false
	end)
end

function SpinningWheel:Construct()
	self.wheelRestCFrame = self.instance.Wheel:GetPivot()
	
	BeamCircle.fetchFromInstance(self.instance.BeamCircle):andThen(function(beamCircle)
		beamCircle.onLocalPlayerEntered:Connect(function()
			activeSpinningWheel = self
			
			HUD:ShowSpinButton()
		
			HUDUIHelper.showStationButton("WheelSpin")
		end)
		
		beamCircle.onLocalPlayerExit:Connect(function()
			if activeSpinningWheel == self then
				activeSpinningWheel = nil
			end
			
			HUD:HideSpinButton()
			
			HUDUIHelper.hideStationButton("WheelSpin")
		end)
	end)
	
	self.serverEvents.onSuccessfulSpin:Connect(function(rewardIndex)
		local reward = LuckySpinRewards[rewardIndex]
		
		self:DoSpinningAnimation(rewardIndex)
	end)
	
	self.profile = UserProfileManager.fetch(LocalPlayer):expect()
	self.billboard = CommonResources.UIPrefabs.BillboardUIs.SpinningWheelBillboard:Clone()
	self.billboard.Parent = self.instance.BeamCircle.BillboardAdornee
end

function SpinningWheel:TrySpin(bypassCooldown)
	if bypassCooldown then
		spinCooldown:ForceDeactivate()
	end
	
	if spinCooldown:IsActive() then
		return
	end
	
	self.server:SpinAsync()
	spinCooldown:Activate(SPIN_COOLDOWN)
end

function SpinningWheel:RenderSteppedUpdate()
	local timeNow = DateTime.now().UnixTimestamp
	
	if self.profile.Data.lucky_spins < 1 then
		self.billboard.MainLabel.Text = formatTime(86400 - (timeNow - self.profile.Data.free_lucky_spin_claimed_on))
		self.billboard.RedTag.Visible = false
	else
		self.billboard.MainLabel.Text = "Wheel Of Misfortune"
		self.billboard.RedTag.Visible = true
	end
end

return SpinningWheel:Init()